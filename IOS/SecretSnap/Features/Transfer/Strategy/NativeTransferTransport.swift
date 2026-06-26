import Foundation
import MultipeerConnectivity
import UIKit

@MainActor
final class NativeTransferTransport: NSObject, TransferTransport {
    weak var delegate: TransferTransportDelegate?

    let capabilities: TransferCapabilities = [.nativeDiscovery, .reliableStream]
    let mode: TransferMode = .native

    private static let serviceType = "secretsnap-trf"

    private let myPeerID: MCPeerID
    private var session: MCSession?
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?
    private var role: TransferRole = .sender
    private var ephemeralPrivateKey: SecKey?
    private var localPublicKeyBase64: String?
    private var peerDescriptorByID: [String: PeerDescriptor] = [:]
    private var peerLookup: [String: MCPeerID] = [:]
    private var connectedPeerID: String?
    private var didEmitConnect = false
    private var sentHandshake = false

    override init() {
        myPeerID = MCPeerID(displayName: UIDevice.current.name)
        super.init()
    }

    func configure(ephemeralPrivateKey: SecKey, publicKeyBase64: String) {
        self.ephemeralPrivateKey = ephemeralPrivateKey
        self.localPublicKeyBase64 = publicKeyBase64
    }

    func start(role: TransferRole, context: TransferStartContext) async throws {
        tearDownSession()
        self.role = role
        didEmitConnect = false
        sentHandshake = false

        guard let publicKeyBase64 = localPublicKeyBase64, ephemeralPrivateKey != nil else {
            throw SnapTransferError.transferFailed("Native keys not configured")
        }

        let mcSession = MCSession(peer: myPeerID, securityIdentity: nil, encryptionPreference: .required)
        mcSession.delegate = self
        session = mcSession

        let discoveryInfo = [
            "pub": publicKeyBase64,
        ]

        if role == .receiver {
            let advertiser = MCNearbyServiceAdvertiser(
                peer: myPeerID,
                discoveryInfo: discoveryInfo,
                serviceType: Self.serviceType
            )
            advertiser.delegate = self
            advertiser.startAdvertisingPeer()
            self.advertiser = advertiser
        } else {
            let browser = MCNearbyServiceBrowser(peer: myPeerID, serviceType: Self.serviceType)
            browser.delegate = self
            browser.startBrowsingForPeers()
            self.browser = browser
        }
    }

    func connect(to peer: PeerDescriptor) throws {
        guard let browser, let session else {
            throw SnapTransferError.connectionFailed("Native browser not ready")
        }
        guard let mpcPeer = peerLookup[peer.id] else {
            throw SnapTransferError.connectionFailed("Peer not found")
        }
        browser.invitePeer(mpcPeer, to: session, withContext: nil, timeout: 30)
        connectedPeerID = peer.id
    }

    func send(_ data: Data) throws {
        guard let session else {
            throw SnapTransferError.transferFailed("Native session not ready")
        }
        guard !session.connectedPeers.isEmpty else {
            throw SnapTransferError.transferFailed("No connected peers")
        }
        try session.send(data, toPeers: session.connectedPeers, with: .reliable)
    }

    func disconnect() {
        tearDownSession()
        ephemeralPrivateKey = nil
        localPublicKeyBase64 = nil
    }

    private func tearDownSession() {
        advertiser?.stopAdvertisingPeer()
        advertiser?.delegate = nil
        advertiser = nil
        browser?.stopBrowsingForPeers()
        browser?.delegate = nil
        browser = nil
        session?.disconnect()
        session?.delegate = nil
        session = nil
        peerLookup.removeAll()
        peerDescriptorByID.removeAll()
        connectedPeerID = nil
        didEmitConnect = false
        sentHandshake = false
    }

    private func peerDescriptor(for peerID: MCPeerID, info: [String: String]?) -> PeerDescriptor {
        let id = "\(peerID.displayName)-\(peerID.hashValue)"
        peerLookup[id] = peerID
        let descriptor = PeerDescriptor(
            id: id,
            displayName: peerID.displayName,
            ephemeralPublicKeyBase64: info?["pub"]
        )
        peerDescriptorByID[id] = descriptor
        return descriptor
    }

