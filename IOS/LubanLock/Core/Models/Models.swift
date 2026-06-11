import Foundation
import SwiftData

enum PhotoType: Int, Codable, CaseIterable {
    case undefined = 0
    case png = 1
    case jpeg = 2
    case gif = 3
    case mp4 = 4
    case mpeg = 5
    case webm = 6
    case mov = 7
    case webp = 8
    case mkv = 9
    case heic = 10

    var mimeType: String {
        switch self {
        case .png: return "image/png"
        case .jpeg: return "image/jpeg"
        case .gif: return "image/gif"
        case .mp4: return "video/mp4"
        case .mpeg: return "video/mpeg"
        case .webm: return "video/webm"
        case .mov: return "video/quicktime"
        case .webp: return "image/webp"
        case .mkv: return "video/x-matroska"
        case .heic: return "image/heic"
        default: return ""
        }
    }

    var isVideo: Bool {
        switch self {
        case .mp4, .mpeg, .webm, .mov, .mkv: return true
        default: return false
        }
    }

    static func from(mimeType: String?) -> PhotoType {
        guard let mimeType else { return .undefined }
        return allCases.first { $0.mimeType == mimeType } ?? .undefined
    }

    static func from(url: URL) -> PhotoType {
        from(mimeType: UTTypeHelper.mimeType(for: url))
    }
}

@Model
final class PhotoItem {
    @Attribute(.unique) var uuid: String
    var fileName: String
    var importedAt: TimeInterval
    var typeRaw: Int
    var size: Int64
    var lastModified: TimeInterval?

    var type: PhotoType {
        get { PhotoType(rawValue: typeRaw) ?? .undefined }
        set { typeRaw = newValue.rawValue }
    }

    init(
        uuid: String = UUID().uuidString,
        fileName: String,
        importedAt: TimeInterval = Date().timeIntervalSince1970 * 1000,
        type: PhotoType,
        size: Int64 = 0,
        lastModified: TimeInterval? = nil
    ) {
        self.uuid = uuid
        self.fileName = fileName
        self.importedAt = importedAt
        self.typeRaw = type.rawValue
        self.size = size
        self.lastModified = lastModified
    }

    var internalFileName: String { "\(uuid)\(CryptoConstants.cryptExtension)" }
    var internalThumbnailFileName: String { "\(uuid)\(CryptoConstants.thumbnailExtension)" }
    var internalVideoPreviewFileName: String { "\(uuid)\(CryptoConstants.videoPreviewExtension)" }
}

@Model
final class AlbumItem {
    @Attribute(.unique) var uuid: String
    var name: String
    var modifiedAt: TimeInterval

    init(uuid: String = UUID().uuidString, name: String, modifiedAt: TimeInterval = Date().timeIntervalSince1970 * 1000) {
        self.uuid = uuid
        self.name = name
        self.modifiedAt = modifiedAt
    }
}

@Model
final class AlbumPhotoRef {
    var albumUUID: String
    var photoUUID: String
    var linkedAt: TimeInterval
    var pinned: Bool

    init(albumUUID: String, photoUUID: String, linkedAt: TimeInterval = Date().timeIntervalSince1970 * 1000, pinned: Bool = false) {
        self.albumUUID = albumUUID
        self.photoUUID = photoUUID
        self.linkedAt = linkedAt
        self.pinned = pinned
    }
}

enum SortField: Int, CaseIterable, Identifiable {
    case importDate = 0
    case fileName = 1
    case size = 2
    case linkedAt = 3
    case lastModified = 4

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .importDate: return L10n.sortImportDate
        case .fileName: return L10n.sortFileName
        case .size: return L10n.sortSize
        case .linkedAt: return L10n.sortAddedToAlbum
        case .lastModified: return L10n.sortLastModified
        }
    }
}

enum SortOrder: Int, CaseIterable {
    case ascending = 0
    case descending = 1

    var label: String {
        self == .ascending ? L10n.sortAsc : L10n.sortDesc
    }
}

struct SortPreference: Equatable {
    var field: SortField
    var order: SortOrder
}

enum UTTypeHelper {
    static func mimeType(for url: URL) -> String? {
        if let type = try? url.resourceValues(forKeys: [.contentTypeKey]).contentType {
            return type.preferredMIMEType
        }
        let ext = url.pathExtension.lowercased()
        switch ext {
        case "jpg", "jpeg": return "image/jpeg"
        case "png": return "image/png"
        case "gif": return "image/gif"
        case "webp": return "image/webp"
        case "heic": return "image/heic"
        case "mp4": return "video/mp4"
        case "mov": return "video/quicktime"
        case "webm": return "video/webm"
        case "mkv": return "video/x-matroska"
        default: return nil
        }
    }
}
