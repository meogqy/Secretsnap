import Foundation

// MARK: - Sendable list projections
//
// Filter/sort/group vault photos off the hot view-body path. Views capture
// SwiftData models on the main actor, project snapshots, then resolve UUID
// order on a background task before committing `@State`.

enum VaultMediaFilter: String, Sendable {
    case all
    case photos
    case videos
    case audio
}

enum VaultPhotoListProjection {
    struct AlbumCardData: Sendable, Identifiable, Hashable {
        var id: String { albumUUID }
        let albumUUID: String
        let photoCount: Int
        let previewPhotoUUIDs: [String]
    }

    static func filtered(_ snapshots: [PhotoItemSnapshot], filter: VaultMediaFilter) -> [PhotoItemSnapshot] {
        switch filter {
        case .all:
            return snapshots
        case .photos:
            return snapshots.filter { !$0.type.isVideo && !$0.type.isAudio }
        case .videos:
            return snapshots.filter(\.type.isVideo)
        case .audio:
            return snapshots.filter(\.type.isAudio)
        }
    }

    static func sorted(
        _ snapshots: [PhotoItemSnapshot],
        sort: SortPreference,
        linkedAtByPhotoUUID: [String: TimeInterval] = [:]
    ) -> [PhotoItemSnapshot] {
        let ascending = sort.order == .ascending
        return snapshots.sorted { lhs, rhs in
            let result: Bool
            switch sort.field {
            case .importDate:
                result = lhs.importedAt < rhs.importedAt
            case .fileName:
                result = lhs.fileName.localizedCaseInsensitiveCompare(rhs.fileName) == .orderedAscending
            case .size:
                result = lhs.size < rhs.size
            case .linkedAt:
                let l = linkedAtByPhotoUUID[lhs.uuid] ?? 0
                let r = linkedAtByPhotoUUID[rhs.uuid] ?? 0
                result = l < r
            case .lastModified:
                result = (lhs.lastModified ?? 0) < (rhs.lastModified ?? 0)
            }
            return ascending ? result : !result
        }
    }

    static func galleryOrderedUUIDs(
        snapshots: [PhotoItemSnapshot],
        filter: VaultMediaFilter,
        sort: SortPreference
    ) -> [String] {
        sorted(filtered(snapshots, filter: filter), sort: sort).map(\.uuid)
    }

    static func albumOrderedUUIDs(
        snapshots: [PhotoItemSnapshot],
        albumUUID: String,
        refs: [AlbumPhotoRefSnapshot],
        sort: SortPreference
    ) -> [String] {
        let memberUUIDs = Set(refs.filter { $0.albumUUID == albumUUID }.map(\.photoUUID))
        let members = snapshots.filter { memberUUIDs.contains($0.uuid) }
        let linkedAtMap = Dictionary(
            uniqueKeysWithValues: refs
                .filter { $0.albumUUID == albumUUID }
                .map { ($0.photoUUID, $0.linkedAt) }
        )
        return sorted(members, sort: sort, linkedAtByPhotoUUID: linkedAtMap).map(\.uuid)
    }

    static func pinnedPhotoUUIDs(albumUUID: String, refs: [AlbumPhotoRefSnapshot]) -> Set<String> {
        Set(refs.filter { $0.albumUUID == albumUUID && $0.pinned }.map(\.photoUUID))
    }

    static func albumCards(
        albums: [AlbumItemSnapshot],
        photoSnapshots: [PhotoItemSnapshot],
        refs: [AlbumPhotoRefSnapshot]
    ) -> [AlbumCardData] {
        var refsByAlbum: [String: [AlbumPhotoRefSnapshot]] = [:]
        for ref in refs {
            refsByAlbum[ref.albumUUID, default: []].append(ref)
        }

        return albums.map { album in
            let albumRefs = refsByAlbum[album.uuid] ?? []
            let memberUUIDs = Set(albumRefs.map(\.photoUUID))
            let items = photoSnapshots.filter { memberUUIDs.contains($0.uuid) }
            return AlbumCardData(
                albumUUID: album.uuid,
                photoCount: items.count,
                previewPhotoUUIDs: previewPhotoUUIDs(from: items, coverUUID: album.coverPhotoUUID)
            )
        }
    }

    static func previewPhotoUUIDs(from snapshots: [PhotoItemSnapshot], coverUUID: String?) -> [String] {
        guard !snapshots.isEmpty else { return [] }
        if let coverUUID,
           snapshots.contains(where: { $0.uuid == coverUUID }) {
            let rest = snapshots.filter { $0.uuid != coverUUID }.prefix(3)
            return [coverUUID] + rest.map(\.uuid)
        }
        return Array(snapshots.prefix(4).map(\.uuid))
    }

    static func footprintFiltered(
        snapshots: [PhotoItemSnapshot],
        region: FootprintRegion
    ) -> [PhotoItemSnapshot] {
        snapshots.filter { photo in
            guard let lat = photo.captureLatitude,
                  let lon = photo.captureLongitude else { return false }
            return region.contains(latitude: lat, longitude: lon)
        }
        .sorted { $0.displayTimestamp > $1.displayTimestamp }
    }
}

extension GalleryView.MediaFilter {
    var vaultFilter: VaultMediaFilter {
        switch self {
        case .all: return .all
        case .photos: return .photos
        case .videos: return .videos
        case .audio: return .audio
        }
    }
}
