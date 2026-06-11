import SwiftUI
import SwiftData
import AVKit

struct AlbumsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AlbumItem.modifiedAt, order: .reverse) private var albums: [AlbumItem]
    @State private var showCreate = false
    @State private var newAlbumName = ""

    var body: some View {
        NavigationStack {
            Group {
                if albums.isEmpty {
                    ContentUnavailableView {
                        Label(L10n.albumsPlaceholder, systemImage: "rectangle.stack")
                    } actions: {
                        Button(L10n.newAlbum) { showCreate = true }
                            .buttonStyle(.borderedProminent)
                            .tint(AppColors.brandDark)
                    }
                } else {
                    List(albums, id: \.uuid) { album in
                        NavigationLink(value: album) {
                            HStack {
                                Image(systemName: "folder.fill")
                                    .foregroundStyle(AppColors.brand)
                                Text(album.name)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle(L10n.albums)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCreate = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationDestination(for: AlbumItem.self) { album in
                AlbumDetailView(album: album)
            }
            .alert(L10n.createAlbumTitle, isPresented: $showCreate) {
                TextField(L10n.createAlbumPlaceholder, text: $newAlbumName)
                Button(L10n.create) { createAlbum() }
                Button(L10n.cancel, role: .cancel) { newAlbumName = "" }
            }
        }
    }

    private func createAlbum() {
        guard !newAlbumName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        try? AlbumRepository().create(name: newAlbumName, modelContext: modelContext)
        newAlbumName = ""
    }
}

struct AlbumDetailView: View {
    let album: AlbumItem
    @Environment(\.modelContext) private var modelContext
    @Query private var allPhotos: [PhotoItem]
    @Query private var allRefs: [AlbumPhotoRef]
    @State private var sort = AppConfig.shared.albumSort()
    @State private var selectionMode = false
    @State private var selectedIDs: Set<String> = []
    @State private var showRename = false
    @State private var newName = ""
    @State private var showDeleteConfirm = false

    private let photoRepo = PhotoRepository()
    private let albumRepo = AlbumRepository()

    private var photos: [PhotoItem] {
        let refs = allRefs.filter { $0.albumUUID == album.uuid }
        let items = albumRepo.photos(in: album, allPhotos: allPhotos, refs: refs)
        return photoRepo.sortedPhotos(items, sort: sort, refs: refs)
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 2)], spacing: 2) {
                ForEach(photos, id: \.uuid) { photo in
                    Group {
                        if selectionMode {
                            PhotoTileView(photo: photo, isSelected: selectedIDs.contains(photo.uuid), selectionMode: true)
                                .onTapGesture {
                                    if selectedIDs.contains(photo.uuid) { selectedIDs.remove(photo.uuid) }
                                    else { selectedIDs.insert(photo.uuid) }
                                }
                        } else {
                            NavigationLink(value: photo.uuid) {
                                PhotoTileView(photo: photo, isSelected: false, selectionMode: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .onLongPressGesture {
                        selectionMode = true
                        selectedIDs.insert(photo.uuid)
                    }
                }
            }
        }
        .navigationTitle(album.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(L10n.rename) {
                        newName = album.name
                        showRename = true
                    }
                    if selectionMode {
                        Button(L10n.removeFromAlbum) { removeSelected() }
                        Button(L10n.pin) { pinSelected(true) }
                        Button(L10n.unpin) { pinSelected(false) }
                    }
                    Divider()
                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Label(L10n.delete + "相簿", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert(L10n.renameAlbumTitle, isPresented: $showRename) {
            TextField(L10n.createAlbumPlaceholder, text: $newName)
            Button(L10n.rename) {
                try? albumRepo.rename(album: album, name: newName, modelContext: modelContext)
            }
            Button(L10n.cancel, role: .cancel) {}
        }
        .alert("删除相簿", isPresented: $showDeleteConfirm) {
            Button(L10n.delete, role: .destructive) { deleteAlbum() }
            Button(L10n.cancel, role: .cancel) {}
        } message: {
            Text("确定要删除相簿 \"\(album.name)\" 吗？相簿内的照片不会被删除。")
        }
        .navigationDestination(for: String.self) { uuid in
            if let photo = photos.first(where: { $0.uuid == uuid }) {
                ImageViewerView(photos: photos, initialPhoto: photo)
            }
        }
    }

    private func removeSelected() {
        let items = photos.filter { selectedIDs.contains($0.uuid) }
        try? albumRepo.unlink(photos: items, from: album, modelContext: modelContext)
        selectionMode = false
        selectedIDs.removeAll()
    }

    private func pinSelected(_ pinned: Bool) {
        let items = photos.filter { selectedIDs.contains($0.uuid) }
        try? albumRepo.setPinned(photos: items, album: album, pinned: pinned, modelContext: modelContext)
        selectionMode = false
        selectedIDs.removeAll()
    }

    private func deleteAlbum() {
        try? albumRepo.delete(album: album, modelContext: modelContext)
    }
}

struct AlbumPickerSheet: View {
    let photoUUIDs: [String]
    let onDone: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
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

    @State private var currentUUID: String
    @State private var showDetails = false
    @ObservedObject private var config = AppConfig.shared

    init(photos: [PhotoItem], initialPhoto: PhotoItem) {
        self.photos = photos
        self.initialPhoto = initialPhoto
        _currentUUID = State(initialValue: initialPhoto.uuid)
    }

    private var currentPhoto: PhotoItem? {
        photos.first { $0.uuid == currentUUID }
    }

    var body: some View {
        TabView(selection: $currentUUID) {
            ForEach(photos, id: \.uuid) { photo in
                ViewerPage(photo: photo)
                    .tag(photo.uuid)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Color.black)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showDetails = true } label: {
                    Image(systemName: "info.circle")
                }
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .sheet(isPresented: $showDetails) {
            if let photo = currentPhoto {
                PhotoDetailsSheet(photo: photo)
            }
        }
    }
}

struct ViewerPage: View {
    let photo: PhotoItem
    @State private var image: UIImage?
    @State private var player: AVPlayer?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if photo.type.isVideo {
                if let player {
                    VideoPlayer(player: player)
                        .ignoresSafeArea()
                }
            } else if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                ProgressView()
            }
        }
        .task { await loadContent() }
        .onDisappear { player?.pause() }
    }

    private func loadContent() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        do {
            let data = try PhotoRepository().decryptedData(for: photo, vmk: vmk)
            if photo.type.isVideo {
                let temp = FileManager.default.temporaryDirectory.appendingPathComponent("\(photo.uuid).mp4")
                try data.write(to: temp)
                let avPlayer = AVPlayer(url: temp)
                avPlayer.isMuted = AppConfig.shared.imageViewerMuteVideoPlayer
                if AppConfig.shared.imageViewerLoopVideos {
                    NotificationCenter.default.addObserver(
                        forName: .AVPlayerItemDidPlayToEndTime,
                        object: avPlayer.currentItem,
                        queue: .main
                    ) { _ in avPlayer.seek(to: .zero); avPlayer.play() }
                }
                player = avPlayer
                avPlayer.play()
                avPlayer.rate = Float(AppConfig.shared.imageViewerPlaybackSpeed)
            } else {
                image = UIImage(data: data)
            }
        } catch {}
    }
}

struct PhotoDetailsSheet: View {
    let photo: PhotoItem

    var body: some View {
        NavigationStack {
            List {
                LabeledContent(L10n.fileName, value: photo.fileName)
                LabeledContent(L10n.importDate, value: formatDate(photo.importedAt))
                LabeledContent(L10n.fileType, value: photo.type.mimeType)
                LabeledContent(L10n.fileSize, value: ByteCountFormatter.string(fromByteCount: photo.size, countStyle: .file))
                if let modified = photo.lastModified {
                    LabeledContent(L10n.lastModified, value: formatDate(modified))
                }
            }
            .navigationTitle(L10n.details)
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }

    private func formatDate(_ millis: TimeInterval) -> String {
        let date = Date(timeIntervalSince1970: millis / 1000)
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}
