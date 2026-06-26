import Foundation
@preconcurrency import SwiftData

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
    // Audio formats
    case mp3 = 11
    case m4a = 12
    case wav = 13
    case aac = 14
    case flac = 15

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
        case .mp3: return "audio/mpeg"
        case .m4a: return "audio/mp4"
        case .wav: return "audio/wav"
        case .aac: return "audio/aac"
        case .flac: return "audio/flac"
        default: return ""
        }
    }

    var isVideo: Bool {
        switch self {
        case .mp4, .mpeg, .webm, .mov, .mkv: return true
        default: return false
        }
    }

    var isAudio: Bool {
        switch self {
        case .mp3, .m4a, .wav, .aac, .flac: return true
        default: return false
        }
    }

    var isImage: Bool {
        !isVideo && !isAudio
    }

    static func from(mimeType: String?) -> PhotoType {
        guard let mimeType else { return .undefined }
        // Try exact match first
        if let match = allCases.first(where: { $0.mimeType == mimeType }) {
            return match
        }
        // Prefix match for things like "audio/x-m4a" → audio/mp4
        if mimeType.hasPrefix("audio/mp4") { return .m4a }
        if mimeType.hasPrefix("audio/mpeg") { return .mp3 }
        if mimeType.hasPrefix("audio/wav") { return .wav }
        if mimeType.hasPrefix("audio/aac") { return .aac }
        if mimeType.hasPrefix("audio/flac") { return .flac }
        if mimeType.hasPrefix("audio/") { return .m4a } // generic audio fallback
        return .undefined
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
    /// User-authored note shown in the viewer "More" menu.
    var userNote: String?
    /// Comma-separated tags, e.g. "travel,family".
    var tags: String?
    /// Capture timestamp from EXIF / AVAsset (milliseconds).
    var capturedAt: TimeInterval?
    /// GPS latitude from EXIF (`kCGImagePropertyGPSDictionary`). Used for offline footprint clustering.
    var captureLatitude: Double?
    /// GPS longitude from EXIF (`kCGImagePropertyGPSDictionary`). Used for offline footprint clustering.
    var captureLongitude: Double?
    /// Reverse-geocoded locality cached for fast header display.
    /// Populated only when the user explicitly requests place lookup.
    var capturePlaceName: String?
    var pixelWidth: Int?
    var pixelHeight: Int?
    var cameraMake: String?
    var cameraModel: String?
    /// For videos: AVAsset duration in seconds. Used by the gallery tile
    /// to render an Apple-Photos-style right-bottom "0:14" badge.
    var videoDuration: Double?
    /// Milliseconds since epoch when this item self-destructs (`nil` = no expiry).
    /// Set for in-app camera / recorder captures only.
    var expiresAt: TimeInterval?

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
        lastModified: TimeInterval? = nil,
        userNote: String? = nil,
        tags: String? = nil,
        capturedAt: TimeInterval? = nil,
        captureLatitude: Double? = nil,
        captureLongitude: Double? = nil,
        capturePlaceName: String? = nil,
        pixelWidth: Int? = nil,
        pixelHeight: Int? = nil,
        cameraMake: String? = nil,
        cameraModel: String? = nil,
        videoDuration: Double? = nil,
        expiresAt: TimeInterval? = nil
    ) {
        self.uuid = uuid
        self.fileName = fileName
        self.importedAt = importedAt
        self.typeRaw = type.rawValue
        self.size = size
        self.lastModified = lastModified
        self.userNote = userNote
        self.tags = tags
        self.capturedAt = capturedAt
        self.captureLatitude = captureLatitude
        self.captureLongitude = captureLongitude
        self.capturePlaceName = capturePlaceName
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.cameraMake = cameraMake
        self.cameraModel = cameraModel
        self.videoDuration = videoDuration
        self.expiresAt = expiresAt
    }

    var isExpired: Bool {
        guard let expiresAt else { return false }
        return expiresAt <= Date().timeIntervalSince1970 * 1000
    }

    var tagList: [String] {
        guard let tags else { return [] }
        return tags
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var displayTimestamp: TimeInterval {
        capturedAt ?? importedAt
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
    /// UUID of the photo used as this album's cover thumbnail.
    var coverPhotoUUID: String?

    init(uuid: String = UUID().uuidString, name: String, modifiedAt: TimeInterval = Date().timeIntervalSince1970 * 1000, coverPhotoUUID: String? = nil) {
        self.uuid = uuid
        self.name = name
        self.modifiedAt = modifiedAt
        self.coverPhotoUUID = coverPhotoUUID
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

    /// Sort fields exposed in the All Files browser menu.
    static let galleryBrowserFields: [SortField] = [.importDate, .fileName, .size]

    /// Outline symbol for inline `Picker` rows (selection shown via system checkmark).
    var menuSymbolName: String {
        switch self {
        case .importDate: return "calendar.circle"
        case .fileName: return "doc.text"
        case .size: return "chart.pie"
        case .linkedAt: return "folder.circle"
        case .lastModified: return "clock.circle"
        }
    }

    func menuIconName(isActive: Bool) -> String {
        switch self {
        case .importDate: return isActive ? "calendar.circle.fill" : "calendar.circle"
        case .fileName: return isActive ? "doc.text.fill" : "doc.text"
        case .size: return isActive ? "chart.pie.fill" : "chart.pie"
        case .linkedAt: return isActive ? "folder.circle.fill" : "folder.circle"
        case .lastModified: return isActive ? "clock.circle.fill" : "clock.circle"
        }
    }
}

enum SortOrder: Int, CaseIterable {
    case ascending = 0
    case descending = 1

    var label: String {
        self == .ascending ? L10n.sortAsc : L10n.sortDesc
    }

    var menuSymbolName: String {
        switch self {
        case .ascending: return "arrow.up.circle"
        case .descending: return "arrow.down.circle"
        }
    }

    func menuIconName(isActive: Bool) -> String {
        switch self {
        case .ascending: return isActive ? "arrow.up.circle.fill" : "arrow.up.circle"
        case .descending: return isActive ? "arrow.down.circle.fill" : "arrow.down.circle"
        }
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
        case "mp3": return "audio/mpeg"
        case "m4a": return "audio/mp4"
        case "wav": return "audio/wav"
        case "aac": return "audio/aac"
        case "flac": return "audio/flac"
        default: return nil
        }
    }
}
