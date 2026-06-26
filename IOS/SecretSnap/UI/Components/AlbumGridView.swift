import SwiftUI

// MARK: - Gallery architecture (Apple Photos fidelity)
//
// Milestone 1 — Rigid 3-column square grid (`AlbumGridView`, `GalleryGridItemView`).
// Milestone 2 — Unified drag-to-select (`SelectablePhotoGridView` / `PhotoGridDragSelect.swift`).
// Milestone 3 — Adaptive selection veil (`PhotoTileView` ZStack layering).
// Milestone 4 — UICollectionView hosts (`PhotoGridCollectionViewHost`, browse + drag-select).

/// Fixed 3 flexible columns for iPhone gallery / album detail.
let galleryThreeColumns: [GridItem] = Array(
    repeating: GridItem(.flexible(), spacing: 2),
    count: 3
)

// MARK: - Grid

/// Apple Photos–style square grid. Cell size is driven solely by column
/// width — image aspect ratios never influence row height.
struct AlbumGridView<Cell: View>: View {
    let orderedPhotoIDs: [String]
    let photosByID: [String: PhotoItem]
    var spacing: CGFloat
    var columns: [GridItem]
    @ViewBuilder let cell: (PhotoItem) -> Cell

    init(
        photos: [PhotoItem],
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        @ViewBuilder cell: @escaping (PhotoItem) -> Cell
    ) {
        self.orderedPhotoIDs = photos.map(\.uuid)
        self.photosByID = Dictionary(uniqueKeysWithValues: photos.map { ($0.uuid, $0) })
        self.spacing = spacing
        self.columns = columns
        self.cell = cell
    }

