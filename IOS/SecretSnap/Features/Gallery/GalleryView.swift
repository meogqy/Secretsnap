import SwiftUI
@preconcurrency import SwiftData

struct VaultRootShell: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var subscription = UserSubscriptionManager.shared
    @State private var mainTabBarHeight: CGFloat = VaultBottomTabBar.estimatedHeight

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch coordinator.selectedSection {
                case .library:
                    GalleryView()
                        .accessibilityIdentifier("section.library")
                case .collections:
                    AlbumsView()
                        .accessibilityIdentifier("section.collections")
                case .preferences:
                    SettingsView()
                        .accessibilityIdentifier("section.preferences")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .environment(
                \.vaultMainTabBarInset,
                coordinator.hideTabBar ? 0 : mainTabBarHeight
            )

            if !coordinator.hideTabBar {
                VaultBottomTabBar(selection: $coordinator.selectedSection)
            }
        }
        .background(VaultPalette.surfaceBackground(for: colorScheme).ignoresSafeArea())
        .onPreferenceChange(VaultMainTabBarHeightKey.self) { height in
            guard height > 0 else { return }
            mainTabBarHeight = height
        }
        .onChange(of: coordinator.selectedSection) { oldSection, newSection in
            guard oldSection != newSection else { return }
            HapticFeedback.selectionChanged()
        }
        .fullScreenCover(isPresented: $coordinator.showPaywall) {
            OnboardingPaywallView(showsCloseButton: true) {
                coordinator.showPaywall = false
            }
        }
        .overlay {
            AssetTaskOverlay()
        }
        .task {
            GalleryMaintenance.deduplicateAlbumRefs(modelContext: modelContext)
            await subscription.refreshStatus()
        }
        .task {
            while !Task.isCancelled {
                GalleryMaintenance.purgeExpiredContent(modelContext: modelContext)
                _ = try? await Task.sleep(for: .seconds(60))
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                GalleryMaintenance.purgeExpiredContent(modelContext: modelContext)
            }
        }
    }
}

/// Backward-compatible alias for tests and transitional references.
typealias MainTabView = VaultRootShell