    private func maybeCompleteHandshake(peerPub: String, peer: PeerDescriptor) {
        guard !didEmitConnect else { return }
        guard !peerPub.isEmpty else { return }
        didEmitConnect = true
        delegate?.transportDidConnect(
            self,
            peer: peer,
            sessionInfo: TransferSessionInfo(peerEphemeralPublicKeyBase64: peerPub, mode: .native)
        )
    }

    private func sendHandshake() {
        guard !sentHandshake, let session, !session.connectedPeers.isEmpty else { return }
        guard let pub = localPublicKeyBase64 else { return }
        sentHandshake = true
        let handshake = NativeHandshake(ephemeralPub: pub)
        guard let data = try? handshake.encoded() else { return }
        try? session.send(data, toPeers: session.connectedPeers, with: .reliable)
    }
}

extension NativeTransferTransport: MCNearbyServiceAdvertiserDelegate {
    nonisolated func advertiser(
        _ advertiser: MCNearbyServiceAdvertiser,
        didReceiveInvitationFromPeer peerID: MCPeerID,
        withContext context: Data?,
        invitationHandler: @escaping (Bool, MCSession?) -> Void
    ) {
        Task { @MainActor in
            guard let session else {
                invitationHandler(false, nil)
                return
            }
            let peer = peerDescriptor(for: peerID, info: nil)
            delegate?.transport(self, didReceiveInvitationFrom: peer) { accepted in
                if accepted {
                    self.connectedPeerID = peer.id
                    self.peerLookup[peer.id] = peerID
                    invitationHandler(true, session)
                } else {
                    invitationHandler(false, nil)
                }
            }
        }
    }
}

extension NativeTransferTransport: MCNearbyServiceBrowserDelegate {
    nonisolated func browser(
        _ browser: MCNearbyServiceBrowser,
        foundPeer peerID: MCPeerID,
        withDiscoveryInfo info: [String: String]?
    ) {
        Task { @MainActor in
            let descriptor = peerDescriptor(for: peerID, info: info)
            delegate?.transport(self, didDiscover: descriptor)
        }
    }

    nonisolated func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}
}

extension NativeTransferTransport: MCSessionDelegate {
    nonisolated func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        Task { @MainActor in
            switch state {
            case .connected:
                sendHandshake()
                if let peerID = connectedPeerID, let peer = peerDescriptorByID[peerID] {
                    maybeCompleteHandshake(peerPub: peer.ephemeralPublicKeyBase64 ?? "", peer: peer)
                } else if let peer = peerDescriptorByID.values.first {
                    maybeCompleteHandshake(peerPub: peer.ephemeralPublicKeyBase64 ?? "", peer: peer)
                }
            case .notConnected:
                delegate?.transportDidDisconnect(self, error: SnapTransferError.connectionTimeout)
            default:
                break
            }
        }
    }

    nonisolated func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        Task { @MainActor in
            if let handshake = NativeHandshake.decodeIfHandshake(data) {
                let peer = peerDescriptor(for: peerID, info: [
                    "pub": handshake.ephemeralPub,
                ])
                maybeCompleteHandshake(peerPub: handshake.ephemeralPub, peer: peer)
                return
            }
            if data.count >= 4, String(data: data.prefix(4), encoding: .ascii) == SnapTransferProtocol.magic {
                delegate?.transport(self, didReceive: data)
            }
        }
    }

    nonisolated func session(
        _ session: MCSession,
        didReceive stream: InputStream,
        withName streamName: String,
        fromPeer peerID: MCPeerID
    ) {}

    nonisolated func session(
        _ session: MCSession,
        didStartReceivingResourceWithName resourceName: String,
        fromPeer peerID: MCPeerID,
        with progress: Progress
    ) {}

    nonisolated func session(
        _ session: MCSession,
        didFinishReceivingResourceWithName resourceName: String,
        fromPeer peerID: MCPeerID,
        at localURL: URL?,
        withError error: Error?
    ) {}
}
