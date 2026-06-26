import Foundation
@preconcurrency import SwiftData

struct BackupMetaV5: Codable {
    let photos: [PhotoBackup]
    let albums: [AlbumBackup]
    let albumPhotoRefs: [AlbumPhotoRefBackup]
    let createdAt: TimeInterval
    let backupVersion: Int
    let wrappedVMK: String
    let params: VaultProtectionParams

    static let currentVersion = 5
    static let fileName = "meta.json"
}

struct PhotoBackup: Codable {
    let fileName: String
    let importedAt: TimeInterval
    let lastModified: TimeInterval?
    let type: Int
    let size: Int64
    let uuid: String
}

struct AlbumBackup: Codable {
    let uuid: String
    let name: String
    let modifiedAt: TimeInterval?
}

struct AlbumPhotoRefBackup: Codable {
    let albumUUID: String
    let photoUUID: String
    let linkedAt: TimeInterval
    let pinned: Bool
}

@MainActor
final class BackupService {
    static let shared = BackupService()
    private let fileManager = FileManager.default
    private let localStrategy = LocalBackupStorageStrategy()
    private let cloudStrategy = CloudBackupStorageStrategy()

    /// Folder name for on-device-only backups (Application Support).
    static let localBackupFolderName = "LocalBackups"
    /// Legacy folder under sandbox Documents before physical isolation fix.
    private static let legacyLocalBackupFolderName = "Backups"

    /// On-device-only backup directory. Lives under Application Support so it
    /// never shares a path with the iCloud ubiquity container (`Documents/Backups`
    /// inside `url(forUbiquityContainerIdentifier:)`). Created lazily on first access.
    private(set) lazy var backupDirectory: URL = Self.makeLocalBackupDirectory(fileManager: fileManager)

    /// Builds the canonical local backup directory and migrates legacy `Documents/Backups` files.
    static func makeLocalBackupDirectory(fileManager: FileManager = .default) -> URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = appSupport.appendingPathComponent(localBackupFolderName, isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        migrateLegacyDocumentBackups(into: dir, fileManager: fileManager)
        verifyLocalBackupDirectoryIsolation(dir, fileManager: fileManager)
        return dir
    }

    /// Ensures a local backup file was written outside iCloud-managed storage.
    func verifyLocalBackupIsolation(at url: URL) throws {
        let canonicalRoot = backupDirectory.standardizedFileURL.path
        guard url.standardizedFileURL.path.hasPrefix(canonicalRoot) else {
            throw BackupError.inaccessibleBackup
        }
        if fileManager.isUbiquitousItem(at: url) {
            throw BackupError.inaccessibleBackup
        }
        if let ubiquityRoot = fileManager.url(forUbiquityContainerIdentifier: ICloudBackupManager.containerIdentifier),
           url.standardizedFileURL.path.hasPrefix(ubiquityRoot.standardizedFileURL.path) {
            throw BackupError.inaccessibleBackup
        }
    }

    /// True when the backup URL lives under sandbox Documents (Files app exposed).
    func isBackupExposedToFilesApp(_ url: URL) -> Bool {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return url.standardizedFileURL.path.hasPrefix(docs.standardizedFileURL.path)
    }

