import SwiftUI
@preconcurrency import SwiftData
import UIKit

// MARK: - Album list (2-column uniform grid)

let albumListGridSpacing: CGFloat = 16
let albumListColumns: [GridItem] = [
    GridItem(.flexible(), spacing: albumListGridSpacing),
    GridItem(.flexible(), spacing: albumListGridSpacing),
]

// MARK: - Footprint map entry (Apple Photos Places–style featured card)

struct FootprintMapEntryCard: View {
    let latestGeoPhoto: PhotoItemSnapshot?
    let geoCount: Int
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var thumbnail: UIImage?

    private let cornerRadius: CGFloat = 16
    private let cardHeight: CGFloat = 132

    private var isActive: Bool { geoCount > 0 }

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                cardBackground
                cardOverlay
                cardContent
            }
            .frame(maxWidth: .infinity)
            .frame(height: cardHeight)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        isActive ? VaultPalette.primary.opacity(0.35) : Color.primary.opacity(0.08),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.12), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.footprintTitle)
        .accessibilityHint(isActive ? "" : L10n.footprintEmptyMessage)
        .task(id: latestGeoPhoto?.uuid) {
            await loadThumbnail()
        }
    }

    @ViewBuilder
    private var cardBackground: some View {
        if isActive, let thumbnail {
            Image(uiImage: thumbnail)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
        } else {
            FootprintPlaceholderBackground()
        }
    }

    private var cardOverlay: some View {
        LinearGradient(
            colors: isActive
                ? [Color.black.opacity(0.05), Color.black.opacity(0.55)]
                : [VaultPalette.primary.opacity(0.12), VaultPalette.primaryDeep.opacity(0.28)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var cardContent: some View {
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Label(L10n.footprintTitle, systemImage: "map.fill")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                    .labelStyle(.titleAndIcon)

                Text(isActive ? L10n.galleryPhotoCount(geoCount) : L10n.footprintEmptyMessage)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.88))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }

            Spacer(minLength: 0)

            if isActive {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(8)
                    .background(.ultraThinMaterial.opacity(0.5), in: Circle())
            }
        }
        .padding(16)
    }

    private func loadThumbnail() async {
        thumbnail = nil
        guard let photo = latestGeoPhoto,
              let vmk = SessionRepository.shared.session?.vmk else { return }
        if let image = await GalleryThumbnailLoader.shared.image(for: photo, vmk: vmk) {
            thumbnail = image
        }
    }
}

private struct FootprintPlaceholderBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            LinearGradient(
                colors: colorScheme == .dark
                    ? [VaultPalette.surfaceBackgroundDark, VaultPalette.primaryDeep.opacity(0.45)]
                    : [VaultPalette.surfaceBackground, VaultPalette.primary.opacity(0.22)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            GeometryReader { proxy in
                let w = proxy.size.width
                let h = proxy.size.height
                Path { path in
                    let cols = 6
                    let rows = 4
                    let cellW = w / CGFloat(cols)
                    let cellH = h / CGFloat(rows)
                    for row in 0...rows {
                        let y = CGFloat(row) * cellH
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: w, y: y))
                    }
                    for col in 0...cols {
                        let x = CGFloat(col) * cellW
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: h))
                    }
                }
                .stroke(Color.primary.opacity(colorScheme == .dark ? 0.12 : 0.08), lineWidth: 0.5)

                Image(systemName: "map")
                    .font(.system(size: 44, weight: .ultraLight))
                    .foregroundStyle(VaultPalette.primary.opacity(0.35))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

/// Apple Photos–style album management grid: two equal columns, uniform
/// square covers, metadata below each card.
struct AlbumListView: View {
    let albums: [AlbumItem]
    let allPhotos: [PhotoItem]
    let allRefs: [AlbumPhotoRef]
    let onTap: (AlbumItem) -> Void
    let onMore: (AlbumItem) -> Void

    private let albumRepo = AlbumRepository()

