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

    // MARK: - Create Backup (ZIP, store-only, Android-compatible)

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
        let zipURL = fileManager.temporaryDirectory
            .appendingPathComponent("lubanlock_backup_\(formatter.string(from: Date())).zip")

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
        onProgress(1.0)
        return zipURL
    }

    // MARK: - Validate Backup (no side effects)

    nonisolated func validateBackup(at zipURL: URL, password: String) throws -> BackupMetaV5 {
        let entries = try ZipReader.read(from: zipURL)
        guard let metaData = entries[BackupMetaV5.fileName] else {
            throw BackupError.invalidBackup
        }
        let meta = try JSONDecoder().decode(BackupMetaV5.self, from: metaData)
        guard meta.backupVersion == BackupMetaV5.currentVersion else {
            throw BackupError.invalidBackup
        }
        let photoEntryCount = entries.keys.filter { $0.hasSuffix(CryptoConstants.cryptExtension) }.count
        guard photoEntryCount > 0 else {
            throw BackupError.invalidBackup
        }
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
        return meta
    }

    // MARK: - Restore Backup

    func restoreBackup(
        from zipURL: URL,
        password: String,
        modelContext: ModelContext,
        onProgress: @escaping (Double) -> Void
    ) async throws {
        let entries = try ZipReader.read(from: zipURL)
        let meta = try JSONDecoder().decode(BackupMetaV5.self, from: entries[BackupMetaV5.fileName] ?? Data())

        // Password already verified by validateBackup, but re-verify in case caller skipped
        guard let saltB64 = meta.params.salt,
              let salt = Data(base64Encoded: saltB64),
              let iv = Data(base64Encoded: meta.params.iv),
              let wrappedVMK = Data(base64Encoded: meta.wrappedVMK) else {
            throw BackupError.invalidBackup
        }
        let kek = try KeyGenerator.derivePasswordKeyEncryptionKey(password: password, salt: salt)
        _ = try AESCBC.decrypt(data: wrappedVMK, key: kek, iv: iv)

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