    private static func legacyDocumentBackupsDirectory(fileManager: FileManager) -> URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(legacyLocalBackupFolderName, isDirectory: true)
    }

    private static func migrateLegacyDocumentBackups(into target: URL, fileManager: FileManager) {
        let legacy = legacyDocumentBackupsDirectory(fileManager: fileManager)
        guard legacy.standardizedFileURL.path != target.standardizedFileURL.path,
              fileManager.fileExists(atPath: legacy.path) else {
            return
        }

        let urls = (try? fileManager.contentsOfDirectory(
            at: legacy,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []

        for source in urls where ICloudBackupManager.isBackupFileName(source.lastPathComponent) {
            let dest = target.appendingPathComponent(source.lastPathComponent)
            do {
                if fileManager.fileExists(atPath: dest.path) {
                    try fileManager.removeItem(at: dest)
                }
                if fileManager.isUbiquitousItem(at: source) {
                    let data = try Data(contentsOf: source)
                    try data.write(to: dest, options: .completeFileProtection)
                    try fileManager.removeItem(at: source)
                } else {
                    try fileManager.moveItem(at: source, to: dest)
                }
            } catch {
                AppLogger.warning(
                    "Legacy local backup migration skipped \(source.lastPathComponent): \(error.localizedDescription)",
                    category: .general
                )
            }
        }

        if let remaining = try? fileManager.contentsOfDirectory(atPath: legacy.path), remaining.isEmpty {
            try? fileManager.removeItem(at: legacy)
        }
    }

    private static func verifyLocalBackupDirectoryIsolation(_ directory: URL, fileManager: FileManager) {
        assert(
            !fileManager.isUbiquitousItem(at: directory),
            "Local backup root must not be an iCloud ubiquitous item"
        )
        if let ubiquityRoot = fileManager.url(forUbiquityContainerIdentifier: ICloudBackupManager.containerIdentifier) {
            assert(
                !directory.standardizedFileURL.path.hasPrefix(ubiquityRoot.standardizedFileURL.path),
                "Local backup root must not reside inside the iCloud ubiquity container"
            )
        }
        #if DEBUG
        AppLogger.info("Local backup directory: \(directory.path)", category: .general)
        #endif
    }

    func strategy(for kind: BackupStorageKind) -> any BackupStorageStrategy {
        switch kind {
        case .local: return localStrategy
        case .iCloud: return cloudStrategy
        }
    }

    func writeStrategy(for kind: BackupStorageKind) throws -> any BackupWriteStorageStrategy {
        let strategy = strategy(for: kind)
        guard strategy.isAvailable else {
            throw kind == .iCloud ? BackupError.iCloudUnavailable : BackupError.inaccessibleBackup
        }
        guard let writer = strategy as? any BackupWriteStorageStrategy else {
            throw BackupError.inaccessibleBackup
        }
        return writer
    }

    func listBackups(source: BackupStorageKind) -> [BackupFileEntry] {
        strategy(for: source).listBackups()
    }

    func resolveRestoreURL(for entry: BackupFileEntry, source: BackupStorageKind) async throws -> URL {
        try await strategy(for: source).resolveForRestore(entry)
    }

    func deleteBackup(_ entry: BackupFileEntry, source: BackupStorageKind) async throws {
        try await strategy(for: source).deleteBackup(entry)
    }

    /// Canonical on-disk location for a backup file name inside the sandbox.
    func canonicalBackupURL(forFileName fileName: String) -> URL {
        backupDirectory.appendingPathComponent(fileName)
    }

    /// True when the zip exists on disk with non-zero bytes that can be opened.
    func isBackupReadable(at url: URL) -> Bool {
        guard fileManager.fileExists(atPath: url.path),
              fileManager.isReadableFile(atPath: url.path),
              backupByteCount(at: url) > 0 else {
            return false
        }
        guard let handle = try? FileHandle(forReadingFrom: url) else { return false }
        defer { try? handle.close() }
        return handle.readData(ofLength: 1).count == 1
    }

    /// Ensures the zip exists and is non-empty before `ZipReader` touches it.
    func requireReadableBackupFile(at url: URL) throws -> URL {
        guard fileManager.fileExists(atPath: url.path),
              fileManager.isReadableFile(atPath: url.path),
              backupByteCount(at: url) > 0 else {
            throw BackupError.inaccessibleBackup
        }
        return url
    }

    /// Re-resolves a cached restore URL (e.g. from `fileImporter`) right before reading.
    func resolveLocalBackupURLForRestore(_ url: URL) throws -> URL {
        try requireReadableBackupFile(at: try resolveLocalBackupURL(preferred: url))
    }

    private func resolveLocalBackupURL(preferred: URL) throws -> URL {
        let fileName = preferred.lastPathComponent
        let canonical = backupDirectory.appendingPathComponent(fileName)
        if isBackupReadable(at: canonical) {
            return canonical
        }
        if preferred.standardizedFileURL.path != canonical.path,
           isBackupReadable(at: preferred.standardizedFileURL) {
            return preferred.standardizedFileURL
        }
        throw BackupError.localFileMissing
    }

    /// Delete a single local sandbox backup file by URL.
    @discardableResult
    func deleteLocalBackup(at url: URL) -> Bool {
        if fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }
        return !fileManager.fileExists(atPath: url.path)
    }

    /// Copies a user-picked backup (Files / iCloud / AirDrop) into the app
    /// sandbox while the security-scoped URL from `fileImporter` is valid.
    /// Restore always reads from this folder so reinstall + external pick works.
    func importExternalBackup(from source: URL) throws -> URL {
        let accessing = source.startAccessingSecurityScopedResource()
        defer { if accessing { source.stopAccessingSecurityScopedResource() } }

        guard source.isFileURL else { throw BackupError.inaccessibleBackup }
        guard fileManager.isReadableFile(atPath: source.path) else {
            throw BackupError.inaccessibleBackup
        }

        let fileName = source.lastPathComponent
        guard fileName.lowercased().hasSuffix(".zip") else {
            throw BackupError.invalidBackup
        }

        let dest = backupDirectory.appendingPathComponent(fileName)
        if fileManager.fileExists(atPath: dest.path) {
            try fileManager.removeItem(at: dest)
        }
        try fileManager.copyItem(at: source, to: dest)
        try verifyLocalBackupIsolation(at: dest)
        return dest
    }

    // MARK: - Create Backup (ZIP, store-only)

    func createBackup(
        destination: BackupStorageKind,
        modelContext: ModelContext,
        password: String,
        onProgress: @escaping (Double) -> Void
    ) async throws -> URL {
        guard let protection = VaultProtectionStore.shared.getProtection(type: .password) else {
            throw BackupError.noPasswordProtection
        }

        let photos = try modelContext.fetch(FetchDescriptor<PhotoItem>())
        let albums = try modelContext.fetch(FetchDescriptor<AlbumItem>())
        let refs = try modelContext.fetch(FetchDescriptor<AlbumPhotoRef>())

        let meta = BackupMetaV5(
            photos: photos.map {
                PhotoBackup(
                    fileName: $0.fileName,
                    importedAt: $0.importedAt,
                    lastModified: $0.lastModified,
                    type: $0.typeRaw,
                    size: $0.size,
                    uuid: $0.uuid
                )
            },
            albums: albums.map {
                AlbumBackup(uuid: $0.uuid, name: $0.name, modifiedAt: $0.modifiedAt)
            },
            albumPhotoRefs: refs.map {
                AlbumPhotoRefBackup(
                    albumUUID: $0.albumUUID,
                    photoUUID: $0.photoUUID,
                    linkedAt: $0.linkedAt,
                    pinned: $0.pinned
                )
            },
            createdAt: Date().timeIntervalSince1970 * 1000,
            backupVersion: BackupMetaV5.currentVersion,
            wrappedVMK: protection.wrappedVMK.base64EncodedString(),
            params: protection.params
        )

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let fileName = "secretsnap_backup_\(formatter.string(from: Date())).zip"
        let stagingDir = fileManager.temporaryDirectory
            .appendingPathComponent("BackupStaging", isDirectory: true)
        try fileManager.createDirectory(at: stagingDir, withIntermediateDirectories: true)
        let zipURL = stagingDir.appendingPathComponent(fileName)

        if fileManager.fileExists(atPath: zipURL.path) {
            try fileManager.removeItem(at: zipURL)
        }

        let metaData = try JSONEncoder().encode(meta)
        let storage = VaultFileStorage.shared

        struct Entry {
            let path: String
            let data: Data
        }
        var entries: [Entry] = []
        entries.append(Entry(path: BackupMetaV5.fileName, data: metaData))

        let total = max(photos.count, 1)
        for (index, photo) in photos.enumerated() {
            let mainURL = storage.fileURL(for: photo.internalFileName)
            if fileManager.fileExists(atPath: mainURL.path) {
                let data = try Data(contentsOf: mainURL)
                entries.append(Entry(path: photo.internalFileName, data: data))
            }
            let thumbURL = storage.fileURL(for: photo.internalThumbnailFileName)
            if fileManager.fileExists(atPath: thumbURL.path) {
                let data = try Data(contentsOf: thumbURL)
                entries.append(Entry(path: photo.internalThumbnailFileName, data: data))
            }
            onProgress(Double(index + 1) / Double(total))
        }

        try ZipWriter.write(entries: entries.map { ($0.path, $0.data) }, to: zipURL)
        guard fileManager.fileExists(atPath: zipURL.path),
              fileManager.isReadableFile(atPath: zipURL.path),
              backupByteCount(at: zipURL) > 0 else {
            throw BackupError.inaccessibleBackup
        }
        onProgress(1.0)

        let writer = try writeStrategy(for: destination)
        let finalURL = try await writer.persistBackup(from: zipURL, fileName: fileName)
        try? fileManager.removeItem(at: stagingDir)
        return finalURL
    }

    func backupEntrySize(at url: URL) -> Int64 {
        backupByteCount(at: url)
    }

    private func backupByteCount(at url: URL) -> Int64 {
        let values = try? url.resourceValues(forKeys: [.fileSizeKey])
        return Int64(values?.fileSize ?? 0)
    }

    // MARK: - Validate Backup (no side effects)

    /// Reads and validates a backup once; reuse the returned entries in `restoreBackup`.
    func loadValidatedBackupEntries(from zipURL: URL, password: String) throws -> [String: Data] {
        let resolved = try requireReadableBackupFile(at: zipURL)
        let entries = try readBackupEntries(from: resolved)
        let meta = try decodeBackupMeta(from: entries)
        try assertBackupHasEncryptedPayload(entries)
        let vmk = try unlockBackupVMK(meta: meta, password: password)
        try verifyBackupPayload(vmk: vmk, entries: entries, photos: meta.photos, requireProbe: meta.params.vmkDigest == nil)
        return entries
    }

    nonisolated func validateBackup(at zipURL: URL, password: String) throws -> BackupMetaV5 {
        let entries = try readBackupEntries(from: zipURL)
        let meta = try decodeBackupMeta(from: entries)
        try assertBackupHasEncryptedPayload(entries)
        let vmk = try unlockBackupVMK(meta: meta, password: password)
        try verifyBackupPayload(vmk: vmk, entries: entries, photos: meta.photos, requireProbe: meta.params.vmkDigest == nil)
        return meta
    }

    // MARK: - Restore Backup

    func restoreBackup(
        from zipURL: URL,
        password: String,
        modelContext: ModelContext,
        prefetchedEntries: [String: Data]? = nil,
        onProgress: @escaping (Double) -> Void
    ) async throws {
        let entries: [String: Data]
        let meta: BackupMetaV5
        if let prefetchedEntries {
            entries = prefetchedEntries
            meta = try decodeBackupMeta(from: entries)
            _ = try unlockBackupVMK(meta: meta, password: password)
        } else {
            let resolved = try requireReadableBackupFile(at: zipURL)
            entries = try readBackupEntries(from: resolved)
            meta = try decodeBackupMeta(from: entries)
            let vmk = try unlockBackupVMK(meta: meta, password: password)
            try verifyBackupPayload(vmk: vmk, entries: entries, photos: meta.photos, requireProbe: meta.params.vmkDigest == nil)
        }
        let vmk = try unlockBackupVMK(meta: meta, password: password)

        let storage = VaultFileStorage.shared
        let total = Double(max(meta.photos.count, 1))

        for (index, photo) in meta.photos.enumerated() {
            let mainName = photo.uuid + CryptoConstants.cryptExtension
            if let data = entries[mainName] {
                try data.write(to: storage.fileURL(for: mainName), options: .completeFileProtection)
            }
            let thumbName = photo.uuid + CryptoConstants.thumbnailExtension
            if let data = entries[thumbName] {
                try data.write(to: storage.fileURL(for: thumbName), options: .completeFileProtection)
            }
            onProgress(Double(index + 1) / total)
        }

        for photoMeta in meta.photos {
            let uuid = photoMeta.uuid
            let existing = try modelContext.fetch(FetchDescriptor<PhotoItem>(predicate: #Predicate { $0.uuid == uuid }))
            if existing.isEmpty {
                modelContext.insert(PhotoItem(
                    uuid: photoMeta.uuid,
                    fileName: photoMeta.fileName,
                    importedAt: photoMeta.importedAt,
                    type: PhotoType(rawValue: photoMeta.type) ?? .jpeg,
                    size: photoMeta.size,
                    lastModified: photoMeta.lastModified
                ))
            }
        }

        for albumMeta in meta.albums {
            let uuid = albumMeta.uuid
            let existing = try modelContext.fetch(FetchDescriptor<AlbumItem>(predicate: #Predicate { $0.uuid == uuid }))
            if existing.isEmpty {
                modelContext.insert(AlbumItem(uuid: albumMeta.uuid, name: albumMeta.name, modifiedAt: albumMeta.modifiedAt ?? 0))
            }
        }

        for ref in meta.albumPhotoRefs {
            let albumUUID = ref.albumUUID
            let photoUUID = ref.photoUUID
            let existing = try modelContext.fetch(
                FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID && $0.photoUUID == photoUUID })
            )
            if existing.isEmpty {
                modelContext.insert(AlbumPhotoRef(
                    albumUUID: ref.albumUUID,
                    photoUUID: ref.photoUUID,
                    linkedAt: ref.linkedAt,
                    pinned: ref.pinned
                ))
            }
        }

        try modelContext.save()
        applyRestoredVaultKey(meta: meta, vmk: vmk)
        onProgress(1.0)
    }

    /// After a successful restore, re-install the backup's password protection
    /// and active session VMK so ciphertext matches what the UI decrypts with.
    /// Required for reinstall / disaster recovery where setup created a new VMK.
    private func applyRestoredVaultKey(meta: BackupMetaV5, vmk: Data) {
        VaultService.shared.applyBackupPasswordProtection(from: meta)
        SessionRepository.shared.setSession(VaultSession(vmk: vmk), scope: .primary)
        VaultDataStore.shared.setActiveScope(.primary)
        PasswordVaultProtectionHandler.migrateVerifierIfNeeded(vmk: vmk)
        AppConfig.shared.biometricAuthenticationEnabled = false
        VaultStoreNotifications.postDataDidChange()
    }

    private nonisolated func readBackupEntries(from zipURL: URL) throws -> [String: Data] {
        let accessing = zipURL.startAccessingSecurityScopedResource()
        defer { if accessing { zipURL.stopAccessingSecurityScopedResource() } }

        let fm = FileManager.default
        guard fm.fileExists(atPath: zipURL.path),
              fm.isReadableFile(atPath: zipURL.path) else {
            throw BackupError.inaccessibleBackup
        }
        let size = (try? zipURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        guard size > 0 else {
            throw BackupError.inaccessibleBackup
        }

        do {
            return try ZipReader.read(from: zipURL)
        } catch let error as BackupError {
            throw error
        } catch {
            if (error as NSError).domain == NSCocoaErrorDomain,
               (error as NSError).code == NSFileReadNoSuchFileError {
                throw BackupError.inaccessibleBackup
            }
            throw error
        }
    }

    // MARK: - Backup password verification

    private nonisolated func decodeBackupMeta(from entries: [String: Data]) throws -> BackupMetaV5 {
        guard let metaData = entries[BackupMetaV5.fileName] else {
            throw BackupError.invalidBackup
        }
        let meta = try JSONDecoder().decode(BackupMetaV5.self, from: metaData)
        guard meta.backupVersion == BackupMetaV5.currentVersion else {
            throw BackupError.invalidBackup
        }
        return meta
    }

    private nonisolated func assertBackupHasEncryptedPayload(_ entries: [String: Data]) throws {
        let photoEntryCount = entries.keys.filter { $0.hasSuffix(CryptoConstants.cryptExtension) }.count
        guard photoEntryCount > 0 else {
            throw BackupError.invalidBackup
        }
    }

    /// Decrypt and authenticate the backup VMK before any restore side effects.
    private nonisolated func unlockBackupVMK(meta: BackupMetaV5, password: String) throws -> Data {
        guard let wrappedVMK = Data(base64Encoded: meta.wrappedVMK) else {
            throw BackupError.invalidBackup
        }
        let record = VaultProtectionRecord(
            id: "",
            type: .password,
            wrappedVMK: wrappedVMK,
            params: meta.params
        )
        do {
            return try PasswordVaultProtectionHandler().unlock(password: password, protection: record)
        } catch CryptoError.invalidPassword {
            throw BackupError.wrongPassword
        } catch {
            throw BackupError.wrongPassword
        }
    }

    /// When `vmkDigest` is absent (legacy backups), probe-decrypt one payload and
    /// verify known file signatures so wrong passwords cannot slip through CBC.
    private nonisolated func verifyBackupPayload(
        vmk: Data,
        entries: [String: Data],
        photos: [PhotoBackup],
        requireProbe: Bool
    ) throws {
        guard requireProbe else { return }
        guard let photo = photos.first else { return }

        let mainName = photo.uuid + CryptoConstants.cryptExtension
        guard let encrypted = entries[mainName],
              encrypted.count > 1 + CryptoConstants.ivSize else {
            throw BackupError.invalidBackup
        }

        let plain: Data
        do {
            plain = try CbcCryptoEngine().decryptToData(from: encrypted, vmk: vmk)
        } catch {
            throw BackupError.wrongPassword
        }

        let type = PhotoType(rawValue: photo.type) ?? .undefined
        guard Self.looksLikeValidPayload(plain, type: type) else {
            throw BackupError.wrongPassword
        }
    }

    private nonisolated static func looksLikeValidPayload(_ data: Data, type: PhotoType) -> Bool {
        guard data.count >= 4 else { return false }
        switch type {
        case .jpeg:
            return data.starts(with: [0xFF, 0xD8, 0xFF])
        case .png:
            return data.starts(with: [0x89, 0x50, 0x4E, 0x47])
        case .gif:
            return data.starts(with: Array("GIF".utf8))
        case .webp:
            return data.count >= 12
                && data.prefix(4) == Data("RIFF".utf8)
                && data.subdata(in: 8..<12) == Data("WEBP".utf8)
        case .heic:
            return data.count >= 12 && data.subdata(in: 4..<12) == Data("ftyp".utf8)
        case .mp4, .mov, .m4a:
            return data.count >= 8 && data.subdata(in: 4..<8) == Data("ftyp".utf8)
        case .mkv:
            return data.starts(with: [0x1A, 0x45, 0xDF, 0xA3])
        case .mp3:
            return data.starts(with: [0xFF, 0xFB]) || data.starts(with: [0x49, 0x44, 0x33]) // frame sync or ID3
        case .wav:
            return data.count >= 12
                && data.prefix(4) == Data("RIFF".utf8)
                && data.subdata(in: 8..<12) == Data("WAVE".utf8)
        case .flac:
            return data.starts(with: Array("fLaC".utf8))
        case .aac:
            return data.starts(with: [0xFF, 0xF1]) || data.starts(with: [0xFF, 0xF9])
        default:
            return data.count >= 16
        }
    }
}

enum BackupError: LocalizedError {
    case noPasswordProtection
    case invalidBackup
    case wrongPassword
    case inaccessibleBackup
    case stillSyncing
    case localFileMissing
    case iCloudUnavailable

    var errorDescription: String? {
        switch self {
        case .noPasswordProtection: return L10n.noPasswordProtection
        case .invalidBackup: return L10n.invalidBackup
        case .wrongPassword: return L10n.wrongBackupPassword
        case .inaccessibleBackup: return L10n.backupInaccessible
        case .stillSyncing: return L10n.backupStillSyncing
        case .localFileMissing: return L10n.backupLocalFileMissing
        case .iCloudUnavailable: return L10n.iCloudBackupUnavailable
        }
    }
}

/// Lightweight descriptor for a backup zip in the in-app Backups folder.
/// Shown in the restore picker so the user can pick a recent backup
/// without having to navigate the system Files app first.
struct BackupFileEntry: Identifiable, Hashable {
    let url: URL
    let modifiedAt: Date
    let size: Int64
    var storage: BackupStorageKind
    var availability: BackupAvailability

    init(
        url: URL,
        modifiedAt: Date,
        size: Int64,
        storage: BackupStorageKind,
        availability: BackupAvailability = .ready
    ) {
        self.url = url
        self.modifiedAt = modifiedAt
        self.size = size
        self.storage = storage
        self.availability = availability
    }

    var id: String { "\(storage.rawValue)|\(url.path)" }

    var fileName: String { url.lastPathComponent }

    /// Human-readable relative time, e.g. "2 min ago".
    var displayDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        formatter.locale = Locale.current
        return formatter.localizedString(for: modifiedAt, relativeTo: Date())
    }

    var displaySize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }
}

// MARK: - Minimal PKZIP 2.0 Writer (store-only, no compression)

enum ZipWriter {
    static func write(entries: [(path: String, data: Data)], to url: URL) throws {
        var data = Data()
        var centralDirectory = Data()
        var entryCount: UInt16 = 0
        var offset: UInt32 = 0

        for entry in entries {
            let nameData = Data(entry.path.utf8)
            let crc = crc32(entry.data)
            let size = UInt32(entry.data.count)

            var local = Data()
            local.appendUInt32(0x04034b50)
            local.appendUInt16(20)
            local.appendUInt16(0)
            local.appendUInt16(0)
            local.appendUInt16(0)
            local.appendUInt16(0)
            local.appendUInt32(crc)
            local.appendUInt32(size)
            local.appendUInt32(size)
            local.appendUInt16(UInt16(nameData.count))
            local.appendUInt16(0)
            local.append(nameData)
            data.append(local)
            data.append(entry.data)

            var central = Data()
            central.appendUInt32(0x02014b50)
            central.appendUInt16(20)
            central.appendUInt16(20)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt32(crc)
            central.appendUInt32(size)
            central.appendUInt32(size)
            central.appendUInt16(UInt16(nameData.count))
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt16(0)
            central.appendUInt32(0)
            central.appendUInt32(offset)
            central.append(nameData)
            centralDirectory.append(central)

            offset += UInt32(local.count + entry.data.count)
            entryCount += 1
        }

        let centralStart = offset
        data.append(centralDirectory)
        data.appendUInt32(0x06054b50)
        data.appendUInt16(0)
        data.appendUInt16(0)
        data.appendUInt16(entryCount)
        data.appendUInt16(entryCount)
        data.appendUInt32(UInt32(centralDirectory.count))
        data.appendUInt32(centralStart)
        data.appendUInt16(0)

        try data.write(to: url)
    }

    private static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data {
            let index = Int((crc ^ UInt32(byte)) & 0xFF)
            crc = (crc >> 8) ^ ZipWriter.crcTable[index]
        }
        return crc ^ 0xFFFFFFFF
    }

    private static let crcTable: [UInt32] = {
        var table = [UInt32](repeating: 0, count: 256)
        for i in 0..<256 {
            var c: UInt32 = UInt32(i)
            for _ in 0..<8 {
                c = (c & 1) != 0 ? (0xEDB88320 ^ (c >> 1)) : (c >> 1)
            }
            table[i] = c
        }
        return table
    }()
}