    var body: some View {
        ScrollView {
            LazyVGrid(columns: albumListColumns, spacing: albumListGridSpacing) {
                ForEach(albums, id: \.uuid) { album in
                    let items = albumRepo.photos(in: album, allPhotos: allPhotos, refs: allRefs)
                    AlbumCardView(
                        album: album,
                        photoCount: items.count,
                        previewPhotos: Self.previewPhotos(
                            from: items,
                            coverUUID: album.coverPhotoUUID
                        ),
                        onTap: { onTap(album) },
                        onMore: { onMore(album) }
                    )
                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }

    /// Up to four thumbnails for the cover mosaic. Explicit cover photo
    /// is always first when set.
    static func previewPhotos(from items: [PhotoItem], coverUUID: String?) -> [PhotoItem] {
        guard !items.isEmpty else { return [] }
        if let coverUUID,
           let cover = items.first(where: { $0.uuid == coverUUID }) {
            let rest = items.filter { $0.uuid != coverUUID }
            return [cover] + Array(rest.prefix(3))
        }
        return Array(items.prefix(4))
    }
}

// MARK: - Album card

struct AlbumCardView: View {
    let album: AlbumItem
    let photoCount: Int
    let previewPhotos: [PhotoItem]
    let onTap: () -> Void
    let onMore: () -> Void

    private let coverCornerRadius: CGFloat = 12

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            coverSquare
            Text(album.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(L10n.galleryPhotoCount(photoCount))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityIdentifier("album.card.\(album.name)")
    }

    private var coverSquare: some View {
        AlbumCoverMosaicView(photos: previewPhotos, cornerRadius: coverCornerRadius)
            .aspectRatio(1, contentMode: .fit)
            .overlay(alignment: .topTrailing) {
                Button(action: onMore) {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)
                        .padding(8)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .buttonStyle(.plain)
                .padding(8)
            }
    }
}

// MARK: - Cover mosaic

private struct AlbumCoverMosaicView: View {
    let photos: [PhotoItem]
    var cornerRadius: CGFloat = 12

    private let cellSpacing: CGFloat = 2
    private let mosaicColumns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
    ]

    var body: some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay { mosaicContent }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    @ViewBuilder
    private var mosaicContent: some View {
        if photos.count <= 1 {
            singleCover
        } else {
            LazyVGrid(columns: mosaicColumns, spacing: cellSpacing) {
                ForEach(0..<4, id: \.self) { index in
                    mosaicCell(at: index)
                        .aspectRatio(1, contentMode: .fit)
                }
            }
        }
    }

    @ViewBuilder
    private var singleCover: some View {
        if let photo = photos.first {
            AlbumCoverThumbnailCell(photo: photo)
        } else {
            AlbumCoverPlaceholder()
        }
    }

    @ViewBuilder
    private func mosaicCell(at index: Int) -> some View {
        if index < photos.count {
            AlbumCoverThumbnailCell(photo: photos[index])
        } else {
            Color(.secondarySystemBackground)
        }
    }
}

private struct AlbumCoverThumbnailCell: View {
    let photo: PhotoItem
    @State private var image: UIImage?

    var body: some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay { thumbnailLayer }
            .clipped()
            .task(id: photo.uuid) { await load() }
    }

    @ViewBuilder
    private var thumbnailLayer: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(minWidth: 0, maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Color(.secondarySystemBackground)
                .overlay {
                    Image(systemName: "photo")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
        }
    }

    private func load() async {
        image = nil
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        let repo = PhotoRepository()
        if let data = repo.thumbnailData(for: photo, vmk: vmk),
           let uiImage = UIImage(data: data) {
            await MainActor.run { image = uiImage }
            return
        }
        if let data = try? repo.decryptedData(for: photo, vmk: vmk),
           photo.type.isImage,
           let uiImage = DeviceCapabilities.downsampledImage(from: data, maxPixelSize: 400) {
            await MainActor.run { image = uiImage }
        }
    }
}

private struct AlbumCoverPlaceholder: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [VaultPalette.primary.opacity(0.35), VaultPalette.primaryDeep.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: "folder.fill")
                .font(.system(size: 40))
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Album settings sheet

struct AlbumSettingsSheet: View {
    let album: AlbumItem
    let allAlbums: [AlbumItem]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var allPhotos: [PhotoItem]
    @Query private var allRefs: [AlbumPhotoRef]
    @State private var showRename = false
    @State private var draftName = ""
    @State private var showDeleteConfirm = false
    @State private var showCoverPicker = false
    @State private var showMoveAlbum = false
    @State private var showDuplicateOptions = false
    @State private var duplicateScanMode: DuplicateScanMode = .exact
    @State private var showDuplicateScan = false
    @State private var duplicateReviewGroups: [DuplicateReviewGroup] = []
    @State private var duplicateReviewPayload: DuplicateReviewPayload?
    @State private var scanProgress: Double = 0
    @State private var scanStatus = ""
    @State private var showScanEmptyAlert = false
    @State private var showDeleteSuccess = false
    @State private var deletedCount = 0