    init(
        orderedPhotoIDs: [String],
        photosByID: [String: PhotoItem],
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        @ViewBuilder cell: @escaping (PhotoItem) -> Cell
    ) {
        self.orderedPhotoIDs = orderedPhotoIDs
        self.photosByID = photosByID
        self.spacing = spacing
        self.columns = columns
        self.cell = cell
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(orderedPhotoIDs, id: \.self) { uuid in
                if let photo = photosByID[uuid] {
                    cell(photo)
                        .frame(minWidth: 0, maxWidth: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// Milestone 5 — Pure UIKit thumbnail cells (`PhotoGridUIKitThumbnailCell`).

/// Scrollable native UICollectionView for gallery and album-detail browse surfaces.
struct ScrollableAlbumGridView: View {
    let orderedPhotoIDs: [String]
    let photosByID: [String: PhotoItem]
    let pinnedPhotoIDs: Set<String>
    var spacing: CGFloat
    var columns: [GridItem]
    let highlightState: BrowseHighlightState
    let browseCallbacks: PhotoGridBrowseCallbacks

    private var columnCount: Int { max(1, columns.count) }

    init(
        photos: [PhotoItem],
        pinnedPhotoIDs: Set<String> = [],
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        highlightState: BrowseHighlightState,
        browseCallbacks: PhotoGridBrowseCallbacks
    ) {
        self.orderedPhotoIDs = photos.map(\.uuid)
        self.photosByID = Dictionary(uniqueKeysWithValues: photos.map { ($0.uuid, $0) })
        self.pinnedPhotoIDs = pinnedPhotoIDs
        self.spacing = spacing
        self.columns = columns
        self.highlightState = highlightState
        self.browseCallbacks = browseCallbacks
    }

    init(
        orderedPhotoIDs: [String],
        photosByID: [String: PhotoItem],
        pinnedPhotoIDs: Set<String> = [],
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        highlightState: BrowseHighlightState,
        browseCallbacks: PhotoGridBrowseCallbacks
    ) {
        self.orderedPhotoIDs = orderedPhotoIDs
        self.photosByID = photosByID
        self.pinnedPhotoIDs = pinnedPhotoIDs
        self.spacing = spacing
        self.columns = columns
        self.highlightState = highlightState
        self.browseCallbacks = browseCallbacks
    }

    var body: some View {
        PhotoGridNativeBrowseCollectionViewHost(
            orderedIDs: orderedPhotoIDs,
            photosByID: photosByID,
            pinnedPhotoIDs: pinnedPhotoIDs,
            spacing: spacing,
            columnCount: columnCount,
            highlightState: highlightState,
            onItemTap: { uuid in
                guard let photo = photosByID[uuid] else { return }
                browseCallbacks.onNavigate(photo)
            },
            onItemLongPress: { uuid in
                guard let photo = photosByID[uuid] else { return }
                browseCallbacks.onLongPress(photo)
            }
        )
        .environmentObject(highlightState)
    }
}

// MARK: - Thumbnail loading

/// Caches decrypted grid thumbnails off the main thread so drag-selection
/// updates do not re-trigger mass decode work on every layout pass.
actor GalleryThumbnailLoader {
    static let shared = GalleryThumbnailLoader()

    private var cache: [String: UIImage] = [:]

    func invalidate(uuid: String) {
        cache.removeValue(forKey: uuid)
    }

    func image(for photo: PhotoItem, vmk: Data) async -> UIImage? {
        await image(uuid: photo.uuid, thumbnailFileName: photo.internalThumbnailFileName, vmk: vmk)
    }

    func image(for snapshot: PhotoItemSnapshot, vmk: Data) async -> UIImage? {
        await image(
            uuid: snapshot.uuid,
            thumbnailFileName: "\(snapshot.uuid)\(CryptoConstants.thumbnailExtension)",
            vmk: vmk
        )
    }

    private func image(uuid: String, thumbnailFileName: String, vmk: Data) async -> UIImage? {
        if let cached = cache[uuid] { return cached }

        let loaded = await Task.detached(priority: .utility) { () -> UIImage? in
            let storage = VaultFileStorage.shared
            guard let data = try? storage.decrypt(fileName: thumbnailFileName, vmk: vmk) else {
                return nil
            }
            return UIImage(data: data)
        }.value

        if let loaded {
            cache[uuid] = loaded
        }
        return loaded
    }
}

// MARK: - Grid item

/// A single 1:1 gallery cell. `Color.clear` anchors layout so portrait,
/// landscape, panoramic, or square originals all crop into an identical
/// square without affecting neighbouring cells.
struct GalleryGridItemView: View {
    private let photo: PhotoItemSnapshot

    @State private var thumbnail: UIImage?

    init(photo: PhotoItem) {
        self.photo = photo.snapshot
    }

    init(snapshot: PhotoItemSnapshot) {
        self.photo = snapshot
    }

    var body: some View {
        Color.clear
            .frame(minWidth: 0, maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .overlay { thumbnailLayer }
            .clipped()
            .contentShape(Rectangle())
            .overlay(alignment: .bottomTrailing) { mediaBadge }
            .task(id: photo.uuid) { await loadThumbnail() }
    }

    @ViewBuilder
    private var thumbnailLayer: some View {
        if let thumbnail {
            Image(uiImage: thumbnail)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(minWidth: 0, maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Rectangle()
                .fill(Color(.secondarySystemBackground))
                .overlay {
                    Image(systemName: placeholderIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding(24)
                        .foregroundStyle(.secondary)
                }
        }
    }

    @ViewBuilder
    private var mediaBadge: some View {
        if photo.type.isVideo, let dur = photo.videoDuration, dur > 0 {
            Text(formatDuration(dur))
                .font(.caption2.weight(.semibold).monospacedDigit())
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.black.opacity(0.55))
                .clipShape(Capsule())
                .padding(6)
                .accessibilityLabel(L10n.videoDurationAccessibility(dur))
        } else if photo.type.isVideo {
            badgeRow(systemImage: "play.fill", text: L10n.videoBadge)
        } else if photo.type.isAudio {
            badgeRow(systemImage: "waveform", text: L10n.audioBadge)
        }
    }

    private var placeholderIcon: String {
        if photo.type.isAudio { return "waveform" }
        if photo.type.isVideo { return "video.fill" }
        return "photo"
    }

    @ViewBuilder
    private func badgeRow(systemImage: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.caption2)
            Text(text)
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Color.black.opacity(0.55))
        .clipShape(Capsule())
        .padding(6)
    }

    private func formatDuration(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds.rounded())
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }

    private func loadThumbnail() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        if let image = await GalleryThumbnailLoader.shared.image(for: photo, vmk: vmk) {
            thumbnail = image
        }
    }
}

// MARK: - Selection tile (Milestone 3)

/// Gallery / album-detail cell with Apple Photos selection layering:
/// thumbnail → adaptive veil → corner checkmark.
struct PhotoTileView: View {
    let photo: PhotoItem
    let isSelected: Bool
    let selectionMode: Bool
    var isPinned: Bool = false

    @Environment(\.colorScheme) private var colorScheme

    private let cellCornerRadius: CGFloat = 2

    private var selectionOverlayColor: Color {
        colorScheme == .dark
            ? Color.white.opacity(0.1)
            : Color.black.opacity(0.15)
    }

    var body: some View {
        ZStack {
            GalleryGridItemView(photo: photo)

            if selectionMode, isSelected {
                RoundedRectangle(cornerRadius: cellCornerRadius, style: .continuous)
                    .fill(selectionOverlayColor)
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cellCornerRadius, style: .continuous))
        .overlay(alignment: .topLeading) {
            if isPinned {
                Image(systemName: "pin.fill")
                    .font(.caption2)
                    .foregroundStyle(.white)
                    .padding(4)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
                    .padding(6)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .topTrailing) {
            if selectionMode {
                selectionIndicator
                    .allowsHitTesting(false)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(photo.fileName)
        .accessibilityAddTraits(selectionMode && isSelected ? [.isSelected] : [])
    }

    private var selectionIndicator: some View {
        Group {
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22, weight: .bold))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, VaultPalette.primary)
                    .shadow(color: .black.opacity(0.45), radius: 2, y: 1)
            } else {
                Image(systemName: "circle")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
            }
        }
        .padding(6)
        .accessibilityIdentifier(isSelected ? "photo.selected" : "photo.unselected")
    }
}
