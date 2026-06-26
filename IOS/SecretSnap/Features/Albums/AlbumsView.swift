import SwiftUI
@preconcurrency import SwiftData
import AVKit
import AVFoundation
import UIKit

struct AlbumsView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.modelContext) private var modelContext
    @ObservedObject private var subscription = UserSubscriptionManager.shared
    @Query(sort: \AlbumItem.modifiedAt, order: .reverse) private var albums: [AlbumItem]
    @Query private var allPhotos: [PhotoItem]
    @Query private var allRefs: [AlbumPhotoRef]
    @State private var geoPhotos: [PhotoItemSnapshot] = []
    @State private var geoQueryRefreshID = 0
    @State private var showCreate = false
    @State private var newAlbumName = ""
    @State private var settingsAlbumUUID: String?
    @State private var navigationPath = NavigationPath()
    @State private var albumCards: [VaultPhotoListProjection.AlbumCardData] = []
    @State private var albumPhotosByID: [String: PhotoItem] = [:]
    @State private var vaultDataRevision = 0

    private let albumRepo = AlbumRepository()

    private var albumListRefreshToken: String {
        "\(vaultDataRevision)-\(albums.count)-\(allPhotos.count)-\(allRefs.count)"
    }

    private var isPremium: Bool {
        if UITestLaunchSupport.isEnabled {
            return UITestLaunchSupport.premiumGallery
        }
        return subscription.isPremium
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: albumListGridSpacing) {
                    if !isPremium {
                        PremiumUpsellBanner {
                            coordinator.showPaywall = true
                        }
                    }

                    FootprintMapEntryCard(
                        latestGeoPhoto: geoPhotos.first,
                        geoCount: geoPhotos.count,
                        onTap: { navigationPath.append(FootprintNav.map) }
                    )

                    if albums.isEmpty {
                        albumsEmptyPrompt
                    } else {
                        LazyVGrid(columns: albumListColumns, spacing: albumListGridSpacing) {
                            ForEach(albumCards) { card in
                                if let album = albums.first(where: { $0.uuid == card.albumUUID }) {
                                    AlbumCardView(
                                        album: album,
                                        photoCount: card.photoCount,
                                        previewPhotos: card.previewPhotoUUIDs.compactMap { albumPhotosByID[$0] },
                                        onTap: { navigationPath.append(AlbumNavID(uuid: album.uuid)) },
                                        onMore: { settingsAlbumUUID = album.uuid }
                                    )
                                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
            .vaultMainTabBarScrollInset()
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier("albums.root")
            .task(id: geoQueryRefreshID) {
                geoPhotos = (try? VaultQueryRepository.shared.geoTaggedPhotoSnapshots(in: modelContext)) ?? []
            }
            .task(id: albumListRefreshToken) {
                let result = await VaultPhotoListResolver.refreshAlbumCards(
                    albums: albums,
                    allPhotos: allPhotos,
                    refs: allRefs
                )
                albumCards = result.cards
                albumPhotosByID = result.photosByID
            }
            .onReceive(NotificationCenter.default.publisher(for: VaultStoreNotifications.dataDidChange)) { _ in
                geoQueryRefreshID &+= 1
                vaultDataRevision &+= 1
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    BrowseTitleHeader(
                        title: L10n.albums,
                        itemCount: albums.isEmpty ? nil : albums.count,
                        accessibilityIdentifier: "albums.title"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { requestCreateAlbum() } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("albums.create")
                }
            }
            .navigationDestination(for: AlbumNavID.self) { nav in
                if let album = albums.first(where: { $0.uuid == nav.uuid }) {
                    AlbumDetailView(album: album, navigationPath: $navigationPath)
                }
            }
            .navigationDestination(for: FootprintNav.self) { destination in
                switch destination {
                case .map:
                    AssetFootprintMapView { region in
                        navigationPath.append(FootprintNav.locationGrid(region))
                    }
                case .locationGrid(let region):
                    FootprintLocationGridView(
                        region: region,
                        onSelectPhoto: { uuid in
                            navigationPath.append(FootprintNav.photoViewer(uuid: uuid))
                        }
                    )
                case .photoViewer(let uuid):
                    footprintViewerDestination(uuid: uuid)
                }
            }
            .vaultSheet(item: settingsSheetBinding) { context in
                if let album = albums.first(where: { $0.uuid == context.id }) {
                    AlbumSettingsSheet(
                        album: album,
                        allAlbums: albums
                    )
                }
            }
            .vaultTextInputAlert(
                isPresented: $showCreate,
                title: L10n.createAlbumTitle,
                placeholder: L10n.createAlbumPlaceholder,
                text: $newAlbumName,
                confirmTitle: L10n.create,
                accessibilityRoot: "album.create",
                onConfirm: { createAlbum() },
                onCancel: { newAlbumName = "" }
            )
            .onAppear {
                _ = try? AlbumRepository.deduplicateRefs(modelContext: modelContext)
            }
        }
    }

    private var settingsSheetBinding: Binding<AlbumSettingsContext?> {
        Binding(
            get: {
                guard let uuid = settingsAlbumUUID else { return nil }
                return AlbumSettingsContext(id: uuid)
            },
            set: { newValue in
                settingsAlbumUUID = newValue?.id
            }
        )
    }

    private func requestCreateAlbum() {
        guard !PremiumFeatureGate.intercept(.createAlbum, coordinator: coordinator) else { return }
        HapticFeedback.lightImpact()
        showCreate = true
    }

    private func createAlbum() {
        guard !newAlbumName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        _ = try? albumRepo.create(name: newAlbumName, modelContext: modelContext)
        HapticFeedback.notification(.success)
        newAlbumName = ""
    }

    @ViewBuilder
    private var albumsEmptyPrompt: some View {
        VStack(spacing: 12) {
            Image(systemName: "rectangle.stack")
                .font(.system(size: 36))
                .foregroundStyle(.tertiary)
            Text(L10n.albumsPlaceholder)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                requestCreateAlbum()
            } label: {
                Text(L10n.newAlbum)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 24)
            .accessibilityIdentifier("albums.empty.newAlbum")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    @ViewBuilder
    private func footprintViewerDestination(uuid: String) -> some View {
        if let photo = allPhotos.first(where: { $0.uuid == uuid }) {
            ImageViewerView(
                photos: allPhotos,
                initialPhoto: photo
            )
        }
    }
}

private struct AlbumSettingsContext: Identifiable {
    let id: String
}

private struct AlbumNavID: Hashable {
    let uuid: String
}

struct AlbumDetailView: View {
    let album: AlbumItem
    @Binding var navigationPath: NavigationPath
    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.modelContext) private var modelContext
    @Environment(\.vaultMainTabBarInset) private var vaultMainTabBarInset
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var subscription = UserSubscriptionManager.shared
    @Query private var allPhotos: [PhotoItem]
    @Query private var allRefs: [AlbumPhotoRef]
    @State private var sort = AppConfig.readAlbumSort()
    @State private var selectionMode = false
    @State private var selectedIDs: Set<String> = []
    @State private var showRename = false
    @State private var newName = ""
    @State private var showDeleteConfirm = false
    /// Two-step confirmation: tap trash → present this alert → user
    /// confirms → `deleteSelectedFromAlbum()` runs. Mirrors the
    /// `vaultDeleteConfirmAlert` flow used by `GalleryView` for batch
    /// deletion.
    @State private var showDeletePhotosConfirm = false
    @State private var showPrivateTransfer = false
    @State private var photoList = VaultPhotoListState.empty
    @State private var pinnedUUIDs: Set<String> = []
    @State private var vaultDataRevision = 0
    @StateObject private var captureSession = VaultCaptureSession()
    @ObservedObject private var config = AppConfig.shared

    private let photoRepo = PhotoRepository()
    private let albumRepo = AlbumRepository()
    private let assetTasks = AssetTaskViewModel.shared

    private var canUseCapture: Bool {
        if UITestLaunchSupport.isEnabled {
            return UITestLaunchSupport.premiumGallery
        }
        return subscription.isPremium
    }

    private var albumDetailRefreshToken: String {
        "\(vaultDataRevision)-\(album.uuid)-\(sort.field.rawValue)-\(sort.order.rawValue)-\(allPhotos.count)-\(allRefs.count)"
    }

    private var isSelectionAudioOnly: Bool {
        photoList.isSelectionAudioOnly(selectedIDs: selectedIDs)
    }

    private var allVisibleSelected: Bool {
        photoList.allVisibleSelected(selectedIDs: selectedIDs)
    }

    private var selectionTitle: String {
        String(format: L10n.selectedCountFormat, selectedIDs.count)
    }

    var body: some View {
        albumPhotoGrid
            .accessibilityIdentifier("album.detail.root")
            .task(id: albumDetailRefreshToken) {
                photoList = await VaultPhotoListResolver.refreshAlbumList(
                    allPhotos: allPhotos,
                    refs: allRefs,
                    albumUUID: album.uuid,
                    sort: sort
                )
                pinnedUUIDs = VaultPhotoListResolver.refreshPinnedUUIDs(
                    albumUUID: album.uuid,
                    refs: allRefs
                )
            }
            .onReceive(NotificationCenter.default.publisher(for: VaultStoreNotifications.dataDidChange)) { _ in
                vaultDataRevision &+= 1
            }
            .onAppear {
                captureSession.targetAlbum = album
            }
            .navigationTitle(selectionMode ? selectionTitle : album.name)
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                if selectionMode {
                    albumBottomBar()
                        .padding(.bottom, vaultMainTabBarInset)
                }
            }
            .toolbar(content: albumToolbar)
            .privateTransferSenderSheet(isPresented: $showPrivateTransfer) {
                selectionMode = false
                selectedIDs.removeAll()
            }
            .modifier(albumAlertsAndSheets)
            .vaultCaptureFlow(session: captureSession, config: config)
            .navigationDestination(for: AlbumPhotoRoute.self, destination: albumViewerDestination)
    }

    @ViewBuilder
    private var albumPhotoGrid: some View {
        SelectablePhotoGridView(
            orderedPhotoIDs: photoList.orderedPhotoIDs,
            photosByID: photoList.photosByID,
            selectionMode: selectionMode,
            selectedIDs: $selectedIDs,
            browseCallbacks: PhotoGridBrowseCallbacks(
                onNavigate: { photo in
                    navigationPath.append(AlbumPhotoRoute(uuid: photo.uuid))
                },
                onLongPress: { photo in
                    selectionMode = true
                    selectedIDs.insert(photo.uuid)
                    HapticFeedback.selectionModeChanged()
                }
            ),
            pinnedPhotoIDs: pinnedUUIDs,
            interactionPolicy: selectionMode ? .selectionMode : .browseRequiresHold
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(edges: .bottom)
    }

    @ViewBuilder
    private func albumBottomBar() -> some View {
        if selectionMode {
            MediaActionBottomBar(items: albumSelectionActionItems)
        }
    }

    private var albumSelectionActionItems: [MediaActionBottomBar.Item] {
        var items: [MediaActionBottomBar.Item] = []
        if PrivateTransferLaunch.canSendFromVault {
            items.append(
                .init(
                    title: L10n.privateTransferToolbar,
                    systemImage: "arrow.up.circle",
                    enabled: !selectedIDs.isEmpty,
                    accessibilityIdentifier: "album.privateTransfer"
                ) {
                    beginPrivateTransfer()
                }
            )
        }
        items.append(
            contentsOf: [
                .init(title: L10n.removeFromAlbum, systemImage: "folder.badge.minus", enabled: !selectedIDs.isEmpty) {
                    removeSelected()
                },
                .init(
                    title: L10n.delete,
                    systemImage: "trash",
                    isDestructive: true,
                    enabled: !selectedIDs.isEmpty,
                    accessibilityIdentifier: "album.selection.delete"
                ) {
                    promptDeleteSelectedPhotos()
                },
            ]
        )
        return items
    }

    private func beginPrivateTransfer() {
        let items = photoList.photos(for: selectedIDs)
        guard PrivateTransferLaunch.prepareSend(photos: items) else { return }
        showPrivateTransfer = true
    }

    @ToolbarContentBuilder
    private func albumToolbar() -> some ToolbarContent {
        if selectionMode {
            ToolbarItem(placement: .topBarLeading) {
                Button(allVisibleSelected ? L10n.deselectAll : L10n.selectAll) {
                    toggleSelectAllInAlbum()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L10n.cancel) {
                    selectionMode = false
                    selectedIDs.removeAll()
                }
                .accessibilityIdentifier("album.selection.cancel")
            }
        } else {
            ToolbarItem(placement: .topBarLeading) {
                if MediaCaptureManager.isCameraAvailable, canUseCapture {
                    QuickCaptureMenu(
                        onPhoto: { captureSession.beginCapture(.photo) },
                        onVideo: { captureSession.beginCapture(.video) },
                        onAudio: { captureSession.beginCapture(.audio) }
                    )
                    .accessibilityIdentifier("album.capture.menu")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 16) {
                    if !photoList.isEmpty {
                        Button(L10n.select) {
                            HapticFeedback.selectionModeChanged()
                            selectionMode = true
                        }
                    }
                    Menu {
                        Button(L10n.rename) {
                            newName = album.name
                            showRename = true
                        }
                        Divider()
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label(L10n.deleteAlbum, systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func albumViewerDestination(route: AlbumPhotoRoute) -> some View {
        if let photo = photoList.photosByID[route.uuid] {
            ImageViewerView(
                photos: photoList.orderedPhotos,
                initialPhoto: photo,
                album: album
            )
        }
    }

    private var albumAlertsAndSheets: AlbumDetailAlertsModifier {
        AlbumDetailAlertsModifier(
            albumName: album.name,
            showRename: $showRename,
            newName: $newName,
            onRename: { try? albumRepo.rename(album: album, name: newName, modelContext: modelContext) },
            showDeleteConfirm: $showDeleteConfirm,
            onDeleteAlbum: deleteAlbum,
            showDeletePhotosConfirm: $showDeletePhotosConfirm,
            deletePhotosSelectedCount: selectedIDs.count,
            onDeletePhotos: deleteSelectedFromAlbum
        )
    }

    private func removeSelected() {
        let items = photoList.photos(for: selectedIDs)
        let count = items.count
        try? albumRepo.unlink(photos: items, from: album, modelContext: modelContext)
        selectionMode = false
        selectedIDs.removeAll()
        presentAlbumCompletion(message: L10n.removedFromAlbumCount(count))
    }

    private func promptDeleteSelectedPhotos() {
        guard !selectedIDs.isEmpty else { return }
        HapticFeedback.notification(.warning)
        showDeletePhotosConfirm = true
    }

    /// Permanently delete the selected photos from the vault. Mirrors
    /// `GalleryView.deleteSelected` but lives inside the album scope.
    /// SwiftData @Query is animated by default so removing these IDs
    /// triggers an automatic grid refresh; we also exit selection mode
    /// and clear the selection set for a clean handoff.
    private func deleteSelectedFromAlbum() {
        let items = photoList.photos(for: selectedIDs)
        guard !items.isEmpty else { return }
        let count = items.count
        HapticFeedback.notification(.warning)
        assetTasks.startTask(mode: .deleting, total: count)
        try? photoRepo.delete(photos: items, modelContext: modelContext)
        // Spring settle for the toolbar collapse — `.default` is the legacy
        // ease-in-out fallback that felt mechanical on rapid delete bursts.
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            selectedIDs.removeAll()
            selectionMode = false
        }
        assetTasks.updateProgress(current: count)
        presentAlbumCompletion(message: L10n.deletedFromVaultCount(count))
    }

    private func toggleSelectAllInAlbum() {
        HapticFeedback.selectionModeChanged()
        if allVisibleSelected {
            selectedIDs.removeAll()
        } else {
            selectedIDs = Set(photoList.orderedPhotoIDs)
        }
    }

    private func presentAlbumCompletion(message: String) {
        assetTasks.completeSuccess(title: L10n.complete, message: message)
    }

    private func pinSelected(_ pinned: Bool) {
        let items = photoList.photos(for: selectedIDs)
        try? albumRepo.setPinned(photos: items, album: album, pinned: pinned, modelContext: modelContext)
        selectionMode = false
        selectedIDs.removeAll()
    }

    private func deleteAlbum() {
        // Album deletion is a destructive, irreversible event — pair it
        // with a warning notification so the user feels the weight of the tap.
        HapticFeedback.notification(.warning)
        try? albumRepo.delete(album: album, modelContext: modelContext)
        dismiss()
    }
}

// MARK: - Album detail view modifiers (keeps body type-checkable)

private struct AlbumDetailAlertsModifier: ViewModifier {
    let albumName: String
    @Binding var showRename: Bool
    @Binding var newName: String
    let onRename: () -> Void
    @Binding var showDeleteConfirm: Bool
    let onDeleteAlbum: () -> Void
    @Binding var showDeletePhotosConfirm: Bool
    let deletePhotosSelectedCount: Int
    let onDeletePhotos: () -> Void

    func body(content: Content) -> some View {
        content
            .vaultTextInputAlert(
                isPresented: $showRename,
                title: L10n.renameAlbumTitle,
                placeholder: L10n.createAlbumPlaceholder,
                text: $newName,
                confirmTitle: L10n.rename,
                onConfirm: onRename
            )
            .deleteAlbumAlert(
                isPresented: $showDeleteConfirm,
                albumName: albumName,
                onDelete: onDeleteAlbum
            )
            .vaultDeleteConfirmAlert(
                isPresented: $showDeletePhotosConfirm,
                count: deletePhotosSelectedCount,
                onDelete: onDeletePhotos
            )
    }
}

struct AlbumPickerSheet: View {
    let photoUUIDs: [String]
    let onDone: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator
    @Query private var albums: [AlbumItem]
    @Query private var allPhotos: [PhotoItem]

    var body: some View {
        NavigationStack {
            List(albums, id: \.uuid) { album in
                Button(album.name) {
                    addToAlbum(album)
                }
            }
            .navigationTitle(L10n.selectAlbumTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
            }
        }
    }

    private func addToAlbum(_ album: AlbumItem) {
        let photos = allPhotos.filter { photoUUIDs.contains($0.uuid) }
        try? AlbumRepository().link(photos: photos, to: album, modelContext: modelContext)
        onDone()
        dismiss()
    }
}

struct ImageViewerView: View {
    let photos: [PhotoItem]
    let initialPhoto: PhotoItem
    let album: AlbumItem?
    var onDelete: ((PhotoItem) -> Void)? = nil

    @State private var currentUUID: String
    @State private var showDeleteConfirm = false
    @State private var showMore = false
    @State private var showDetails = false
    @State private var showTags = false
    @State private var showNote = false
    @State private var showRename = false
    @State private var showMove = false
    @State private var showEdit = false
    @State private var showPrivateTransfer = false
    @State private var audioEditContext: AudioEditContext?
    @State private var preparedAudioByUUID: [String: AudioVaultLoader.PreparedAudio] = [:]
    @State private var isSlideshow = false
    @State private var slideshowTimer: Timer?
    @State private var reloadToken = UUID()
    /// Top metadata bar + bottom action bar + in-player transport chrome.
    /// Toggled by tap; auto-hidden while video/audio is playing (Photos-style).
    @State private var viewerChromeVisible = true
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var config = AppConfig.shared
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator

    init(
        photos: [PhotoItem],
        initialPhoto: PhotoItem,
        album: AlbumItem? = nil,
        onDelete: ((PhotoItem) -> Void)? = nil
    ) {
        self.photos = photos
        self.initialPhoto = initialPhoto
        self.album = album
        self.onDelete = onDelete
        _currentUUID = State(initialValue: initialPhoto.uuid)
    }

    private var currentPhoto: PhotoItem? {
        photos.first { $0.uuid == currentUUID }
    }

    private var currentPinned: Bool {
        guard let album, let photo = currentPhoto else { return false }
        let photoUUID = photo.uuid
        let albumUUID = album.uuid
        let refs = (try? modelContext.fetch(
            FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID && $0.photoUUID == photoUUID })
        )) ?? []
        return refs.first?.pinned ?? false
    }

    private var chromeVisible: Bool { !isSlideshow }

    /// Photos-style: nav + bottom toolbar + transport hide together while immersed.
    private var showsViewerChrome: Bool {
        guard chromeVisible else { return false }
        return viewerChromeVisible
    }

    var body: some View {
        ZStack {
            TabView(selection: $currentUUID) {
                ForEach(photos, id: \.uuid) { photo in
                    ViewerPage(
                        photo: photo,
                        isActive: currentUUID == photo.uuid,
                        reloadToken: reloadToken,
                        viewerChromeVisible: $viewerChromeVisible,
                        onAudioPrepared: { prepared in
                            preparedAudioByUUID[photo.uuid] = prepared
                        }
                    )
                    .tag(photo.uuid)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .background(Color.black)
            .onChange(of: currentUUID) { _, _ in
                if isSlideshow { scheduleSlideshowAdvance() }
                resetViewerChromeForCurrentPhoto()
            }

            if isSlideshow {
                SlideshowControls { stopSlideshow() }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if showsViewerChrome, let photo = currentPhoto {
                ViewerBottomToolbar(
                    showEdit: photo.type.isImage || photo.type.isVideo || photo.type.isAudio,
                    showTransfer: PrivateTransferLaunch.canSendFromVault,
                    editAccessibilityIdentifier: photo.type.isAudio ? "audio.edit" : nil,
                    onEdit: { openEditor() },
                    onTransfer: { beginPrivateTransfer() },
                    onDelete: { showDeleteConfirm = true },
                    onMore: { showMore = true }
                )
            }
        }
        .background(Color.black)
        .privacySensitive(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .hidesMainTabBar(true)
        .toolbar(!viewerChromeVisible ? .hidden : .visible, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            if showsViewerChrome, let photo = currentPhoto {
                ToolbarItem(placement: .principal) {
                    ViewerMetadataHeader(photo: photo)
                }
            }
        }
        .animation(AppSpring.control, value: showsViewerChrome)
        .animation(AppSpring.control, value: viewerChromeVisible)
        .vaultDecisionAlert(
            isPresented: $showDeleteConfirm,
            title: L10n.delete,
            message: deleteConfirmMessage,
            confirmTitle: L10n.delete,
            isDestructive: true,
            onConfirm: { deleteCurrent() }
        )
        .vaultSheet(isPresented: $showMore) {
            if let photo = currentPhoto {
                ViewerMoreSheet(
                    photo: photo,
                    album: album,
                    isPinned: currentPinned,
                    onDetails: { showMore = false; showDetails = true },
                    onTags: { showMore = false; showTags = true },
                    onNote: { showMore = false; showNote = true },
                    onRename: { showMore = false; showRename = true },
                    onMove: { showMore = false; showMove = true },
                    onSlideshow: { showMore = false; startSlideshow() },
                    onSetCover: { setAlbumCover() },
                    onTogglePin: { togglePin() }
                )
            }
        }
        .vaultSheet(isPresented: $showDetails) {
            if let photo = currentPhoto {
                PhotoDetailsSheet(photo: photo)
            }
        }
        .vaultSheet(isPresented: $showTags) {
            if let photo = currentPhoto {
                PhotoTagsSheet(photo: photo)
            }
        }
        .vaultSheet(isPresented: $showNote) {
            if let photo = currentPhoto {
                PhotoNoteSheet(photo: photo)
            }
        }
        .vaultSheet(isPresented: $showRename) {
            if let photo = currentPhoto {
                RenamePhotoSheet(photo: photo) { newName in
                    try? PhotoRepository().rename(photo: photo, to: newName, modelContext: modelContext)
                }
            }
        }
        .vaultSheet(isPresented: $showMove) {
            if let photo = currentPhoto {
                MoveToAlbumSheet(photo: photo, sourceAlbum: album, onMoved: {})
            }
        }
        .fullScreenCover(isPresented: $showEdit) {
            if let photo = currentPhoto {
                MediaEditorSheet(photo: photo, albumUUID: album?.uuid) {
                    reloadToken = UUID()
                }
            }
        }
        .privateTransferSenderSheet(isPresented: $showPrivateTransfer)
        .fullScreenCover(item: $audioEditContext) { context in
            if let vmk = SessionRepository.shared.session?.vmk {
                AudioEditorEntrySheet(
                    photo: context.photo,
                    vmk: vmk,
                    prefetched: context.prepared
                ) { trimmedURL in
                    Task { @MainActor in
                        await saveTrimmedAudio(trimmedURL, for: context.photo, vmk: vmk)
                        audioEditContext = nil
                    }
                }
            } else {
                AudioEditorUnavailableView {
                    audioEditContext = nil
                }
            }
        }
        .onAppear {
            coordinator.hideTabBar = true
            resetViewerChromeForCurrentPhoto()
        }
        .onDisappear {
            stopSlideshow()
            coordinator.hideTabBar = false
            // ViewerPage pages share one AVAudioSession; only tear it down when
            // leaving the full-screen viewer, not when swiping between items.
            try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        }
        .task(id: currentUUID) {
            await backfillMetadataIfNeeded()
        }
        .interactiveSwipeDismiss(isEnabled: !isSlideshow) {
            dismiss()
        }
    }

    private func resetViewerChromeForCurrentPhoto() {
        guard let photo = currentPhoto else { return }
        if photo.type.isVideo {
            viewerChromeVisible = false
        } else {
            viewerChromeVisible = true
        }
    }

    private func openEditor() {
        guard let photo = currentPhoto else { return }
        if photo.type.isAudio {
            openAudioEditor()
        } else {
            showEdit = true
        }
    }

    private func openAudioEditor() {
        guard let photo = currentPhoto, photo.type.isAudio else { return }
        NotificationCenter.default.post(name: .audioViewerPausePlayback, object: nil)
        HapticFeedback.lightImpact()
        let prepared = preparedAudioByUUID[photo.uuid] ?? AudioVaultLoader.cached(for: photo.uuid)
        audioEditContext = AudioEditContext(photo: photo, prepared: prepared)
    }

    private func beginPrivateTransfer() {
        guard let photo = currentPhoto else { return }
        guard PrivateTransferLaunch.prepareSend(photos: [photo]) else { return }
        showPrivateTransfer = true
    }

    private func backfillMetadataIfNeeded() async {
        guard let photo = currentPhoto,
              photo.capturedAt == nil,
              photo.captureLatitude == nil,
              photo.type.isImage || photo.type.isVideo,
              let vmk = SessionRepository.shared.session?.vmk else { return }
        guard let data = try? PhotoRepository().decryptedData(for: photo, vmk: vmk) else { return }
        let meta = await ExifMetadataReader.read(from: data, type: photo.type)
        guard meta.capturedAt != nil || meta.latitude != nil || meta.pixelWidth != nil else { return }
        ExifMetadataReader.apply(meta, to: photo)
        try? modelContext.save()
    }

    private func saveTrimmedAudio(_ url: URL, for photo: PhotoItem, vmk: Data) async {
        do {
            let data = try Data(contentsOf: url)
            try await PhotoRepository().replaceMediaData(
                photo: photo,
                data: data,
                vmk: vmk,
                modelContext: modelContext
            )
            AudioVaultLoader.invalidate(for: photo.uuid)
            reloadToken = UUID()
        } catch {
            AppLogger.error("Audio trim save failed: \(error)", category: .general)
        }
    }

    private func startSlideshow() {
        isSlideshow = true
        scheduleSlideshowAdvance()
    }

    private func stopSlideshow() {
        isSlideshow = false
        slideshowTimer?.invalidate()
        slideshowTimer = nil
    }

    private func scheduleSlideshowAdvance() {
        slideshowTimer?.invalidate()
        let interval: TimeInterval = (currentPhoto?.type.isVideo ?? false) ? 5 : 3
        slideshowTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { _ in
            Task { @MainActor in
                guard isSlideshow, let next = SlideshowController.nextUUID(in: photos, after: currentUUID) else { return }
                withAnimation(AppSpring.control) { currentUUID = next }
            }
        }
    }

    private func setAlbumCover() {
        guard let album, let photo = currentPhoto, photo.type.isImage else { return }
        try? AlbumRepository().setCoverPhoto(photo, album: album, modelContext: modelContext)
        // Confirmation haptic + dismiss — the user just changed the album's
        // "face" so the success tick helps cement the action.
        HapticFeedback.notification(.success)
        showMore = false
    }

    private func togglePin() {
        guard let album, let photo = currentPhoto else { return }
        try? AlbumRepository().setPinned(photos: [photo], album: album, pinned: !currentPinned, modelContext: modelContext)
        showMore = false
    }

    private var deleteConfirmMessage: String {
        guard let photo = currentPhoto else {
            return L10n.deleteFileConfirm
        }
        let kind: String
        if photo.type.isVideo { kind = L10n.mediaKindVideo }
        else if photo.type.isAudio { kind = L10n.mediaKindAudio }
        else { kind = L10n.mediaKindPhoto }
        return L10n.deleteMediaConfirm(kind)
    }

    private func deleteCurrent() {
        guard let photo = currentPhoto else { return }
        if let onDelete {
            onDelete(photo)
        } else {
            try? PhotoRepository().delete(photos: [photo], modelContext: modelContext)
        }
        dismiss()
    }
}

struct ViewerPage: View {
    let photo: PhotoItem
    /// Tells this page whether it is the currently selected tab in the
    /// swipe-paged TabView. When false we suspend playback and surface
    /// `ProgressView()` so the new (active) page's controller can take over.
    var isActive: Bool
    var reloadToken: UUID = UUID()
    @Binding var viewerChromeVisible: Bool
    var onAudioPrepared: ((AudioVaultLoader.PreparedAudio) -> Void)? = nil
    @State private var image: UIImage?
    @StateObject private var audioController = AudioPlaybackController()
    @State private var didLoad = false
    @State private var controlsHideToken = 0

    // One controller per page. We pause/suspend it via `onChange(isActive)`
    // and tear it down in `onDisappear` so we never leak a live AVPlayer
    // holding a hardware decoder while the user swipes past.
    @StateObject private var videoController = VideoPlayerController()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if photo.type.isVideo {
                if didLoad {
                    ZoomableVideoPlayerView(player: videoController.player)
                        .ignoresSafeArea()
                    VideoPlayerControlsOverlay(
                        controller: videoController,
                        isVisible: viewerChromeVisible,
                        onDismiss: { hideViewerChrome() },
                        onInteraction: { scheduleViewerChromeAutoHide() }
                    )
                    .ignoresSafeArea()
                } else {
                    ProgressView()
                        .tint(.white)
                }
            } else if photo.type.isAudio {
                if audioController.isLoaded {
                    AudioPlayerView(
                        fileName: photo.fileName,
                        controller: audioController,
                        controlsVisible: viewerChromeVisible,
                        onDismissControls: { hideViewerChrome() },
                        onInteraction: { scheduleViewerChromeAutoHide() }
                    )
                } else {
                    ProgressView()
                        .tint(.white)
                }
            } else if let image {
                ZoomableImageView(image: image) {
                    toggleViewerChrome()
                }
                    .ignoresSafeArea()
            } else {
                ProgressView()
                    .tint(.white)
            }

            if needsCanvasTapLayer {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { revealViewerChrome() }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(canvasAccessibilityLabel)
                    .accessibilityIdentifier("viewer.canvas")
            }
        }
        .task(id: reloadToken) { await loadContent() }
        .onAppear {
            if photo.type.isVideo {
                VideoPlaybackCoordinator.shared.register(videoController)
            }
            if photo.type.isVideo, isActive {
                activateVideoPlaybackIfReady()
            }
        }
        .onChange(of: videoController.isPlaying) { _, isPlaying in
            guard photo.type.isVideo else { return }
            if isPlaying {
                scheduleViewerChromeAutoHide()
            } else {
                controlsHideToken += 1
                revealViewerChrome(autoHide: false)
            }
        }
        .onChange(of: videoController.hasFinishedPlaying) { _, finished in
            guard photo.type.isVideo, finished else { return }
            revealViewerChrome(autoHide: false)
        }
        .onChange(of: audioController.isPlaying) { _, isPlaying in
            guard photo.type.isAudio else { return }
            if isPlaying {
                hideViewerChrome()
                scheduleViewerChromeAutoHide()
            } else {
                controlsHideToken += 1
                revealViewerChrome(autoHide: false)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .audioViewerPausePlayback)) { _ in
            guard photo.type.isAudio else { return }
            audioController.pause()
        }
        .onChange(of: isActive) { _, newValue in
            if photo.type.isVideo {
                if newValue {
                    activateVideoPlaybackIfReady()
                } else {
                    videoController.suspend()
                }
            } else if photo.type.isAudio, !newValue {
                audioController.pause()
            }
        }
        .onDisappear {
            if photo.type.isVideo {
                VideoPlaybackCoordinator.shared.unregister(videoController)
                videoController.suspend()
            }
            if photo.type.isAudio {
                audioController.teardown()
            }
        }
    }

    /// Start playback once the item is loaded and this page is active.
    private func activateVideoPlaybackIfReady() {
        guard photo.type.isVideo, isActive, didLoad, videoController.hasLoadedItem else { return }
        configureVideoAudioSession()
        // Finished videos stay paused until the user taps the replay
        // affordance — swiping away and back should not auto-restart.
        guard !videoController.hasFinishedPlaying else {
            revealViewerChrome(autoHide: false)
            return
        }
        videoController.play()
        hideViewerChrome()
    }

    private var needsCanvasTapLayer: Bool {
        guard !viewerChromeVisible else { return false }
        if photo.type.isVideo { return didLoad }
        if photo.type.isAudio { return audioController.isLoaded }
        return image != nil
    }

    private var canvasAccessibilityLabel: String {
        if photo.type.isVideo { return L10n.videoPlay }
        return L10n.viewerShowControls
    }

    private func toggleViewerChrome() {
        if viewerChromeVisible {
            hideViewerChrome()
        } else {
            revealViewerChrome(autoHide: false)
        }
    }

    private func revealViewerChrome(autoHide: Bool = true) {
        viewerChromeVisible = true
        if autoHide, shouldAutoHideViewerChrome {
            scheduleViewerChromeAutoHide()
        } else {
            controlsHideToken += 1
        }
    }

    private func hideViewerChrome() {
        controlsHideToken += 1
        viewerChromeVisible = false
    }

    private var shouldAutoHideViewerChrome: Bool {
        if photo.type.isVideo {
            return videoController.isPlaying && !videoController.hasFinishedPlaying
        }
        if photo.type.isAudio {
            return audioController.isPlaying
        }
        return false
    }

    /// Fade chrome after a few seconds while playback continues.
    private func scheduleViewerChromeAutoHide() {
        controlsHideToken += 1
        let token = controlsHideToken
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            await MainActor.run {
                guard token == controlsHideToken else { return }
                guard shouldAutoHideViewerChrome else { return }
                viewerChromeVisible = false
            }
        }
    }

    private func loadContent() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        do {
            if photo.type.isAudio {
                let prepared = try await AudioVaultLoader.preparePlayback(for: photo, vmk: vmk)
                audioController.load(prepared: prepared)
                onAudioPrepared?(prepared)
                return
            }

            let data = try PhotoRepository().decryptedData(for: photo, vmk: vmk)
            if photo.type.isVideo {
                let ext = photo.playbackFileExtension
                let temp = FileManager.default.temporaryDirectory
                    .appendingPathComponent("\(photo.uuid).\(ext)")
                try data.write(to: temp)
                videoController.load(
                    url: temp,
                    mute: AppConfig.shared.imageViewerMuteVideoPlayer,
                    loop: AppConfig.shared.imageViewerLoopVideos,
                    startRate: Float(AppConfig.shared.imageViewerPlaybackSpeed)
                )
                await MainActor.run {
                    didLoad = true
                    activateVideoPlaybackIfReady()
                }
            } else {
                image = DeviceCapabilities.viewerDisplayImage(from: data)
            }
        } catch {
            AppLogger.error("Viewer load failed: \(error)", category: .general)
        }
    }

    private func configureVideoAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .moviePlayback, options: [])
            try session.setActive(true, options: [])
        } catch {
            // Non-fatal: video still plays, just may share system audio policy.
        }
    }
}

/// Player UI for audio items shown inside the photo viewer.
private struct AudioPlayerView: View {
    let fileName: String
    @ObservedObject var controller: AudioPlaybackController
    var controlsVisible: Bool = true
    var onDismissControls: (() -> Void)? = nil
    var onInteraction: (() -> Void)? = nil

    var body: some View {
        ZStack {
            if controlsVisible {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { onDismissControls?() }

                chromeLayout
            } else {
                immersiveLayout
            }
        }
        .animation(AppSpring.control, value: controlsVisible)
    }

    private var chromeLayout: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)

            waveformSection(height: 88)
                .padding(.horizontal, 24)

            VStack(spacing: 6) {
                Text(fileName)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                Text(L10n.audioBadge)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.top, 20)
            .padding(.horizontal, 24)

            Spacer(minLength: 20)

            VStack(spacing: 16) {
                scrubberSection
                playButton(size: 64)
            }
            .padding(.bottom, 8)
        }
    }

    private var immersiveLayout: some View {
        VStack {
            Spacer()
            waveformSection(height: 120)
                .padding(.horizontal, 32)
            Spacer()
        }
    }

    private func waveformSection(height: CGFloat) -> some View {
        AudioWaveformView(
            samples: controller.waveformSamples,
            progress: controller.duration > 0 ? controller.currentTime / controller.duration : 0,
            interactive: controlsVisible,
            accentColor: VaultPalette.primary,
            onSeek: { fraction in
                HapticFeedback.selectionChanged()
                controller.seek(fraction: fraction)
                onInteraction?()
            }
        )
        .frame(height: height)
        .accessibilityIdentifier("audio.waveform")
    }

    private var scrubberSection: some View {
        VStack(spacing: 8) {
            Slider(
                value: Binding(
                    get: { controller.duration > 0 ? controller.currentTime / controller.duration : 0 },
                    set: { fraction in
                        controller.seek(fraction: fraction)
                        onInteraction?()
                    }
                ),
                in: 0...1
            )
            .tint(VaultPalette.primary)
            .padding(.horizontal, 32)
            .accessibilityIdentifier("audio.scrubber")

            HStack {
                Text(formatTime(controller.currentTime))
                    .font(.caption.monospacedDigit())
                Spacer()
                Text(formatTime(controller.duration))
                    .font(.caption.monospacedDigit())
            }
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, 32)
        }
    }

    private func playButton(size: CGFloat) -> some View {
        Button(action: {
            if controller.isPlaying {
                controller.pause()
            } else {
                controller.play()
            }
            onInteraction?()
        }) {
            Image(systemName: controller.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(VaultPalette.primary)
        }
        .accessibilityLabel(controller.isPlaying ? L10n.pause : L10n.play)
        .accessibilityIdentifier("audio.togglePlay")
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds.rounded())
        let m = total / 60
        let s = total % 60
        return String(format: "%d:%02d", m, s)
    }
}