    private let albumRepo = AlbumRepository()
    private let photoRepo = PhotoRepository()

    private var photos: [PhotoItem] {
        albumRepo.photos(in: album, allPhotos: allPhotos, refs: allRefs)
    }

    private var totalSize: Int64 {
        photos.reduce(0) { $0 + $1.size }
    }

    private var coverPhoto: PhotoItem? {
        if let coverUUID = album.coverPhotoUUID,
           let cover = photos.first(where: { $0.uuid == coverUUID }) {
            return cover
        }
        return photos.first
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    settingsRow(L10n.albumName, value: album.name) {
                        draftName = album.name
                        showRename = true
                    }
                    settingsCoverRow
                }

                Section {
                    Button {
                        duplicateScanMode = .exact
                        showDuplicateOptions = true
                    } label: {
                        Label(L10n.deleteExactDuplicates, systemImage: "doc.on.doc")
                    }
                    Button {
                        duplicateScanMode = .similar
                        showDuplicateOptions = true
                    } label: {
                        Label(L10n.deleteSimilarDuplicates, systemImage: "square.on.square")
                    }
                    Button { showMoveAlbum = true } label: {
                        Label(L10n.moveAlbum, systemImage: "folder")
                    }
                }

                Section {
                    LabeledContent(L10n.totalFileSize, value: ByteCountFormatter.string(fromByteCount: totalSize, countStyle: .file))
                    LabeledContent(L10n.fileCount, value: "\(photos.count)")
                }
            }
            .navigationTitle(L10n.albumSettings)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Text(L10n.deleteAlbum)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .padding()
                .background(.bar)
            }
            .navigationDestination(item: $duplicateReviewPayload) { payload in
                DuplicateReviewView(
                    mode: payload.mode,
                    albumName: payload.albumName,
                    groups: $duplicateReviewGroups,
                    onDelete: { photos in
                        performDelete(photos)
                    }
                )
            }
        }
        .vaultTextInputAlert(
            isPresented: $showRename,
            title: L10n.renameAlbumTitle,
            placeholder: L10n.createAlbumPlaceholder,
            text: $draftName,
            confirmTitle: L10n.rename,
            onConfirm: {
                try? albumRepo.rename(album: album, name: draftName, modelContext: modelContext)
            }
        )
        .deleteAlbumAlert(
            isPresented: $showDeleteConfirm,
            albumName: album.name,
            onDelete: {
                try? albumRepo.delete(album: album, modelContext: modelContext)
                dismiss()
            }
        )
        .sheet(isPresented: $showCoverPicker) {
            AlbumCoverPickerSheet(album: album, photos: photos.filter(\.type.isImage))
        }
        .sheet(isPresented: $showMoveAlbum) {
            MoveAlbumContentsSheet(
                sourceAlbum: album,
                photos: photos,
                allAlbums: allAlbums.filter { $0.uuid != album.uuid }
            )
        }
        .sheet(isPresented: $showDuplicateOptions) {
            DuplicateScanOptionsSheet(mode: duplicateScanMode) {
                showDuplicateOptions = false
                runDuplicateScan()
            }
        }
        .vaultModalOverlay(
            isPresented: $showDuplicateScan,
            backdrop: scanProgress >= 1 ? .blur : .processingDim
        ) {
            ProcessSheet(
                title: duplicateScanMode.scanTitle,
                progress: scanProgress,
                status: scanStatus,
                isFinished: scanProgress >= 1,
                onClose: { showDuplicateScan = false }
            )
        }
        .vaultInfoAlert(
            isPresented: $showScanEmptyAlert,
            title: L10n.scanComplete,
            message: L10n.noDuplicatesFound(duplicateScanMode.emptyHint)
        )
        .vaultInfoAlert(
            isPresented: $showDeleteSuccess,
            title: L10n.deleteComplete,
            message: L10n.duplicatesDeleted(deletedCount, duplicateScanMode.resultHint)
        )
    }

    private var settingsCoverRow: some View {
        Button { showCoverPicker = true } label: {
            HStack {
                Text(L10n.coverPhoto)
                    .foregroundStyle(.primary)
                Spacer()
                CoverThumbnail(photo: coverPhoto)
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
    }

    @ViewBuilder
    private func settingsRow(_ title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                Text(value)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private func runDuplicateScan() {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        let snapshot = photos
        guard snapshot.count > 1 else {
            showScanEmptyAlert = true
            return
        }

        showDuplicateScan = true
        scanProgress = 0
        scanStatus = L10n.searching
        duplicateReviewGroups = []

        Task {
            let groups: [DuplicateGroup]
            switch duplicateScanMode {
            case .exact:
                groups = await DuplicatePhotoService.findExactDuplicates(in: snapshot, vmk: vmk) { progress, status in
                    scanProgress = max(0.05, progress)
                    scanStatus = status
                }
            case .similar:
                groups = await DuplicatePhotoService.findSimilarPhotos(in: snapshot, vmk: vmk) { progress, status in
                    scanProgress = max(0.05, progress)
                    scanStatus = status
                }
            }
            scanProgress = 1
            scanStatus = L10n.finished
            showDuplicateScan = false
            try? await Task.sleep(nanoseconds: 350_000_000)

            if groups.isEmpty {
                showScanEmptyAlert = true
            } else {
                duplicateReviewGroups = groups.map(DuplicateReviewGroup.init(from:))
                duplicateReviewPayload = DuplicateReviewPayload(
                    mode: duplicateScanMode,
                    albumName: album.name
                )
            }
        }
    }

    private func performDelete(_ photos: [PhotoItem]) {
        guard !photos.isEmpty else { return }
        deletedCount = photos.count
        try? photoRepo.delete(photos: photos, modelContext: modelContext)
        duplicateReviewGroups = []
        duplicateReviewPayload = nil
        showDeleteSuccess = true
    }
}

private struct CoverThumbnail: View {
    let photo: PhotoItem?
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Color(.secondarySystemGroupedBackground)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .task(id: photo?.uuid) { await load() }
    }

    private func load() async {
        guard let photo, let vmk = SessionRepository.shared.session?.vmk,
              let data = PhotoRepository().thumbnailData(for: photo, vmk: vmk),
              let uiImage = UIImage(data: data) else { return }
        await MainActor.run { image = uiImage }
    }
}

struct AlbumCoverPickerSheet: View {
    let album: AlbumItem
    let photos: [PhotoItem]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let columns = [GridItem(.adaptive(minimum: 100), spacing: 4)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(photos, id: \.uuid) { photo in
                        Button {
                            try? AlbumRepository().setCoverPhoto(photo, album: album, modelContext: modelContext)
                            dismiss()
                        } label: {
                            CoverThumbnail(photo: photo)
                                .aspectRatio(1, contentMode: .fill)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(4)
            }
            .navigationTitle(L10n.coverPhotoPicker)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
            }
        }
    }
}

struct MoveAlbumContentsSheet: View {
    let sourceAlbum: AlbumItem
    let photos: [PhotoItem]
    let allAlbums: [AlbumItem]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            List(allAlbums, id: \.uuid) { target in
                Button(target.name) {
                    moveAll(to: target)
                }
            }
            .navigationTitle(L10n.moveAlbum)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
            }
        }
    }

    private func moveAll(to target: AlbumItem) {
        guard !photos.isEmpty else { dismiss(); return }
        let repo = AlbumRepository()
        try? repo.link(photos: photos, to: target, modelContext: modelContext)
        try? repo.unlink(photos: photos, from: sourceAlbum, modelContext: modelContext)
        dismiss()
    }
}
