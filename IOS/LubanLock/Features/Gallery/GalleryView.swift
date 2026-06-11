import SwiftUI
import SwiftData
import PhotosUI

struct MainTabView: View {
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            GalleryView()
                .tabItem { Label(L10n.allFiles, systemImage: "photo.on.rectangle") }
                .tag(MainTab.gallery)

            AlbumsView()
                .tabItem { Label(L10n.albums, systemImage: "rectangle.stack") }
                .tag(MainTab.albums)

            SettingsView()
                .tabItem { Label(L10n.settings, systemImage: "gearshape") }
                .tag(MainTab.settings)
        }
    }
}

struct GalleryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allPhotos: [PhotoItem]
    @State private var sort: SortPreference = AppConfig.shared.gallerySort()
    @State private var selectionMode = false
    @State private var selectedIDs: Set<String> = []
    @State private var showImportMenu = false
    @State private var showPhotoPicker = false
    @State private var showDeleteConfirm = false
    @State private var showExportConfirm = false
    @State private var showAlbumPicker = false
    @State private var showImportProgress = false
    @State private var importProgress: Double = 0
    @State private var importStatus = L10n.preparing
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showImportResult = false
    @State private var importResultMessage = ""
    @State private var importSuccessCount = 0
    @State private var importFailureCount = 0
    @State private var importCancelled = false

    private let photoRepo = PhotoRepository()

    private var photos: [PhotoItem] {
        photoRepo.sortedPhotos(allPhotos, sort: sort)
    }

    var body: some View {
        NavigationStack {
            Group {
                if photos.isEmpty {
                    ContentUnavailableView {
                        Label(L10n.galleryPlaceholder, systemImage: "photo.on.rectangle")
                    } actions: {
                        Button(L10n.importLabel) { showImportMenu = true }
                            .buttonStyle(.borderedProminent)
                            .tint(AppColors.brandDark)
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 2)], spacing: 2) {
                            ForEach(photos, id: \.uuid) { photo in
                                Group {
                                    if selectionMode {
                                        PhotoTileView(photo: photo, isSelected: selectedIDs.contains(photo.uuid), selectionMode: selectionMode)
                                            .onTapGesture { handleTap(photo) }
                                    } else {
                                        NavigationLink(value: photo.uuid) {
                                            PhotoTileView(photo: photo, isSelected: false, selectionMode: false)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .onLongPressGesture { enterSelection(with: photo) }
                            }
                        }
                    }
                }
            }
            .navigationTitle(L10n.allFiles)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(SortField.allCases) { field in
                            Menu(field.label) {
                                ForEach(SortOrder.allCases, id: \.self) { order in
                                    Button(order.label) {
                                        sort = SortPreference(field: field, order: order)
                                        AppConfig.shared.setGallerySort(sort)
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    if selectionMode {
                        selectionToolbar
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !selectionMode && !photos.isEmpty {
                    HStack {
                        Spacer()
                        Button { showImportMenu = true } label: {
                            Image(systemName: "plus")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                                .frame(width: 56, height: 56)
                                .background(AppColors.brandDark)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 8)
                    }
                }
            }
            .confirmationDialog(L10n.importLabel, isPresented: $showImportMenu, titleVisibility: .visible) {
                Button(L10n.importNewFilesTitle) { showPhotoPicker = true }
                Button(L10n.cancel, role: .cancel) {}
            } message: {
                if AppConfig.shared.deleteImportedFiles {
                    Text(L10n.importDeleteWarning)
                }
            }
            .photosPicker(isPresented: $showPhotoPicker, selection: $pickerItems, maxSelectionCount: 100, matching: .any(of: [.images, .videos]))
            .onChange(of: pickerItems) { _, items in
                guard !items.isEmpty else { return }
                Task { await importItems(items) }
            }
            .sheet(isPresented: $showImportProgress) {
                ProcessSheet(
                    title: L10n.importing,
                    progress: importProgress,
                    status: importStatus,
                    isFinished: importProgress >= 1,
                    onClose: { showImportProgress = false; pickerItems = [] },
                    onCancel: { importCancelled = true }
                )
            }
            .alert(L10n.importLabel, isPresented: $showImportResult) {
                Button(L10n.ok) { showImportResult = false }
            } message: {
                Text(importResultMessage)
            }
            .alert(L10n.delete, isPresented: $showDeleteConfirm) {
                Button(L10n.delete, role: .destructive) { deleteSelected() }
                Button(L10n.cancel, role: .cancel) {}
            } message: {
                Text("\(L10n.deleteConfirm) \(selectedIDs.count) \(L10n.files)")
            }
            .sheet(isPresented: $showAlbumPicker) {
                AlbumPickerSheet(photoUUIDs: Array(selectedIDs)) {
                    cancelSelection()
                }
            }
            .navigationDestination(for: String.self) { uuid in
                if let photo = photos.first(where: { $0.uuid == uuid }) {
                    ImageViewerView(photos: photos, initialPhoto: photo)
                }
            }
        }
    }

    @ViewBuilder
    private var selectionToolbar: some View {
        HStack {
            Text("\(L10n.selectedCount) \(selectedIDs.count)")
                .font(.footnote)
            Spacer()
            Button(L10n.selectAll) { selectedIDs = Set(photos.map(\.uuid)) }
            Button(L10n.addToAlbum) { showAlbumPicker = true }
            Button(L10n.export) { exportSelected() }
            Button(L10n.delete, role: .destructive) { showDeleteConfirm = true }
            Button(L10n.cancel) { cancelSelection() }
        }
    }

    private func handleTap(_ photo: PhotoItem) {
        toggleSelection(photo.uuid)
    }

    private func enterSelection(with photo: PhotoItem) {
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

    private func deleteSelected() {
        let items = photos.filter { selectedIDs.contains($0.uuid) }
        try? photoRepo.delete(photos: items, modelContext: modelContext)
        cancelSelection()
    }

    private func exportSelected() {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        for photo in photos where selectedIDs.contains(photo.uuid) {
            if let data = try? photoRepo.export(photo: photo, vmk: vmk) {
                saveToPhotoLibrary(data: data, photo: photo)
            }
        }
        if AppConfig.shared.deleteExportedFiles {
            deleteSelected()
        } else {
            cancelSelection()
        }
    }

    private func saveToPhotoLibrary(data: Data, photo: PhotoItem) {
        PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: photo.type.isVideo ? .video : .photo, data: data, options: nil)
        }
    }

    private func importItems(_ items: [PhotosPickerItem]) async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        showImportProgress = true
        importProgress = 0
        importStatus = L10n.preparing
        importSuccessCount = 0
        importFailureCount = 0
        importCancelled = false

        for (index, item) in items.enumerated() {
            if importCancelled { break }
            importStatus = "\(index + 1) / \(items.count)"
            do {
                if let data = try await item.loadTransferable(type: Data.self) {
                    let ext = preferredExtension(for: item)
                    let tempURL = FileManager.default.temporaryDirectory
                        .appendingPathComponent(UUID().uuidString)
                        .appendingPathExtension(ext)
                    try data.write(to: tempURL)
                    _ = try await photoRepo.importPhoto(
                        from: tempURL,
                        source: .inApp,
                        modelContext: modelContext,
                        vmk: vmk,
                        deleteOriginal: AppConfig.shared.deleteImportedFiles
                    )
                    importSuccessCount += 1
                    try? FileManager.default.removeItem(at: tempURL)
                } else {
                    importFailureCount += 1
                }
            } catch {
                importFailureCount += 1
            }
            importProgress = Double(index + 1) / Double(items.count)
        }
        importStatus = importCancelled ? "已取消" : L10n.finished
        if importCancelled {
            importResultMessage = "已取消，导入 \(importSuccessCount) 项"
        } else if importFailureCount > 0 {
            importResultMessage = "成功 \(importSuccessCount) 项，失败 \(importFailureCount) 项"
        } else {
            importResultMessage = "成功导入 \(importSuccessCount) 项"
        }
        showImportResult = true
    }

    private func preferredExtension(for item: PhotosPickerItem) -> String {
        if let type = item.supportedContentTypes.first {
            if type.conforms(to: .movie) { return "mp4" }
            if type.conforms(to: .png) { return "png" }
            if type.conforms(to: .jpeg) { return "jpg" }
            if type.conforms(to: .heic) { return "heic" }
            if type.conforms(to: .gif) { return "gif" }
            if type.conforms(to: .webP) { return "webp" }
            if let ext = type.preferredFilenameExtension { return ext }
        }
        return "jpg"
    }
}

struct PhotoTileView: View {
    let photo: PhotoItem
    let isSelected: Bool
    let selectionMode: Bool
    var isPinned: Bool = false

    @State private var thumbnail: UIImage?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                if let thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle()
                        .fill(Color(.secondarySystemBackground))
                        .overlay {
                            Image(systemName: photo.type.isVideo ? "video.fill" : "photo")
                                .foregroundStyle(.secondary)
                        }
                }
            }
            .frame(minWidth: 0, maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fill)
            .clipped()

            if photo.type.isVideo {
                Image(systemName: "play.circle.fill")
                    .foregroundStyle(.white)
                    .shadow(radius: 2)
                    .padding(6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }

            if isPinned {
                Image(systemName: "pin.fill")
                    .font(.caption2)
                    .foregroundStyle(.white)
                    .padding(4)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
                    .padding(4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }

            if selectionMode {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? AppColors.brand : .white)
                    .padding(6)
            }
        }
        .task { await loadThumbnail() }
    }

    private func loadThumbnail() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        if let data = PhotoRepository().thumbnailData(for: photo, vmk: vmk) {
            thumbnail = UIImage(data: data)
        }
    }
}

import Photos