private struct AudioEditContext: Identifiable {
    let id = UUID()
    let photo: PhotoItem
    let prepared: AudioVaultLoader.PreparedAudio?
}

private struct AudioEditorUnavailableView: View {
    let onDismiss: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ContentUnavailableView(L10n.error, systemImage: "exclamationmark.triangle")
                .navigationTitle(L10n.edit)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(L10n.cancel) {
                            dismiss()
                            onDismiss()
                        }
                    }
                }
        }
    }
}

private struct AudioEditorEntrySheet: View {
    let photo: PhotoItem
    let vmk: Data
    let prefetched: AudioVaultLoader.PreparedAudio?
    let onSave: (URL) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var prepared: AudioVaultLoader.PreparedAudio?
    @State private var loadFailed = false

    init(
        photo: PhotoItem,
        vmk: Data,
        prefetched: AudioVaultLoader.PreparedAudio?,
        onSave: @escaping (URL) -> Void
    ) {
        self.photo = photo
        self.vmk = vmk
        self.prefetched = prefetched
        self.onSave = onSave
        _prepared = State(initialValue: prefetched)
    }

    var body: some View {
        Group {
            if let prepared {
                AudioEditorSheet(
                    sourceURL: prepared.url,
                    duration: prepared.duration,
                    waveformSamples: prepared.waveform,
                    onSave: onSave
                )
            } else if loadFailed {
                NavigationStack {
                    ContentUnavailableView(L10n.error, systemImage: "exclamationmark.triangle")
                        .navigationTitle(L10n.edit)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(L10n.cancel) { dismiss() }
                            }
                        }
                }
            } else {
                NavigationStack {
                    ProgressView(L10n.loading)
                        .navigationTitle(L10n.edit)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(L10n.cancel) { dismiss() }
                            }
                        }
                }
            }
        }
        .task(id: photo.uuid) {
            guard prepared == nil else { return }
            loadFailed = false
            do {
                prepared = try await AudioVaultLoader.prepareForEditor(
                    for: photo,
                    vmk: vmk,
                    prefetched: prefetched
                )
            } catch {
                loadFailed = true
                AppLogger.error("Audio editor load failed: \(error)", category: .general)
            }
        }
    }
}
struct PhotoDetailsSheet: View {
    let photo: PhotoItem
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showRename = false

