import Foundation

// MARK: - Sendable query snapshots
//
// Lightweight value types copied from SwiftData `@Model` instances on the main
// actor. Used by `VaultQueryRepository` so views and background tasks can
// receive photo/album data without capturing non-Sendable model objects across
// isolation boundaries. See docs/SWIFTDATA_CONCURRENCY.md.

struct PhotoItemSnapshot: Sendable, Identifiable, Hashable {
    var id: String { uuid }
    let uuid: String
    let fileName: String
    let importedAt: TimeInterval
    let type: PhotoType
    let size: Int64
    let lastModified: TimeInterval?
    let capturedAt: TimeInterval?
    let captureLatitude: Double?
    let captureLongitude: Double?
    let videoDuration: Double?

    var displayTimestamp: TimeInterval {
        capturedAt ?? importedAt
    }

    var hasGeoTag: Bool {
        captureLatitude != nil && captureLongitude != nil
    }

    init(from photo: PhotoItem) {
        uuid = photo.uuid
        fileName = photo.fileName
        importedAt = photo.importedAt
        type = photo.type
        size = photo.size
        lastModified = photo.lastModified
        capturedAt = photo.capturedAt
        captureLatitude = photo.captureLatitude
        captureLongitude = photo.captureLongitude
        videoDuration = photo.videoDuration
    }
}

struct AlbumItemSnapshot: Sendable, Identifiable, Hashable {
    var id: String { uuid }
    let uuid: String
    let name: String
    let modifiedAt: TimeInterval
    let coverPhotoUUID: String?

    init(from album: AlbumItem) {
        uuid = album.uuid
        name = album.name
        modifiedAt = album.modifiedAt
        coverPhotoUUID = album.coverPhotoUUID
    }
}

struct AlbumPhotoRefSnapshot: Sendable, Hashable {
    let albumUUID: String
    let photoUUID: String
    let linkedAt: TimeInterval
    let pinned: Bool

    init(from ref: AlbumPhotoRef) {
        albumUUID = ref.albumUUID
        photoUUID = ref.photoUUID
        linkedAt = ref.linkedAt
        pinned = ref.pinned
    }
}

extension PhotoItem {
    var snapshot: PhotoItemSnapshot { PhotoItemSnapshot(from: self) }
}

extension AlbumItem {
    var snapshot: AlbumItemSnapshot { AlbumItemSnapshot(from: self) }
}
