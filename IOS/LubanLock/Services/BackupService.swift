import Foundation
import SwiftData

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
    static let extensionName = "lubanbackup"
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

    func createBackup(
        modelContext: ModelContext,
        password: String,
        onProgress: @escaping (Double) -> Void
    ) throws -> URL {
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
        let backupRoot = fileManager.temporaryDirectory
            .appendingPathComponent("lubanlock_backup_\(formatter.string(from: Date())).\(BackupMetaV5.extensionName)", isDirectory: true)

        if fileManager.fileExists(atPath: backupRoot.path) {
            try fileManager.removeItem(at: backupRoot)
        }
        try fileManager.createDirectory(at: backupRoot, withIntermediateDirectories: true)

        let metaData = try JSONEncoder().encode(meta)
        try metaData.write(to: backupRoot.appendingPathComponent(BackupMetaV5.fileName))

        let storage = VaultFileStorage.shared
        let total = Double(max(photos.count, 1))
        for (index, photo) in photos.enumerated() {
            let mainURL = storage.fileURL(for: photo.internalFileName)
            if fileManager.fileExists(atPath: mainURL.path) {
                try fileManager.copyItem(at: mainURL, to: backupRoot.appendingPathComponent(photo.internalFileName))
            }
            let thumbURL = storage.fileURL(for: photo.internalThumbnailFileName)
            if fileManager.fileExists(atPath: thumbURL.path) {
                try fileManager.copyItem(at: thumbURL, to: backupRoot.appendingPathComponent(photo.internalThumbnailFileName))
            }
            onProgress(Double(index + 1) / total)
        }

        onProgress(1.0)
        return backupRoot
    }

    func restoreBackup(
        from backupRoot: URL,
        password: String,
        modelContext: ModelContext,
        onProgress: @escaping (Double) -> Void
    ) async throws {
        let metaURL = backupRoot.appendingPathComponent(BackupMetaV5.fileName)
        let metaData = try Data(contentsOf: metaURL)
        let meta = try JSONDecoder().decode(BackupMetaV5.self, from: metaData)

        guard let saltB64 = meta.params.salt,
              let salt = Data(base64Encoded: saltB64),
              let iv = Data(base64Encoded: meta.params.iv),
              let wrappedVMK = Data(base64Encoded: meta.wrappedVMK) else {
            throw BackupError.invalidBackup
        }

        do {
            let kek = try KeyGenerator.derivePasswordKeyEncryptionKey(password: password, salt: salt)
            _ = try AESCBC.decrypt(data: wrappedVMK, key: kek, iv: iv)
        } catch {
            throw BackupError.wrongPassword
        }

        let storage = VaultFileStorage.shared
        let total = Double(max(meta.photos.count, 1))

        for (index, photo) in meta.photos.enumerated() {
            let mainName = photo.uuid + CryptoConstants.cryptExtension
            let source = backupRoot.appendingPathComponent(mainName)
            if fileManager.fileExists(atPath: source.path) {
                try fileManager.copyItem(at: source, to: storage.fileURL(for: mainName))
            }
            let thumbName = photo.uuid + CryptoConstants.thumbnailExtension
            let thumbSource = backupRoot.appendingPathComponent(thumbName)
            if fileManager.fileExists(atPath: thumbSource.path) {
                try fileManager.copyItem(at: thumbSource, to: storage.fileURL(for: thumbName))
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
        onProgress(1.0)
    }
}

enum BackupError: LocalizedError {
    case noPasswordProtection
    case invalidBackup
    case wrongPassword

    var errorDescription: String? {
        switch self {
        case .noPasswordProtection: return "未设置密码保护"
        case .invalidBackup: return "无效的备份文件"
        case .wrongPassword: return "备份密码错误"
        }
    }
}