    var body: some View {
        NavigationStack {
            List {
                Section(L10n.basicInfo) {
                    LabeledContent(L10n.fileName, value: photo.fileName)
                    LabeledContent(L10n.captureTime, value: formatDate(photo.displayTimestamp))
                    LabeledContent(L10n.importDate, value: formatDate(photo.importedAt))
                    LabeledContent(L10n.fileType, value: photo.type.mimeType)
                    LabeledContent(L10n.fileSize, value: ByteCountFormatter.string(fromByteCount: photo.size, countStyle: .file))
                    if let modified = photo.lastModified {
                        LabeledContent(L10n.lastModified, value: formatDate(modified))
                    }
                }

                if hasMetadataSection {
                    Section(L10n.shootInfo) {
                        if let place = photo.capturePlaceName, !place.isEmpty {
                            LabeledContent(L10n.location, value: place)
                        }
                        if let lat = photo.captureLatitude, let lon = photo.captureLongitude {
                            LabeledContent(L10n.coordinates, value: String(format: "%.4f, %.4f", lat, lon))
                        }
                        if let width = photo.pixelWidth, let height = photo.pixelHeight {
                            LabeledContent(L10n.resolution, value: "\(width) × \(height)")
                        }
                        if let make = photo.cameraMake, !make.isEmpty {
                            LabeledContent(L10n.cameraMake, value: make)
                        }
                        if let model = photo.cameraModel, !model.isEmpty {
                            LabeledContent(L10n.cameraModel, value: model)
                        }
                    }
                }

                if let note = photo.userNote, !note.isEmpty {
                    Section(L10n.noteSection) {
                        Text(note)
                    }
                }

                if !photo.tagList.isEmpty {
                    Section(L10n.tagsSection) {
                        Text(photo.tagList.joined(separator: " · "))
                    }
                }

                Section {
                    Button {
                        showRename = true
                    } label: {
                        Label(L10n.rename, systemImage: "pencil")
                    }
                }
            }
            .navigationTitle(L10n.details)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.close) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .vaultSheet(isPresented: $showRename) {
            RenamePhotoSheet(photo: photo) { newName in
                try? PhotoRepository().rename(photo: photo, to: newName, modelContext: modelContext)
            }
        }
    }

