import Foundation

// MARK: - Resolved photo list (main-actor state)

/// Stable grid inputs: ordered UUIDs plus a lookup table. Kept separate from
/// selection `@State` so marquee updates do not rebuild maps on every tick.
struct VaultPhotoListState {
    var orderedPhotos: [PhotoItem] = []
    var orderedPhotoIDs: [String] = []
    var photosByID: [String: PhotoItem] = [:]

    static let empty = VaultPhotoListState()

    var isEmpty: Bool { orderedPhotoIDs.isEmpty }

    func photos(for selectedIDs: Set<String>) -> [PhotoItem] {
        selectedIDs.compactMap { photosByID[$0] }
    }

    func allVisibleSelected(selectedIDs: Set<String>) -> Bool {
        !orderedPhotoIDs.isEmpty && selectedIDs == Set(orderedPhotoIDs)
    }

    func isSelectionAudioOnly(selectedIDs: Set<String>) -> Bool {
        guard !selectedIDs.isEmpty else { return false }
        let selected = photos(for: selectedIDs)
        guard selected.count == selectedIDs.count else { return false }
        return selected.allSatisfy(\.type.isAudio)
    }
}

@MainActor
enum VaultPhotoListResolver {
    static func resolve(
        orderedUUIDs: [String],
        from photos: [PhotoItem]
    ) -> VaultPhotoListState {
        let lookup = Dictionary(uniqueKeysWithValues: photos.map { ($0.uuid, $0) })
        let ordered = orderedUUIDs.compactMap { lookup[$0] }
        return VaultPhotoListState(
            orderedPhotos: ordered,
            orderedPhotoIDs: orderedUUIDs,
            photosByID: lookup
        )
    }

    static func refreshGalleryList(
        allPhotos: [PhotoItem],
        filter: VaultMediaFilter,
        sort: SortPreference
    ) async -> VaultPhotoListState {
        let snapshots = allPhotos.map(\.snapshot)
        let orderedUUIDs = await Task.detached(priority: .userInitiated) {
            VaultPhotoListProjection.galleryOrderedUUIDs(
                snapshots: snapshots,
                filter: filter,
                sort: sort
            )
        }.value
        return resolve(orderedUUIDs: orderedUUIDs, from: allPhotos)
    }

    static func refreshAlbumList(
        allPhotos: [PhotoItem],
        refs: [AlbumPhotoRef],
        albumUUID: String,
        sort: SortPreference
    ) async -> VaultPhotoListState {
        let snapshots = allPhotos.map(\.snapshot)
        let refSnapshots = refs.map(AlbumPhotoRefSnapshot.init(from:))
        let orderedUUIDs = await Task.detached(priority: .userInitiated) {
            VaultPhotoListProjection.albumOrderedUUIDs(
                snapshots: snapshots,
                albumUUID: albumUUID,
                refs: refSnapshots,
                sort: sort
            )
        }.value
        return resolve(orderedUUIDs: orderedUUIDs, from: allPhotos)
    }

    static func refreshAlbumCards(
        albums: [AlbumItem],
        allPhotos: [PhotoItem],
        refs: [AlbumPhotoRef]
    ) async -> (cards: [VaultPhotoListProjection.AlbumCardData], photosByID: [String: PhotoItem]) {
        let albumSnapshots = albums.map(\.snapshot)
        let photoSnapshots = allPhotos.map(\.snapshot)
        let refSnapshots = refs.map(AlbumPhotoRefSnapshot.init(from:))
        let cards = await Task.detached(priority: .userInitiated) {
            VaultPhotoListProjection.albumCards(
                albums: albumSnapshots,
                photoSnapshots: photoSnapshots,
                refs: refSnapshots
            )
        }.value
        let lookup = Dictionary(uniqueKeysWithValues: allPhotos.map { ($0.uuid, $0) })
        return (cards, lookup)
    }

    static func refreshPinnedUUIDs(
        albumUUID: String,
        refs: [AlbumPhotoRef]
    ) -> Set<String> {
        VaultPhotoListProjection.pinnedPhotoUUIDs(
            albumUUID: albumUUID,
            refs: refs.map(AlbumPhotoRefSnapshot.init(from:))
        )
    }
}
