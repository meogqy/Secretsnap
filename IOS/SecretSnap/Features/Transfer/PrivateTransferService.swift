import CryptoKit
import Foundation
import SwiftData
import UIKit

enum PrivateTransferRole: String {
    case idle
    case sender
    case receiver
}

enum PrivateTransferStatus: String {
    case idle
    case discovering
    case awaitingPeerSelection
    case connecting
    case connected
    case sending
    case receiving
    case complete
    case error
}

struct PrivateTransferUiState: Equatable {
    var role: PrivateTransferRole = .idle
    var status: PrivateTransferStatus = .idle
    var statusMessage: String = ""
    var progress: Double = 0
    var lastError: String?
    var selectedPhotoIDs: [String] = []
    var discoveredPeers: [PeerDescriptor] = []
}

@MainActor
final class PrivateTransferService: ObservableObject {
    static let shared = PrivateTransferService()

    @Published private(set) var state = PrivateTransferUiState()
    @Published private(set) var pendingInvitation: PeerDescriptor?

    private let router = TransferRouter(native: NativeTransferStrategy())
    private var respondToInvitation: ((Bool) -> Void)?
    private var activeTransport: TransferTransport?
    private var ephemeralPrivateKey: SecKey?
    private var sessionKey: SymmetricKey?
    private var assembler = SnapChunkAssembler()
    private var modelContext: ModelContext?
    private var pendingPhotos: [PhotoItem] = []
    private let photoRepository = PhotoRepository()
    private var connectionWatchdog: Task<Void, Never>?
    private var activeSend: ActiveSendProgress?
    private var transportConnected = false
    private var suppressTransportDisconnect = false
    private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    private var backgroundNotificationEnabled = false
    private var receivedFileCount = 0

    private struct ActiveSendProgress {
        let fileId: UUID
        let chunkCount: Int
        var ackedChunks: Set<Int> = []
    }

    private init() {}

