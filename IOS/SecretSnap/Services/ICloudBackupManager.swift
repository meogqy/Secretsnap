import Foundation

enum ICloudBackupError: LocalizedError, Equatable {
    case unavailable
    case downloadTimedOut

    var errorDescription: String? {
        switch self {
        case .unavailable: return L10n.iCloudBackupUnavailable
        case .downloadTimedOut: return L10n.iCloudBackupDownloadTimedOut
        }
    }
}

/// Manages encrypted backup zips inside the app's iCloud ubiquity container.
/// Used when the user explicitly chooses iCloud as the backup/restore destination.
/// Files live under `UbiquityContainer/Documents/Backups/` — separate from on-device
/// local backups in `Application Support/LocalBackups/`.
/// Syncs across devices signed into the same Apple ID — no `fileImporter` scope needed.
@MainActor
final class ICloudBackupManager {
    static let shared = ICloudBackupManager()

    static let containerIdentifier = "iCloud.com.secretsnap.app"
    static let backupsFolderName = "Backups"
    static let backupNamePrefixes = ["secretsnap_backup_", "lubanlock_backup_"]

    private let fileManager = FileManager.default

    private init() {}

    // MARK: - Availability

    var isAvailable: Bool {
        fileManager.ubiquityIdentityToken != nil
    }

    // MARK: - Paths

    func cloudBackupsDirectoryURL() -> URL? {
        guard isAvailable,
              let root = fileManager.url(forUbiquityContainerIdentifier: Self.containerIdentifier)
                ?? fileManager.url(forUbiquityContainerIdentifier: nil) else {
            return nil
        }
        return root
            .appendingPathComponent("Documents", isDirectory: true)
            .appendingPathComponent(Self.backupsFolderName, isDirectory: true)
    }

    static func isBackupFileName(_ fileName: String) -> Bool {
        let lower = fileName.lowercased()
        guard lower.hasSuffix(".zip") else { return false }
        return backupNamePrefixes.contains { lower.hasPrefix($0) }
    }

    func cloudBackupURL(forFileName fileName: String) -> URL? {
        guard Self.isBackupFileName(fileName),
              let cloudDir = cloudBackupsDirectoryURL() else {
            return nil
        }
        let url = cloudDir.appendingPathComponent(fileName)
        return fileManager.fileExists(atPath: url.path) ? url : nil
    }

    // MARK: - Upload

    /// Uploads to iCloud and guarantees the sandbox copy remains readable for local restore.
    func uploadAndPinLocalBackup(from localURL: URL) async throws -> URL? {
        guard let cloudURL = try await uploadBackup(from: localURL) else { return nil }
        try pinReadableLocalCopy(localURL: localURL, masterURL: cloudURL)
        return cloudURL
    }

    /// Copies a local sandbox backup into the iCloud Documents container.
    /// Returns `nil` when iCloud is unavailable (local backup still succeeded).
    @discardableResult
    func uploadBackup(from localURL: URL) async throws -> URL? {
        guard isAvailable else { return nil }
        guard let cloudDir = try ensureCloudBackupsDirectory() else { return nil }

        let dest = cloudDir.appendingPathComponent(localURL.lastPathComponent)
        if fileManager.fileExists(atPath: dest.path) {
            try fileManager.removeItem(at: dest)
        }
        try fileManager.copyItem(at: localURL, to: dest)
        try await ensureDownloaded(at: dest)
        return dest
    }