    private var hasMetadataSection: Bool {
        photo.capturePlaceName != nil
            || photo.captureLatitude != nil
            || photo.pixelWidth != nil
            || photo.cameraMake != nil
            || photo.cameraModel != nil
    }

    private func formatDate(_ millis: TimeInterval) -> String {
        let date = Date(timeIntervalSince1970: millis / 1000)
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}

/// Sheet for renaming a `PhotoItem`. The original file extension is shown
/// read-only next to the text field so the user understands it's kept
/// automatically (or can be included in the typed name to override).
struct RenamePhotoSheet: View {
    let photo: PhotoItem
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: String
    @FocusState private var nameFocused: Bool

    init(photo: PhotoItem, onSave: @escaping (String) -> Void) {
        self.photo = photo
        self.onSave = onSave
        // Pre-fill with the stem so the user can edit the human-readable
        // part without the extension in the way.
        let stem = (photo.fileName as NSString).deletingPathExtension
        _draft = State(initialValue: stem)
    }

    private var fileExtension: String {
        (photo.fileName as NSString).pathExtension
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 4) {
                        TextField(L10n.nameField, text: $draft)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($nameFocused)
                            .submitLabel(.done)
                            .onSubmit(saveAndDismiss)
                        if !fileExtension.isEmpty {
                            Text(".\(fileExtension)")
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text(L10n.fileNameSection)
                } footer: {
                    Text(L10n.extensionKeptHint)
                }
            }
            .navigationTitle(L10n.rename)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.save, action: saveAndDismiss)
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { nameFocused = true }
        }
        .presentationDetents([.medium])
    }

    private func saveAndDismiss() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        onSave(trimmed)
        dismiss()
    }
}