    func bind(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func reset(clearSelection: Bool = true) {
        cancelConnectionWatchdog()
        dismissPendingInvitation(accepted: false)
        suppressTransportDisconnect = true
        router.nativeStrategy.disconnect()
        suppressTransportDisconnect = false
        activeTransport = nil
        endTransferKeepAlive()
        ephemeralPrivateKey = nil
        sessionKey = nil
        assembler = SnapChunkAssembler()
        activeSend = nil
        transportConnected = false
        receivedFileCount = 0
        if clearSelection {
            pendingPhotos = []
        }
        state = PrivateTransferUiState(selectedPhotoIDs: clearSelection ? [] : pendingPhotos.map(\.uuid))
    }

    func stop() {
        reset(clearSelection: true)
    }

    func acceptInvitation() {
        guard pendingInvitation != nil else { return }
        HapticFeedback.mediumImpact()
        respondToInvitation?(true)
        respondToInvitation = nil
        pendingInvitation = nil
    }

    func rejectInvitation() {
        dismissPendingInvitation(accepted: false)
    }

    private func dismissPendingInvitation(accepted: Bool) {
        guard pendingInvitation != nil else { return }
        respondToInvitation?(accepted)
        respondToInvitation = nil
        pendingInvitation = nil
    }

    func markBackgrounded() {
        guard isTransferActive else { return }
        backgroundNotificationEnabled = true
        beginTransferKeepAlive()
        if state.status != .sending && state.status != .receiving {
            state.statusMessage = L10n.privateTransferBackgroundHint
        }
        syncTransferNotification()
    }

    func markForegrounded() {
        backgroundNotificationEnabled = false
        TransferProgressNotification.dismiss()
    }

    private func syncTransferNotification() {
        guard backgroundNotificationEnabled, isTransferActive else { return }
        var body = state.statusMessage
        if body.isEmpty {
            body = state.status == .receiving
                ? L10n.privateTransferReceiving
                : L10n.privateTransferSending
        }
        if state.status == .sending || state.status == .receiving {
            let pct = min(100, max(0, Int((state.progress * 100).rounded())))
            body = "\(body) (\(pct)%)"
        }
        TransferProgressNotification.update(title: L10n.privateTransferTitle, body: body)
    }

    private func beginTransferKeepAlive() {
        guard backgroundTaskID == .invalid else { return }
        backgroundTaskID = UIApplication.shared.beginBackgroundTask(withName: "PrivateTransfer") { [weak self] in
            self?.endTransferKeepAlive()
        }
    }

    private func endTransferKeepAlive() {
        guard backgroundTaskID != .invalid else { return }
        UIApplication.shared.endBackgroundTask(backgroundTaskID)
        backgroundTaskID = .invalid
        backgroundNotificationEnabled = false
        TransferProgressNotification.dismiss()
    }

    private var isTransferActive: Bool {
        switch state.status {
        case .discovering, .connecting, .connected, .sending, .receiving:
            return true
        default:
            return false
        }
    }

    func setPendingPhotos(_ photos: [PhotoItem]) {
        pendingPhotos = photos
        state.selectedPhotoIDs = photos.map(\.uuid)
        state.statusMessage = photos.isEmpty
            ? L10n.privateTransferNoFilesSelected
            : L10n.privateTransferSelectedCount(photos.count)
    }

    // MARK: - Sender flow

    func beginSender() {
        guard !pendingPhotos.isEmpty else {
            state.statusMessage = L10n.privateTransferNoFilesSelected
            return
        }
        let selected = pendingPhotos
        reset(clearSelection: false)
        pendingPhotos = selected
        state.role = .sender
        state.selectedPhotoIDs = selected.map(\.uuid)
        state.statusMessage = L10n.privateTransferSelectedCount(selected.count)

        Task { await startSenderWithRouting() }
    }

    func connectToPeer(_ peer: PeerDescriptor) {
        guard state.role == .sender else { return }
        Task { await connectNative(peer: peer) }
    }

    private func ensureEphemeralKeys() throws -> (privateKey: SecKey, publicKeyBase64: String) {
        if let ephemeralPrivateKey {
            return (ephemeralPrivateKey, try TransferSessionCrypto.publicKeyBase64(from: ephemeralPrivateKey))
        }
        let keys = try TransferSessionCrypto.generateEphemeralKeyPair()
        ephemeralPrivateKey = keys.privateKey
        return (keys.privateKey, keys.publicKeyBase64)
    }

    private func startSenderWithRouting() async {
        do {
            _ = try ensureEphemeralKeys()
        } catch {
            fail(error)
            return
        }

        beginTransferKeepAlive()
        state.status = .discovering
        state.statusMessage = L10n.privateTransferDiscovering
        await startNativeDiscovery(role: .sender)
    }

    private func startNativeDiscovery(role: TransferRole) async {
        do {
            let keys = try ensureEphemeralKeys()
            router.nativeStrategy.transport.configure(
                ephemeralPrivateKey: keys.privateKey,
                publicKeyBase64: keys.publicKeyBase64
            )
            activeTransport = router.nativeStrategy.transport
            activeTransport?.delegate = self
            try await router.nativeStrategy.transport.start(
                role: role,
                context: TransferStartContext(role: role)
            )
        } catch {
            fail(error)
        }
    }

    private func connectNative(peer: PeerDescriptor) async {
        state.status = .connecting
        state.statusMessage = L10n.privateTransferConnecting
        activeTransport = router.nativeStrategy.transport
        activeTransport?.delegate = self
        do {
            try router.nativeStrategy.transport.connect(to: peer)
            armConnectionWatchdog()
        } catch {
            fail(error)
        }
    }

    // MARK: - Receiver flow

    func beginReceiver() {
        reset(clearSelection: true)
        state.role = .receiver
        state.statusMessage = L10n.privateTransferReceiveWaitingNative
        beginTransferKeepAlive()
        Task { await startReceiverNativeAdvertise() }
    }

    private func startReceiverNativeAdvertise() async {
        do {
            let keys = try ensureEphemeralKeys()
            router.nativeStrategy.transport.configure(
                ephemeralPrivateKey: keys.privateKey,
                publicKeyBase64: keys.publicKeyBase64
            )
            activeTransport = router.nativeStrategy.transport
            activeTransport?.delegate = self
            try await router.nativeStrategy.transport.start(
                role: .receiver,
                context: TransferStartContext(role: .receiver)
            )
        } catch {
            // Native advertise failure leaves the user on the receive screen.
            state.statusMessage = L10n.privateTransferReceiveScanHint
        }
    }

    // MARK: - SNAP pipeline

    private func handleFrame(_ frame: SnapFrame) async {
        guard let sessionKey else { return }
        do {
            switch frame.type {
            case .fileBegin:
                let meta = try SnapTransferProtocol.parseFileBegin(frame.payload)
                assembler.onFileBegin(meta)
                state.status = .receiving
                state.statusMessage = L10n.privateTransferReceiving
                syncTransferNotification()
            case .fileChunk:
                let chunk = try SnapTransferProtocol.parseFileChunk(frame.payload)
                assembler.onChunk(fileId: chunk.fileId, chunkIndex: chunk.chunkIndex, ciphertext: chunk.ciphertext)
                if let transport = activeTransport {
                    try transport.send(SnapTransferProtocol.encodeAck(fileId: chunk.fileId, chunkIndex: chunk.chunkIndex))
                }
                if let meta = assembler.meta(fileId: chunk.fileId) {
                    let received = assembler.receivedChunkCount(fileId: chunk.fileId)
                    state.progress = meta.chunkCount > 0 ? Double(received) / Double(meta.chunkCount) : 0
                    syncTransferNotification()
                }
                if assembler.isComplete(fileId: chunk.fileId) {
                    try await finalizeReceive(fileId: chunk.fileId, sessionKey: sessionKey)
                }
            case .fileEnd:
                break
            case .ack:
                let ack = try SnapTransferProtocol.parseAck(frame.payload)
                handleSenderAck(fileId: ack.fileId, chunkIndex: ack.chunkIndex)
            case .abort:
                if let total = SnapTransferProtocol.parseSessionComplete(frame.payload) {
                    completeReceiveSession(totalFiles: total)
                }
            }
        } catch {
            fail(error)
        }
    }

    private func finalizeReceive(fileId: UUID, sessionKey: SymmetricKey) async throws {
        guard let meta = assembler.meta(fileId: fileId),
              let chunks = assembler.orderedCiphertext(fileId: fileId),
              let modelContext else {
            throw SnapTransferError.transferFailed("Receive assembly failed")
        }
        var plaintext = Data()
        for cipher in chunks {
            plaintext.append(try TransferSessionCrypto.decrypt(cipher, key: sessionKey))
        }
        let digest = TransferSessionCrypto.sha256Hex(plaintext)
        guard digest == meta.sha256 else {
            throw SnapTransferError.checksumMismatch
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension((meta.fileName as NSString).pathExtension)
        try plaintext.write(to: tempURL, options: .atomic)

        let kind: VaultCaptureKind = {
            let type = PhotoType.from(url: tempURL)
            if type.isAudio { return .audio }
            if type.isVideo { return .video }
            return .photo
        }()
        try await VaultCaptureService.ingestCapture(
            from: tempURL,
            kind: kind,
            validityDays: AppConfig.shared.captureValidityDays,
            modelContext: modelContext
        )
        assembler.clear(fileId: fileId)
        receivedFileCount += 1
        state.status = .receiving
        state.statusMessage = L10n.privateTransferReceived
    }

    private func completeReceiveSession(totalFiles: Int) {
        let count = max(totalFiles, receivedFileCount)
        state.status = .complete
        state.statusMessage = count > 1
            ? L10n.privateTransferReceivedCount(count)
            : L10n.privateTransferReceived
        state.progress = 1
        sessionKey = nil
        ephemeralPrivateKey = nil
        endTransferKeepAlive()
    }

    private func sendPendingVaultPhotos() async {
        guard let sessionKey, let transport = activeTransport else {
            fail(SnapTransferError.transferFailed(L10n.privateTransferNoFilesSelected))
            return
        }
        guard let vmk = try? SessionRepository.shared.requireSession().vmk else {
            fail(SnapTransferError.transferFailed("Vault locked"))
            return
        }

        state.status = .sending
        syncTransferNotification()
        for (index, photo) in pendingPhotos.enumerated() {
            state.statusMessage = L10n.privateTransferSending
            do {
                let data = try photoRepository.export(photo: photo, vmk: vmk)
                let tempURL = FileManager.default.temporaryDirectory
                    .appendingPathComponent(UUID().uuidString)
                    .appendingPathExtension((photo.fileName as NSString).pathExtension)
                try data.write(to: tempURL, options: .atomic)
                let fileId = UUID()
                let chunkCount = max(1, Int(ceil(Double(data.count) / Double(SnapTransferProtocol.defaultChunkSize))))
                beginActiveSend(fileId: fileId, chunkCount: chunkCount)
                try await SnapFileSender.sendFile(
                    send: { try transport.send($0) },
                    url: tempURL,
                    fileName: photo.fileName,
                    mimeType: photo.type.mimeType,
                    sessionKey: sessionKey,
                    fileId: fileId,
                    waitForAck: { [weak self] fileId, chunkIndex in
                        guard let self else { return }
                        try await self.waitForChunkAck(fileId: fileId, chunkIndex: chunkIndex)
                    },
                    progress: { sent, total in
                        let fileProgress = total > 0 ? Double(sent) / Double(total) : 0
                        let overall = (Double(index) + fileProgress) / Double(self.pendingPhotos.count)
                        if self.activeSend == nil {
                            self.state.progress = overall
                        }
                        self.syncTransferNotification()
                    }
                )
                try? FileManager.default.removeItem(at: tempURL)
            } catch {
                fail(error)
                return
            }
        }
        if let transport = activeTransport {
            try? transport.send(SnapTransferProtocol.encodeSessionComplete(totalFiles: pendingPhotos.count))
        }
        state.status = .complete
        state.statusMessage = L10n.privateTransferComplete
        state.progress = 1
        self.sessionKey = nil
        ephemeralPrivateKey = nil
        endTransferKeepAlive()
    }

    private func fail(_ error: Error) {
        cancelConnectionWatchdog()
        endTransferKeepAlive()
        state.status = .error
        state.lastError = error.localizedDescription
        state.statusMessage = error.localizedDescription
    }

    private func armConnectionWatchdog() {
        cancelConnectionWatchdog()
        connectionWatchdog = Task {
            try? await Task.sleep(for: .seconds(NativeConnectionTimeoutSeconds))
            guard !Task.isCancelled else { return }
            if state.status == .connecting {
                fail(SnapTransferError.connectionTimeout)
                activeTransport?.disconnect()
            }
        }
    }

    private func cancelConnectionWatchdog() {
        connectionWatchdog?.cancel()
        connectionWatchdog = nil
    }

    private func handleSenderAck(fileId: UUID, chunkIndex: Int) {
        guard var active = activeSend, active.fileId == fileId else { return }
        active.ackedChunks.insert(chunkIndex)
        activeSend = active
        let progress = SnapTransferProgress(
            acknowledgedChunks: active.ackedChunks.count,
            totalChunks: active.chunkCount
        )
        state.progress = progress.fraction
        syncTransferNotification()
    }

    private func beginActiveSend(fileId: UUID, chunkCount: Int) {
        activeSend = ActiveSendProgress(fileId: fileId, chunkCount: chunkCount)
    }

    private func waitForChunkAck(fileId: UUID, chunkIndex: Int) async throws {
        let deadline = Date().addingTimeInterval(30)
        while Date() < deadline {
            if let active = activeSend,
               active.fileId == fileId,
               active.ackedChunks.contains(chunkIndex) {
                return
            }
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        throw SnapTransferError.transferFailed(L10n.privateTransferConnectionTimeout)
    }

    private func onTransportConnected(sessionInfo: TransferSessionInfo) {
        guard !transportConnected else { return }
        transportConnected = true
        cancelConnectionWatchdog()
        beginTransferKeepAlive()
        state.status = .connected
        state.statusMessage = L10n.privateTransferNativeConnected

        if sessionInfo.mode == .native {
            do {
                guard let privateKey = ephemeralPrivateKey else {
                    throw SnapTransferError.connectionFailed(L10n.privateTransferConnectionTimeout)
                }
                sessionKey = try TransferSessionCrypto.deriveSessionKey(
                    peerPublicKeyBase64: sessionInfo.peerEphemeralPublicKeyBase64,
                    privateKey: privateKey
                )
            } catch {
                fail(error)
                return
            }
        }

        if state.role == .sender, !pendingPhotos.isEmpty {
            Task { await sendPendingVaultPhotos() }
        }
    }
}

let NativeConnectionTimeoutSeconds: TimeInterval = 6

// MARK: - TransferTransportDelegate

extension PrivateTransferService: TransferTransportDelegate {
    func transport(
        _ transport: TransferTransport,
        didReceiveInvitationFrom peer: PeerDescriptor,
        respond: @escaping (Bool) -> Void
    ) {
        pendingInvitation = peer
        respondToInvitation = respond
        state.statusMessage = L10n.privateTransferConnecting
        HapticFeedback.notification(.warning)
    }

    func transport(_ transport: TransferTransport, didDiscover peer: PeerDescriptor) {
        guard !state.discoveredPeers.contains(where: { $0.id == peer.id }) else { return }
        state.discoveredPeers.append(peer)

        guard state.role == .sender else { return }
        guard state.status == .discovering || state.status == .awaitingPeerSelection else { return }

        let decision = router.routeForSender(discoveredPeers: state.discoveredPeers)
        switch decision {
        case .useNative(let peer):
            Task { await connectNative(peer: peer) }
        case .keepDiscovering:
            state.status = .awaitingPeerSelection
            state.statusMessage = L10n.privateTransferSelectPeer
        }
    }

    func transportDidConnect(
        _ transport: TransferTransport,
        peer: PeerDescriptor,
        sessionInfo: TransferSessionInfo
    ) {
        onTransportConnected(sessionInfo: sessionInfo)
    }

    func transport(_ transport: TransferTransport, didReceive data: Data) {
        Task {
            do {
                let frame = try SnapTransferProtocol.decodeFrame(data)
                await handleFrame(frame)
            } catch {
                fail(error)
            }
        }
    }

    func transportDidDisconnect(_ transport: TransferTransport, error: Error?) {
        if suppressTransportDisconnect { return }
        if let error {
            fail(error)
        }
    }
}