    /// Re-copy from iCloud when the sandbox master was evicted or truncated after upload.
    private func pinReadableLocalCopy(localURL: URL, masterURL: URL) throws {
        let localSize = (try? localURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        let masterSize = (try? masterURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        guard masterSize > 0 else { return }

        let localReadable = localSize > 0 && fileManager.isReadableFile(atPath: localURL.path)
        if localReadable, let handle = try? FileHandle(forReadingFrom: localURL) {
            defer { try? handle.close() }
            if handle.readData(ofLength: 1).count == 1 {
                return
            }
        }

        if fileManager.fileExists(atPath: localURL.path) {
            try fileManager.removeItem(at: localURL)
        }
        try fileManager.copyItem(at: masterURL, to: localURL)
    }

    // MARK: - Listing

    func listCloudBackups() -> [BackupFileEntry] {
        guard let cloudDir = cloudBackupsDirectoryURL(),
              fileManager.fileExists(atPath: cloudDir.path) else {
            return []
        }

        let metadataKeys: [URLResourceKey] = [
            .contentModificationDateKey,
            .fileSizeKey,
            .ubiquitousItemDownloadingStatusKey,
        ]

        let urls = (try? fileManager.contentsOfDirectory(
            at: cloudDir,
            includingPropertiesForKeys: metadataKeys,
            options: [.skipsHiddenFiles]
        )) ?? []

        return urls
            .filter { Self.isBackupFileName($0.lastPathComponent) }
            .compactMap { url -> BackupFileEntry? in
                let values = try? url.resourceValues(forKeys: Set(metadataKeys))
                let modified = values?.contentModificationDate ?? Date.distantPast
                let size = Int64(values?.fileSize ?? 0)
                return BackupFileEntry(
                    url: url,
                    modifiedAt: modified,
                    size: size,
                    storage: .iCloud
                )
            }
            .sorted { $0.modifiedAt > $1.modifiedAt }
    }

    // MARK: - Launch sync

    /// Pulls iCloud backups into the local sandbox so restore can read them
    /// without security-scoped URLs. Safe to call on every launch.
    @discardableResult
    func syncCloudBackupsToLocal(localDirectory: URL) async -> Int {
        guard isAvailable else { return 0 }
        guard let cloudDir = cloudBackupsDirectoryURL() else { return 0 }

        let cloudEntries = listCloudBackups()
        guard !cloudEntries.isEmpty else { return 0 }

        var imported = 0
        for entry in cloudEntries {
            do {
                _ = try await materializeToLocal(from: entry.url, localDirectory: localDirectory, skipIfPresent: true)
                imported += 1
            } catch {
                AppLogger.warning(
                    "iCloud backup sync skipped \(entry.fileName): \(error.localizedDescription)",
                    category: .general
                )
            }
        }
        _ = cloudDir
        return imported
    }

    /// Ensures a cloud (or local) backup URL is readable from the sandbox.
    func materializeToLocal(
        from sourceURL: URL,
        localDirectory: URL,
        skipIfPresent: Bool = false,
        ensureDownload: Bool = true
    ) async throws -> URL {
        if sourceURL.path.hasPrefix(localDirectory.standardizedFileURL.path) {
            return sourceURL
        }

        if ensureDownload {
            try await ensureDownloaded(at: sourceURL)
        }

        let dest = localDirectory.appendingPathComponent(sourceURL.lastPathComponent)
        if skipIfPresent, fileManager.fileExists(atPath: dest.path) {
            return dest
        }
        if fileManager.fileExists(atPath: dest.path) {
            try fileManager.removeItem(at: dest)
        }
        try fileManager.copyItem(at: sourceURL, to: dest)
        return dest
    }

    /// Deletes a backup zip from the iCloud Documents container.
    func deleteBackup(at url: URL) throws {
        guard isAvailable, fileManager.fileExists(atPath: url.path) else { return }
        try fileManager.removeItem(at: url)
    }

    // MARK: - Download

    static func isDownloadedCurrent(_ status: URLUbiquitousItemDownloadingStatus) -> Bool {
        status == URLUbiquitousItemDownloadingStatus.current
    }

    func ensureDownloaded(at url: URL) async throws {
        if !fileManager.isUbiquitousItem(at: url) {
            guard fileManager.isReadableFile(atPath: url.path) else {
                throw BackupError.inaccessibleBackup
            }
            return
        }

        var values = try url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
        if let status = values.ubiquitousItemDownloadingStatus, Self.isDownloadedCurrent(status) {
            return
        }

        try fileManager.startDownloadingUbiquitousItem(at: url)

        for _ in 0..<120 {
            values = try url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey, .ubiquitousItemIsDownloadingKey])
            if Self.isDownloadedCurrent(values.ubiquitousItemDownloadingStatus ?? URLUbiquitousItemDownloadingStatus.notDownloaded) {
                return
            }
            try await Task.sleep(nanoseconds: 500_000_000)
        }
        throw ICloudBackupError.downloadTimedOut
    }

    // MARK: - Private

    private func ensureCloudBackupsDirectory() throws -> URL? {
        guard let url = cloudBackupsDirectoryURL() else { return nil }
        if !fileManager.fileExists(atPath: url.path) {
            try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
}