struct GalleryView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.modelContext) private var modelContext
    @Environment(\.vaultMainTabBarInset) private var vaultMainTabBarInset
    @ObservedObject private var subscription = UserSubscriptionManager.shared
    @Query private var allPhotos: [PhotoItem]
    @State private var sort: SortPreference = AppConfig.readGallerySort()
    @State private var selectionMode = false
    @State private var selectedIDs: Set<String> = []
    @State private var navigationPath = NavigationPath()
    @State private var showDeleteConfirm = false
    @State private var showAlbumPicker = false
    @State private var showPrivateTransfer = false
    @State private var mediaFilter: MediaFilter = .all
    @State private var photoList = VaultPhotoListState.empty
    @State private var vaultDataRevision = 0
    @StateObject private var captureSession = VaultCaptureSession()
    @ObservedObject private var config = AppConfig.shared

    private let photoRepo = PhotoRepository()
    private let assetTasks = AssetTaskViewModel.shared

    enum MediaFilter: String, CaseIterable, Identifiable {
        case all
        case photos
        case videos
        case audio

        var id: String { rawValue }

        var label: String {
            switch self {
            case .all: return L10n.filterAll
            case .photos: return L10n.filterPhotos
            case .videos: return L10n.filterVideos
            case .audio: return L10n.filterAudio
            }
        }
    }

    private var galleryListRefreshToken: String {
        "\(vaultDataRevision)-\(mediaFilter.rawValue)-\(sort.field.rawValue)-\(sort.order.rawValue)-\(allPhotos.count)"
    }

    private var allVisibleSelected: Bool {
        photoList.allVisibleSelected(selectedIDs: selectedIDs)
    }

    private var selectionTitle: String {
        String(format: L10n.selectedCountFormat, selectedIDs.count)
    }

    private var canUseGallery: Bool {
        if UITestLaunchSupport.isEnabled {
            return UITestLaunchSupport.premiumGallery
        }
        return subscription.isPremium
    }

    /// Non‑Pro user with an empty vault — full-screen storefront, not a normal gallery.
    private var showsVaultStorefront: Bool {
        !canUseGallery && photoList.isEmpty
    }

    @ToolbarContentBuilder
    private var galleryToolbar: some ToolbarContent {
        if selectionMode {
            ToolbarItem(placement: .topBarLeading) {
                Button(allVisibleSelected ? L10n.deselectAll : L10n.selectAll) {
                    toggleSelectAll()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L10n.cancel) {
                    cancelSelection()
                }
                .accessibilityIdentifier("gallery.selection.cancel")
            }
        } else if showsVaultStorefront {
            ToolbarItem(placement: .principal) {
                Text(L10n.appName)
                    .font(.headline)
                    .accessibilityIdentifier("gallery.title")
            }
        } else {
            ToolbarItem(placement: .topBarLeading) {
                if MediaCaptureManager.isCameraAvailable, canUseGallery {
                    QuickCaptureMenu(
                        onPhoto: { captureSession.beginCapture(.photo) },
                        onVideo: { captureSession.beginCapture(.video) },
                        onAudio: { captureSession.beginCapture(.audio) }
                    )
                    .accessibilityIdentifier("gallery.capture.menu")
                }
            }
            ToolbarItem(placement: .principal) {
                BrowseTitleHeader(
                    title: L10n.allFiles,
                    itemCount: photoList.isEmpty ? nil : photoList.orderedPhotoIDs.count,
                    accessibilityIdentifier: "gallery.title"
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
            }
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    if !photoList.isEmpty {
                        Button(L10n.select) {
                            HapticFeedback.selectionModeChanged()
                            selectionMode = true
                        }
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .accessibilityIdentifier("gallery.select")
                    }
                    GallerySortMenu(sort: $sort)
                        .accessibilityLabel(L10n.sort)
                        .accessibilityIdentifier("gallery.sort")
                }
                .fixedSize(horizontal: true, vertical: false)
                .layoutPriority(0)
            }
        }
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            GalleryContent(
                isPremium: canUseGallery,
                orderedPhotoIDs: photoList.orderedPhotoIDs,
                photosByID: photoList.photosByID,
                selectionMode: selectionMode,
                selectedIDs: $selectedIDs,
                mediaFilter: $mediaFilter,
                onStartTrial: { coordinator.showPaywall = true },
                onTap: handleTap,
                onLongPress: enterSelection,
                onNavigate: { uuid in navigationPath.append(GalleryPhotoRoute(uuid: uuid)) }
            )
            .task(id: galleryListRefreshToken) {
                photoList = await VaultPhotoListResolver.refreshGalleryList(
                    allPhotos: allPhotos,
                    filter: mediaFilter.vaultFilter,
                    sort: sort
                )
            }
            .onReceive(NotificationCenter.default.publisher(for: VaultStoreNotifications.dataDidChange)) { _ in
                vaultDataRevision &+= 1
            }
            .onAppear {
                captureSession.targetAlbum = nil
                if ProcessInfo.processInfo.arguments.contains(UITestLaunchSupport.autoSelectAllFlag),
                   !photoList.isEmpty,
                   !selectionMode {
                    selectionMode = true
                    selectedIDs = Set(photoList.orderedPhotoIDs)
                    if ProcessInfo.processInfo.arguments.contains("-UITestShowDeleteAlert") {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            showDeleteConfirm = true
                        }
                    }
                }
            }
            .navigationTitle(selectionMode ? selectionTitle : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { galleryToolbar }
            .safeAreaInset(edge: .bottom) {
                if selectionMode {
                    selectionActionBar
                        .padding(.bottom, vaultMainTabBarInset)
                }
            }
            .modifier(
                GalleryAttachments(
                    showDeleteConfirm: $showDeleteConfirm,
                    deleteSelected: deleteSelected,
                    selectedCount: selectedIDs.count,
                    showAlbumPicker: $showAlbumPicker,
                    selectedIDsForAlbum: Array(selectedIDs),
                    onAlbumPickerDone: { cancelSelection() }
                )
            )
            .navigationDestination(for: GalleryPhotoRoute.self) { route in
                viewerDestination(uuid: route.uuid)
            }
            .privateTransferSenderSheet(isPresented: $showPrivateTransfer, onDismiss: cancelSelection)
            .vaultCaptureFlow(session: captureSession, config: config)
        }
    }

    @ViewBuilder
    private var selectionActionBar: some View {
        MediaActionBottomBar(items: selectionActionItems)
    }

    private var selectionActionItems: [MediaActionBottomBar.Item] {
        var items: [MediaActionBottomBar.Item] = []
        if PrivateTransferLaunch.canSendFromVault {
            items.append(
                .init(
                    title: L10n.privateTransferToolbar,
                    systemImage: "arrow.up.circle",
                    enabled: !selectedIDs.isEmpty,
                    accessibilityIdentifier: "gallery.privateTransfer"
                ) {
                    beginPrivateTransfer()
                }
            )
        }
        items.append(
            contentsOf: [
                .init(title: L10n.move, systemImage: "folder", enabled: !selectedIDs.isEmpty) {
                    showAlbumPicker = true
                },
                .init(
                    title: L10n.delete,
                    systemImage: "trash",
                    isDestructive: true,
                    enabled: !selectedIDs.isEmpty,
                    accessibilityIdentifier: "gallery.selection.delete"
                ) {
                    promptDeleteSelected()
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

    private func toggleSelectAll() {
        HapticFeedback.selectionModeChanged()
        if allVisibleSelected {
            selectedIDs.removeAll()
        } else {
            selectedIDs = Set(photoList.orderedPhotoIDs)
        }
    }

    private func handleTap(_ photo: PhotoItem) {
        toggleSelection(photo.uuid)
    }

    private func enterSelection(with photo: PhotoItem) {
        HapticFeedback.selectionModeChanged()
        selectionMode = true
        selectedIDs = [photo.uuid]
    }

    private func toggleSelection(_ uuid: String) {
        if selectedIDs.contains(uuid) { selectedIDs.remove(uuid) } else { selectedIDs.insert(uuid) }
    }

    private func cancelSelection() {
        selectionMode = false
        selectedIDs.removeAll()
    }

    private func promptDeleteSelected() {
        guard !selectedIDs.isEmpty else { return }
        HapticFeedback.notification(.warning)
        showDeleteConfirm = true
    }

    private func deleteSelected() {
        let items = photoList.photos(for: selectedIDs)
        let count = items.count
        guard count > 0 else { return }
        // Destructive bulk delete — warning notification makes the user feel
        // they're crossing an irreversible line before the success card shows.
        HapticFeedback.notification(.warning)
        assetTasks.startTask(mode: .deleting, total: count)
        do {
            try photoRepo.delete(photos: items, modelContext: modelContext)
            cancelSelection()
            assetTasks.updateProgress(current: count)
            assetTasks.completeSuccess(
                title: L10n.complete,
                message: L10n.deletedFromVaultCount(count)
            )
        } catch {
            AppLogger.error("Gallery bulk delete failed: \(error)", category: .general)
            assetTasks.fail(L10n.error)
        }
    }

    @ViewBuilder
    fileprivate func viewerDestination(uuid: String) -> some View {
        let all = photoList.orderedPhotos
        if let photo = photoList.photosByID[uuid] {
            ImageViewerView(
                photos: all,
                initialPhoto: photo
            )
        }
    }
}

private struct GalleryContent: View {
    let isPremium: Bool
    let orderedPhotoIDs: [String]
    let photosByID: [String: PhotoItem]
    let selectionMode: Bool
    @Binding var selectedIDs: Set<String>
    @Binding var mediaFilter: GalleryView.MediaFilter
    let onStartTrial: () -> Void
    let onTap: (PhotoItem) -> Void
    let onLongPress: (PhotoItem) -> Void
    let onNavigate: (String) -> Void

    private var isEmpty: Bool { orderedPhotoIDs.isEmpty }

    private var mediaFilterPicker: some View {
        Picker(L10n.filterPicker, selection: $mediaFilter) {
            ForEach(GalleryView.MediaFilter.allCases) { filter in
                Text(filter.label).tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .accessibilityIdentifier("gallery.filter-picker")
    }

    var body: some View {
        if isEmpty && !isPremium {
            LockStorefrontView(onStartTrial: onStartTrial)
                .accessibilityIdentifier("gallery.locked")
        } else {
            VStack(spacing: 0) {
                if !isPremium {
                    PremiumUpsellBanner(onUpgrade: onStartTrial)
                }

                if isEmpty {
                    mediaFilterPicker
                    GalleryEmptyState(onUpgrade: onStartTrial, showsUpgrade: !isPremium)
                } else {
                    mediaFilterPicker
                    SelectablePhotoGridView(
                        orderedPhotoIDs: orderedPhotoIDs,
                        photosByID: photosByID,
                        selectionMode: selectionMode,
                        selectedIDs: $selectedIDs,
                        browseCallbacks: PhotoGridBrowseCallbacks(
                            onNavigate: { photo in onNavigate(photo.uuid) },
                            onLongPress: onLongPress
                        ),
                        interactionPolicy: selectionMode ? .selectionMode : .browseRequiresHold
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .accessibilityIdentifier(isEmpty ? "gallery.empty-state" : "gallery.content")
        }
    }
}

private struct GalleryEmptyState: View {
    let onUpgrade: () -> Void
    let showsUpgrade: Bool

    var body: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 24)

            Image(systemName: "photo.on.rectangle")
                .font(.system(size: 44))
                .foregroundStyle(VaultPalette.primary.opacity(0.7))

            VStack(spacing: 8) {
                Text(L10n.galleryPlaceholder)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                if showsUpgrade {
                    Text(L10n.lockStorefrontSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                } else {
                    Text(L10n.galleryEmptyHint)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
            }

            if showsUpgrade {
                Button(L10n.lockStorefrontCTA, action: onUpgrade)
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 32)
                    .accessibilityIdentifier("gallery.storefront.cta")
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityIdentifier("gallery.empty-state")
    }
}

private struct GallerySortMenu: View {
    @Binding var sort: SortPreference
    @State private var selectionFeedback = 0

    private var displayedField: SortField {
        SortField.galleryBrowserFields.contains(sort.field) ? sort.field : .importDate
    }

    var body: some View {
        Menu {
            Section {
                Picker(L10n.sort, selection: fieldBinding) {
                    ForEach(SortField.galleryBrowserFields) { field in
                        Label(field.label, systemImage: field.menuSymbolName)
                            .tag(field)
                    }
                }
                .pickerStyle(.inline)
            }

            Divider()

            Section {
                Picker(L10n.sort, selection: orderBinding) {
                    ForEach(SortOrder.allCases, id: \.self) { order in
                        Label(order.label, systemImage: order.menuSymbolName)
                            .tag(order)
                    }
                }
                .pickerStyle(.inline)
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
                .font(.body.weight(.semibold))
                .frame(minWidth: 28, minHeight: 28)
                .contentShape(Rectangle())
        }
        .menuOrder(.fixed)
        .sensoryFeedback(.selection, trigger: selectionFeedback)
    }

    private var fieldBinding: Binding<SortField> {
        Binding(
            get: { displayedField },
            set: { scheduleSortUpdate(field: $0, order: sort.order) }
        )
    }

    private var orderBinding: Binding<SortOrder> {
        Binding(
            get: { sort.order },
            set: { scheduleSortUpdate(field: displayedField, order: $0) }
        )
    }

    private func scheduleSortUpdate(field: SortField, order: SortOrder) {
        let next = SortPreference(field: field, order: order)
        guard sort != next else { return }
        Task { @MainActor in
            sort = next
            AppConfig.writeGallerySort(next)
            selectionFeedback &+= 1
        }
    }
}

// MARK: - Background maintenance

@MainActor
private enum GalleryMaintenance {
    /// Best-effort cleanup on tab load; the gallery stays usable if deduplication fails.
    static func deduplicateAlbumRefs(modelContext: ModelContext) {
        do {
            try AlbumRepository.deduplicateRefs(modelContext: modelContext)
        } catch {
            AppLogger.warning("Album ref deduplication failed: \(error)", category: .general)
        }
    }

    /// Removes expired vault items; failures are logged and retried on the next interval.
    static func purgeExpiredContent(modelContext: ModelContext) {
        do {
            let removed = try ContentExpirationService.purgeExpired(modelContext: modelContext)
            if removed > 0 {
                AppLogger.info("Purged \(removed) expired vault item(s)", category: .general)
            }
        } catch {
            AppLogger.error("Expired content purge failed: \(error)", category: .general)
        }
    }
}

private struct GalleryAttachments: ViewModifier {
    @Binding var showDeleteConfirm: Bool
    let deleteSelected: () -> Void
    let selectedCount: Int
    @Binding var showAlbumPicker: Bool
    let selectedIDsForAlbum: [String]
    let onAlbumPickerDone: () -> Void

    func body(content: Content) -> some View {
        content
            .vaultDeleteConfirmAlert(
                isPresented: $showDeleteConfirm,
                count: selectedCount,
                onDelete: { deleteSelected() }
            )
            .vaultSheet(isPresented: $showAlbumPicker) {
                AlbumPickerSheet(photoUUIDs: selectedIDsForAlbum) {
                    onAlbumPickerDone()
                }
            }
    }
}
