import AVFoundation
import Foundation
import UIKit

struct IntrusionRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let capturedAt: Date
    /// `nil` when the attempt was logged but the camera could not capture a photo.
    let imageFileName: String?

    var imageURL: URL? {
        guard let imageFileName else { return nil }
        return IntrusionRecord.storageDirectory.appendingPathComponent(imageFileName)
    }

    var hasPhoto: Bool { imageFileName != nil }
}

private enum IntrusionStorage {
    static var directory: URL {
        let fileManager = FileManager.default
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("IntrusionAlerts", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }
}

extension IntrusionRecord {
    static var storageDirectory: URL { IntrusionStorage.directory }
}

/// Automatic caps so intrusion photos cannot grow without bound.
enum IntrusionRetentionPolicy {
    /// FIFO quantity ceiling (Option A).
    static let maxRecordCount = 100
    /// Rolling time window in seconds — 30 days (Option B).
    static let maxRecordAge: TimeInterval = 30 * 24 * 60 * 60
}

/// Captures a front-camera photo on failed unlock attempts and stores records locally.
@MainActor
final class IntrusionAlertService: ObservableObject {
    static let shared = IntrusionAlertService()

    @Published private(set) var records: [IntrusionRecord] = []

    private let fileManager = FileManager.default
    private let indexFileName = "index.json"
    private let fileDeletionQueue = DispatchQueue(label: "com.secretsnap.intrusion.file-cleanup", qos: .utility)

    private init() {
        reloadRecords()
        enforceRetentionPolicy()
    }

    /// Runs on cold start / foreground to age out stale logs and orphan files.
    func performLaunchMaintenance() {
        reloadRecords()
        enforceRetentionPolicy()
    }

    private var storageDirectory: URL {
        IntrusionRecord.storageDirectory
    }

    private var indexURL: URL {
        storageDirectory.appendingPathComponent(indexFileName)
    }

    func reloadRecords() {
        guard let data = try? Data(contentsOf: indexURL),
              let decoded = try? JSONDecoder().decode([IntrusionRecord].self, from: data) else {
            records = []
            return
        }
        records = decoded.sorted { $0.capturedAt > $1.capturedAt }
    }

    /// Called when a password unlock attempt fails.
    func recordIntrusionAttemptIfEnabled() {
        guard AppConfig.shared.securityIntrusionAlertEnabled else {
            AppLogger.info("intrusion skipped — feature disabled", category: .security)
            return
        }
        let record = appendRecord(imageFileName: nil)
        AppLogger.info("intrusion attempt logged id=\(record.id)", category: .security)

        Task {
            await attachPhotoIfPossible(to: record.id)
        }
    }

    /// Manual test from Settings — verifies camera + storage pipeline.
    func recordTestAttempt() async -> Bool {
        let record = appendRecord(imageFileName: nil)
        await attachPhotoIfPossible(to: record.id)
        reloadRecords()
        return records.first(where: { $0.id == record.id })?.hasPhoto == true
    }

    func delete(_ record: IntrusionRecord) {
        deleteRecords(withIDs: [record.id])
    }

    func delete(at offsets: IndexSet) {
        let ids = offsets.map { records[$0].id }
        deleteRecords(withIDs: ids)
    }

    func deleteAll() {
        let imageURLs = records.compactMap(\.imageURL)
        records = []
        persistIndex()
        try? fileManager.removeItem(at: indexURL)
        scheduleImageFileRemovals(imageURLs)
        purgeOrphanImageFilesAsync()
    }

    // MARK: - Retention

    /// Purges records older than 30 days, then enforces the 100-item FIFO cap.
    func enforceRetentionPolicy() {
        var changed = false
        let cutoff = Date().addingTimeInterval(-IntrusionRetentionPolicy.maxRecordAge)
        let expired = records.filter { $0.capturedAt < cutoff }
        if !expired.isEmpty {
            deleteRecords(withIDs: expired.map(\.id), persistImmediately: false)
            changed = true
        }

        while records.count > IntrusionRetentionPolicy.maxRecordCount {
            guard let oldest = records.last else { break }
            deleteRecords(withIDs: [oldest.id], persistImmediately: false)
            changed = true
        }

        if changed {
            persistIndex()
        }
        purgeOrphanImageFilesAsync()
    }

    // MARK: - Private persistence

    private func deleteRecords(withIDs ids: [UUID], persistImmediately: Bool = true) {
        guard !ids.isEmpty else { return }
        let idSet = Set(ids)
        let doomed = records.filter { idSet.contains($0.id) }
        let imageURLs = doomed.compactMap(\.imageURL)
        records.removeAll { idSet.contains($0.id) }
        if persistImmediately {
            persistIndex()
        }
        scheduleImageFileRemovals(imageURLs)
    }

