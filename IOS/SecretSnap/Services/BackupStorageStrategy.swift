import Foundation

// MARK: - Storage kind

enum BackupStorageKind: String, CaseIterable, Identifiable, Hashable, Sendable {
    case local
    case iCloud

    var id: String { rawValue }
}

// MARK: - Availability

enum BackupUnavailableReason: Equatable, Hashable, Sendable {
    case notSignedInToICloud
    case fileEvicted
    case syncTimeout
}

enum BackupAvailability: Equatable, Hashable, Sendable {
    case ready
    /// iCloud metadata is visible but the file is not materialized on device.
    case cloudOnly
    case downloading(progress: Double?)
    case unavailable(BackupUnavailableReason)

    var isRestorable: Bool {
        if case .ready = self { return true }
        return false
    }
}

extension BackupUnavailableReason {
    var backupError: BackupError {
        switch self {
        case .notSignedInToICloud: return .iCloudUnavailable
        case .fileEvicted: return .localFileMissing
        case .syncTimeout: return .stillSyncing
        }
    }
}

// MARK: - Strategy protocols

@MainActor
protocol BackupStorageStrategy {
    var kind: BackupStorageKind { get }
    var isAvailable: Bool { get }

    func listBackups() -> [BackupFileEntry]
    func resolveForRestore(_ entry: BackupFileEntry) async throws -> URL
    func deleteBackup(_ entry: BackupFileEntry) async throws
    func availability(for entry: BackupFileEntry) -> BackupAvailability
}

protocol BackupWriteStorageStrategy: BackupStorageStrategy {
    func persistBackup(from stagingURL: URL, fileName: String) async throws -> URL
}

// MARK: - Local strategy

/// Persists backups under `Application Support/LocalBackups/` — never the iCloud
/// ubiquity container or sandbox Documents.
@MainActor
struct LocalBackupStorageStrategy: BackupWriteStorageStrategy {
    let kind: BackupStorageKind = .local
    private let fileManager = FileManager.default

    var isAvailable: Bool { true }

    private var backupDirectory: URL {
        BackupService.shared.backupDirectory
    }

    func listBackups() -> [BackupFileEntry] {
        let urls = (try? fileManager.contentsOfDirectory(
            at: backupDirectory,
            includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        return urls
            .filter { ICloudBackupManager.isBackupFileName($0.lastPathComponent) }
            .compactMap { url -> BackupFileEntry? in
                let values = try? url.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
                let modified = values?.contentModificationDate ?? Date.distantPast
                let size = Int64(values?.fileSize ?? 0)
                guard size > 0 else { return nil }
                let entry = BackupFileEntry(
                    url: url,
                    modifiedAt: modified,
                    size: size,
                    storage: .local,
                    availability: BackupService.shared.isBackupReadable(at: url)
                        ? .ready
                        : .unavailable(.fileEvicted)
                )
                return entry
            }
            .sorted { $0.modifiedAt > $1.modifiedAt }
    }

    func resolveForRestore(_ entry: BackupFileEntry) async throws -> URL {
        let canonical = backupDirectory.appendingPathComponent(entry.fileName)
        guard BackupService.shared.isBackupReadable(at: canonical) else {
            throw BackupError.localFileMissing
        }
        return canonical
    }

    func deleteBackup(_ entry: BackupFileEntry) async throws {
        let url = backupDirectory.appendingPathComponent(entry.fileName)
        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }

    func availability(for entry: BackupFileEntry) -> BackupAvailability {
        let canonical = backupDirectory.appendingPathComponent(entry.fileName)
        return BackupService.shared.isBackupReadable(at: canonical)
            ? .ready
            : .unavailable(.fileEvicted)
    }

    func persistBackup(from stagingURL: URL, fileName: String) async throws -> URL {
        let dest = backupDirectory.appendingPathComponent(fileName)
        if fileManager.fileExists(atPath: dest.path) {
            try fileManager.removeItem(at: dest)
        }
        try fileManager.copyItem(at: stagingURL, to: dest)
        try BackupService.shared.verifyLocalBackupIsolation(at: dest)
        guard BackupService.shared.isBackupReadable(at: dest) else {
            throw BackupError.inaccessibleBackup
        }
        return dest
    }
}

// MARK: - Cloud strategy

@MainActor
struct CloudBackupStorageStrategy: BackupWriteStorageStrategy {
    let kind: BackupStorageKind = .iCloud
    private let fileManager = FileManager.default
    private let iCloud = ICloudBackupManager.shared

    var isAvailable: Bool {
        iCloud.isAvailable
    }

    func listBackups() -> [BackupFileEntry] {
        guard isAvailable else { return [] }
        return iCloud.listCloudBackups().map { entry in
            var updated = entry
            updated.availability = availability(for: entry)
            return updated
        }
    }

    func resolveForRestore(_ entry: BackupFileEntry) async throws -> URL {
        guard isAvailable else { throw BackupError.iCloudUnavailable }

        switch availability(for: entry) {
        case .unavailable(let reason):
            throw reason.backupError
        case .ready:
            break
        case .cloudOnly:
            break
        case .downloading(_):
            break
        }

        do {
            try await iCloud.ensureDownloaded(at: entry.url)
        } catch is ICloudBackupError {
            throw BackupError.stillSyncing
        }

        guard BackupService.shared.isBackupReadable(at: entry.url) else {
            throw BackupError.stillSyncing
        }

        let stagingDir = fileManager.temporaryDirectory
            .appendingPathComponent("RestoreStaging", isDirectory: true)
        try fileManager.createDirectory(at: stagingDir, withIntermediateDirectories: true)

        let local = try await iCloud.materializeToLocal(
            from: entry.url,
            localDirectory: stagingDir,
            skipIfPresent: false,
            ensureDownload: false
        )
        return try BackupService.shared.requireReadableBackupFile(at: local)
    }

    func deleteBackup(_ entry: BackupFileEntry) async throws {
        guard isAvailable else { throw BackupError.iCloudUnavailable }
        try iCloud.deleteBackup(at: entry.url)
    }

    func availability(for entry: BackupFileEntry) -> BackupAvailability {
        guard isAvailable else { return .unavailable(.notSignedInToICloud) }
        guard fileManager.fileExists(atPath: entry.url.path) else {
            return .unavailable(.fileEvicted)
        }

        if !fileManager.isUbiquitousItem(at: entry.url) {
            return BackupService.shared.isBackupReadable(at: entry.url) ? .ready : .unavailable(.fileEvicted)
        }

        // Metadata-only — never read file bytes here (that would trigger download).
        let values = try? entry.url.resourceValues(forKeys: [
            .ubiquitousItemDownloadingStatusKey,
            .ubiquitousItemIsDownloadingKey,
        ])

        if values?.ubiquitousItemIsDownloading == true {
            return .downloading(progress: nil)
        }

        guard let downloadStatus = values?.ubiquitousItemDownloadingStatus else {
            return .cloudOnly
        }

        return ICloudBackupManager.isDownloadedCurrent(downloadStatus) ? .ready : .cloudOnly
    }

    func persistBackup(from stagingURL: URL, fileName: String) async throws -> URL {
        guard isAvailable else { throw BackupError.iCloudUnavailable }
        guard let cloudURL = try await iCloud.uploadBackup(from: stagingURL) else {
            throw BackupError.iCloudUnavailable
        }
        try await iCloud.ensureDownloaded(at: cloudURL)
        return cloudURL
    }
}