private extension Data {
    mutating func appendUInt16(_ value: UInt16) {
        var v = value.littleEndian
        Swift.withUnsafeBytes(of: &v) { buf in
            self.append(contentsOf: buf)
        }
    }
    mutating func appendUInt32(_ value: UInt32) {
        var v = value.littleEndian
        Swift.withUnsafeBytes(of: &v) { buf in
            self.append(contentsOf: buf)
        }
    }
}

// MARK: - Minimal PKZIP 2.0 Reader (store-only)

enum ZipReader {
    static func read(from url: URL) throws -> [String: Data] {
        let data = try Data(contentsOf: url)
        guard data.count >= 22 else { throw BackupError.invalidBackup }
        var eocdOffset = -1
        for i in stride(from: data.count - 22, through: 0, by: -1) {
            if data[i] == 0x50 && data[i + 1] == 0x4B && data[i + 2] == 0x05 && data[i + 3] == 0x06 {
                eocdOffset = i
                break
            }
        }
        guard eocdOffset >= 0 else { throw BackupError.invalidBackup }

        let entryCount = Int(read16(data, at: eocdOffset + 10))
        let centralStart = Int(read32(data, at: eocdOffset + 16))

        var entries: [String: Data] = [:]
        var pos = centralStart
        for _ in 0..<entryCount {
            guard data[pos] == 0x50 && data[pos + 1] == 0x4B &&
                  data[pos + 2] == 0x01 && data[pos + 3] == 0x02 else {
                throw BackupError.invalidBackup
            }
            let nameLen = Int(read16(data, at: pos + 28))
            let extraLen = Int(read16(data, at: pos + 30))
            let commentLen = Int(read16(data, at: pos + 32))
            let localOffset = Int(read32(data, at: pos + 42))
            let name = String(data: data.subdata(in: pos + 46 ..< pos + 46 + nameLen), encoding: .utf8) ?? ""
            pos += 46 + nameLen + extraLen + commentLen

            guard data[localOffset] == 0x50 && data[localOffset + 1] == 0x4B &&
                  data[localOffset + 2] == 0x03 && data[localOffset + 3] == 0x04 else {
                throw BackupError.invalidBackup
            }
            let lNameLen = Int(read16(data, at: localOffset + 26))
            let lExtraLen = Int(read16(data, at: localOffset + 28))
            let compressedSize = Int(read32(data, at: localOffset + 18))
            let dataStart = localOffset + 30 + lNameLen + lExtraLen
            entries[name] = data.subdata(in: dataStart ..< dataStart + compressedSize)
        }
        return entries
    }

    private static func read16(_ data: Data, at offset: Int) -> UInt16 {
        UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
    }

    private static func read32(_ data: Data, at offset: Int) -> UInt32 {
        UInt32(data[offset]) | (UInt32(data[offset + 1]) << 8) | (UInt32(data[offset + 2]) << 16) | (UInt32(data[offset + 3]) << 24)
    }
}