    /// Physically removes JPEG files on a background queue.
    private func scheduleImageFileRemovals(_ urls: [URL]) {
        guard !urls.isEmpty else { return }
        let paths = urls.map(\.path)
        fileDeletionQueue.async {
            let fm = FileManager.default
            for path in paths where fm.fileExists(atPath: path) {
                do {
                    try fm.removeItem(atPath: path)
                } catch {
                    AppLogger.error("intrusion image delete failed \(path): \(error)", category: .security)
                }
            }
        }
    }

    /// Deletes image files on disk that are not referenced by the index.
    private func purgeOrphanImageFilesAsync() {
        let known = Set(records.compactMap(\.imageFileName))
        let directory = storageDirectory
        fileDeletionQueue.async {
            let fm = FileManager.default
            guard let names = try? fm.contentsOfDirectory(atPath: directory.path) else { return }
            for name in names where name != "index.json" && !known.contains(name) {
                let path = directory.appendingPathComponent(name).path
                try? fm.removeItem(atPath: path)
            }
        }
    }

    func requestCameraAccessIfNeeded() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }

    @discardableResult
    private func appendRecord(imageFileName: String?) -> IntrusionRecord {
        let record = IntrusionRecord(id: UUID(), capturedAt: Date(), imageFileName: imageFileName)
        records.insert(record, at: 0)
        persistIndex()
        enforceRetentionPolicy()
        return record
    }

    private func attachPhotoIfPossible(to recordID: UUID) async {
        guard await requestCameraAccessIfNeeded() else {
            AppLogger.warning("intrusion photo skipped — no camera permission", category: .security)
            return
        }

        guard let imageData = await IntrusionCameraCapture.captureFrontPhotoJPEG() else {
            AppLogger.warning("intrusion photo capture failed", category: .security)
            return
        }

        let fileName = "\(recordID.uuidString).jpg"
        let fileURL = storageDirectory.appendingPathComponent(fileName)
        do {
            try imageData.write(to: fileURL, options: .atomic)
            updateRecord(recordID, imageFileName: fileName)
            AppLogger.info("intrusion photo saved \(fileName)", category: .security)
        } catch {
            AppLogger.error("intrusion photo write failed: \(error)", category: .security)
        }
    }

    private func updateRecord(_ id: UUID, imageFileName: String) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        let existing = records[index]
        records[index] = IntrusionRecord(
            id: existing.id,
            capturedAt: existing.capturedAt,
            imageFileName: imageFileName
        )
        persistIndex()
    }

    private func persistIndex() {
        guard let data = try? JSONEncoder().encode(records) else {
            AppLogger.error("intrusion index encode failed", category: .security)
            return
        }
        do {
            try data.write(to: indexURL, options: .atomic)
        } catch {
            AppLogger.error("intrusion index write failed: \(error)", category: .security)
        }
    }
}

// MARK: - Front-camera capture (main-thread session, iOS 26 safe)

private enum IntrusionCameraCapture {
    private static var activeCapturer: FrontCameraCapturer?

    @MainActor
    static func captureFrontPhotoJPEG() async -> Data? {
        guard await ensureCameraPermission() else { return nil }

        return await withCheckedContinuation { continuation in
            var finished = false
            let finish: (Data?) -> Void = { data in
                guard !finished else { return }
                finished = true
                activeCapturer = nil
                continuation.resume(returning: data)
            }

            let capturer = FrontCameraCapturer(completion: finish)
            activeCapturer = capturer
            capturer.start()

            DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                finish(nil)
            }
        }
    }

    @MainActor
    private static func ensureCameraPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }
}

@MainActor
private final class FrontCameraCapturer: NSObject, AVCapturePhotoCaptureDelegate {
    private let completion: (Data?) -> Void
    private let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var input: AVCaptureDeviceInput?

    init(completion: @escaping (Data?) -> Void) {
        self.completion = completion
    }

    func start() {
        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let device = DeviceCapabilities.frontCameraDevice(),
              let deviceInput = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(deviceInput),
              session.canAddOutput(output) else {
            session.commitConfiguration()
            completion(nil)
            return
        }

        input = deviceInput
        session.addInput(deviceInput)
        session.addOutput(output)
        session.commitConfiguration()

        session.startRunning()

        // Warm up — immediate capture often returns empty on real devices.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self, self.session.isRunning else {
                self?.stop()
                self?.completion(nil)
                return
            }
            let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            if #available(iOS 16.0, *) {
                settings.maxPhotoDimensions = self.output.maxPhotoDimensions
            }
            self.output.capturePhoto(with: settings, delegate: self)
        }
    }

    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        let data = photo.fileDataRepresentation()
        let captureError = error
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let captureError {
                AppLogger.error("AVCapturePhoto error: \(captureError)", category: .security)
            }
            stop()
            completion(data)
        }
    }

    private func stop() {
        session.stopRunning()
        if let input, session.inputs.contains(input) {
            session.removeInput(input)
        }
        if session.outputs.contains(output) {
            session.removeOutput(output)
        }
    }
}