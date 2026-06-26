import SwiftUI
@preconcurrency import SwiftData
import CoreLocation
import UIKit
import AVKit

// MARK: - Tab bar visibility (detail viewer must not be occluded)

private struct TabBarHider: UIViewControllerRepresentable {
    let hidden: Bool

    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        DispatchQueue.main.async {
            uiViewController.tabBarController?.tabBar.isHidden = hidden
        }
    }
}

extension View {
    func hidesMainTabBar(_ hidden: Bool) -> some View {
        background(TabBarHider(hidden: hidden))
    }
}

// MARK: - Bottom toolbar (Edit / Delete / More)

struct ViewerBottomToolbar: View {
    let showEdit: Bool
    var showTransfer: Bool = false
    var editAccessibilityIdentifier: String? = nil
    let onEdit: () -> Void
    var onTransfer: (() -> Void)? = nil
    let onDelete: () -> Void
    let onMore: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                if showEdit {
                    toolbarItem(
                        L10n.edit,
                        systemImage: "slider.horizontal.3",
                        action: onEdit,
                        accessibilityIdentifier: editAccessibilityIdentifier
                    )
                }
                if showTransfer, let onTransfer {
                    toolbarItem(
                        L10n.privateTransferToolbar,
                        systemImage: "arrow.up.circle",
                        action: onTransfer,
                        accessibilityIdentifier: "viewer.privateTransfer"
                    )
                }
                toolbarItem(L10n.delete, systemImage: "trash", action: onDelete, isDestructive: true)
                toolbarItem(L10n.more, systemImage: "ellipsis.circle", action: onMore)
            }
            .padding(.horizontal, 4)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity)
        .background {
            LinearGradient(
                colors: [Color.black.opacity(0.05), Color.black.opacity(0.88)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    @ViewBuilder
    private func toolbarItem(
        _ title: String,
        systemImage: String,
        action: @escaping () -> Void,
        isDestructive: Bool = false,
        accessibilityIdentifier: String? = nil
    ) -> some View {
        let button = Button(action: {
            if isDestructive {
                HapticFeedback.notification(.warning)
            } else {
                HapticFeedback.lightImpact()
            }
            action()
        }) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.title3)
                Text(title)
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(isDestructive ? Color.red : Color.white.opacity(0.95))
        }
        .buttonStyle(PhotosPressableButtonStyle())

        if let accessibilityIdentifier {
            button.accessibilityIdentifier(accessibilityIdentifier)
        } else {
            button
        }
    }
}

// MARK: - "More" menu sheet (PV-style)

struct ViewerMoreSheet: View {
    let photo: PhotoItem
    let album: AlbumItem?
    let isPinned: Bool
    let onDetails: () -> Void
    let onTags: () -> Void
    let onNote: () -> Void
    let onRename: () -> Void
    let onMove: () -> Void
    let onSlideshow: () -> Void
    let onSetCover: () -> Void
    let onTogglePin: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text(photo.fileName)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .padding(.top, 8)
                    .padding(.horizontal)

                HStack(spacing: 0) {
                    quickAction(L10n.details, systemImage: "info.circle", action: onDetails)
                    quickAction(L10n.tags, systemImage: "tag", action: onTags)
                    quickAction(L10n.addNote, systemImage: "text.bubble", action: onNote)
                }
                .padding(.vertical, 16)

                Divider()

                List {
                    Button(action: onRename) {
                        Label(L10n.rename, systemImage: "pencil")
                    }
                    Button(action: onMove) {
                        Label(L10n.moveTo, systemImage: "folder")
                    }
                    if photo.type.isImage || photo.type.isVideo {
                        Button(action: onSlideshow) {
                            Label(L10n.slideshow, systemImage: "play.rectangle")
                        }
                    }
                    if album != nil, photo.type.isImage {
                        Button(action: onSetCover) {
                            Label(L10n.setAlbumCover, systemImage: "photo.on.rectangle.angled")
                        }
                    }
                    if album != nil {
                        Button(action: onTogglePin) {
                            Label(isPinned ? L10n.unpin : L10n.pin, systemImage: isPinned ? "pin.slash" : "pin")
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle(L10n.more)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.close) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func quickAction(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .frame(width: 52, height: 52)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(Circle())
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PhotosPressableButtonStyle())
    }
}

// MARK: - Metadata header

struct ViewerMetadataHeader: View {
    let photo: PhotoItem
    @State private var placeName: String?

    var body: some View {
        VStack(spacing: 2) {
            if let placeName, !placeName.isEmpty {
                Text(placeName)
                    .font(.subheadline.weight(.medium))
            }
            Text(formattedDate)
                .font(.caption)
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .task(id: photo.uuid) {
            placeName = photo.capturePlaceName
            await resolvePlaceNameIfNeeded()
        }
    }

    private var formattedDate: String {
        let date = Date(timeIntervalSince1970: photo.displayTimestamp / 1000)
        return date.formatted(
            .dateTime
                .year()
                .month(.wide)
                .day()
                .hour()
                .minute()
                .locale(Locale.current)
        )
    }

    private func resolvePlaceNameIfNeeded() async {
        guard placeName == nil,
              let lat = photo.captureLatitude,
              let lon = photo.captureLongitude else { return }
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: lat, longitude: lon)
        guard let placemark = try? await geocoder.reverseGeocodeLocation(location).first else { return }
        let resolved = placemark.locality
            ?? placemark.subLocality
            ?? placemark.administrativeArea
            ?? placemark.name
        await MainActor.run {
            placeName = resolved
        }
    }
}

// MARK: - Move to album

struct MoveToAlbumSheet: View {
    let photo: PhotoItem
    let sourceAlbum: AlbumItem?
    let onMoved: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AlbumItem.modifiedAt, order: .reverse) private var albums: [AlbumItem]

    private var destinationAlbums: [AlbumItem] {
        albums.filter { $0.uuid != sourceAlbum?.uuid }
    }

    var body: some View {
        NavigationStack {
            List(destinationAlbums, id: \.uuid) { album in
                Button(album.name) {
                    try? AlbumRepository().move(photo: photo, from: sourceAlbum, to: album, modelContext: modelContext)
                    onMoved()
                    dismiss()
                }
            }
            .navigationTitle(L10n.moveTo)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
            }
        }
    }
}

// MARK: - Tags / Note sheets

struct PhotoTagsSheet: View {
    let photo: PhotoItem
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var draft: String
    @FocusState private var focused: Bool

    init(photo: PhotoItem) {
        self.photo = photo
        _draft = State(initialValue: photo.tags ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(L10n.tagsPlaceholder, text: $draft)
                        .focused($focused)
                } footer: {
                    Text(L10n.tagsManageHint)
                }
                if !photo.tagList.isEmpty {
                    Section(L10n.currentTags) {
                        FlowTagsView(tags: photo.tagList)
                    }
                }
            }
            .navigationTitle(L10n.tags)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.save, action: save)
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.medium])
    }

    private func save() {
        let tags = draft.split(separator: ",").map(String.init)
        try? PhotoRepository().updateTags(photo: photo, tags: tags, modelContext: modelContext)
        dismiss()
    }
}

struct PhotoNoteSheet: View {
    let photo: PhotoItem
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var draft: String
    @FocusState private var focused: Bool

    init(photo: PhotoItem) {
        self.photo = photo
        _draft = State(initialValue: photo.userNote ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextEditor(text: $draft)
                        .frame(minHeight: 120)
                        .focused($focused)
                }
            }
            .navigationTitle(L10n.addNote)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.save, action: save)
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        try? PhotoRepository().updateNote(photo: photo, note: draft, modelContext: modelContext)
        dismiss()
    }
}

private struct FlowTagsView: View {
    let tags: [String]

    var body: some View {
        WrapHStack(items: tags) { tag in
            Text(tag)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(Capsule())
        }
    }
}

/// Simple horizontal-flow layout for tag chips.
private struct WrapHStack<Item: Hashable, Content: View>: View {
    let items: [Item]
    let content: (Item) -> Content

    var body: some View {
        var width: CGFloat = 0
        var height: CGFloat = 0
        return GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                ForEach(items, id: \.self) { item in
                    content(item)
                        .padding(.trailing, 6)
                        .padding(.bottom, 6)
                        .alignmentGuide(.leading) { dimension in
                            if abs(width - dimension.width) > geometry.size.width {
                                width = 0
                                height -= dimension.height
                            }
                            let result = width
                            if item == items.last {
                                width = 0
                            } else {
                                width -= dimension.width
                            }
                            return result
                        }
                        .alignmentGuide(.top) { _ in
                            let result = height
                            if item == items.last {
                                height = 0
                            }
                            return result
                        }
                }
            }
        }
        .frame(minHeight: 28)
    }
}

// MARK: - Basic image editor (rotate)

struct PhotoEditSheet: View {
    let photo: PhotoItem
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var image: UIImage?
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding()
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            .navigationTitle(L10n.edit)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .bottomBar) {
                    HStack {
                        Button {
                            rotate(left: true)
                        } label: {
                            Label(L10n.rotateLeft, systemImage: "rotate.left")
                        }
                        Spacer()
                        Button {
                            rotate(left: false)
                        } label: {
                            Label(L10n.rotateRight, systemImage: "rotate.right")
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.save) {
                        Task { await save() }
                    }
                    .disabled(image == nil || isSaving)
                }
            }
        }
        .task { await loadImage() }
    }

    private func loadImage() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        guard let data = try? PhotoRepository().decryptedData(for: photo, vmk: vmk),
              let uiImage = UIImage(data: data) else { return }
        await MainActor.run { image = uiImage }
    }

    private func rotate(left: Bool) {
        guard let current = image else { return }
        image = current.rotated(by: left ? -.pi / 2 : .pi / 2)
    }

    private func save() async {
        guard let image, let vmk = SessionRepository.shared.session?.vmk else { return }
        isSaving = true
        defer { isSaving = false }
        guard let data = image.jpegData(compressionQuality: 0.92)
            ?? image.pngData() else { return }
        do {
            try await PhotoRepository().replaceMediaData(photo: photo, data: data, vmk: vmk, modelContext: modelContext)
            onSaved()
            dismiss()
        } catch {
            // Keep sheet open; user can retry.
        }
    }
}

private extension UIImage {
    func rotated(by radians: CGFloat) -> UIImage {
        let newSize = CGRect(origin: .zero, size: size)
            .applying(CGAffineTransform(rotationAngle: radians))
            .integral.size
        UIGraphicsBeginImageContextWithOptions(newSize, false, scale)
        defer { UIGraphicsEndImageContext() }
        guard let context = UIGraphicsGetCurrentContext() else { return self }
        context.translateBy(x: newSize.width / 2, y: newSize.height / 2)
        context.rotate(by: radians)
        draw(in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
        return UIGraphicsGetImageFromCurrentImageContext() ?? self
    }
}

// MARK: - Slideshow overlay

struct SlideshowControls: View {
    let onStop: () -> Void

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button(L10n.slideshowExit, action: onStop)
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .padding()
            }
            Spacer()
        }
    }
}

enum SlideshowController {
    static func nextUUID(in photos: [PhotoItem], after currentUUID: String) -> String? {
        guard let index = photos.firstIndex(where: { $0.uuid == currentUUID }) else { return photos.first?.uuid }
        let next = photos.index(after: index)
        return next < photos.endIndex ? photos[next].uuid : photos.first?.uuid
    }
}

// MARK: - Pinch-to-zoom (Photos-style)

struct ZoomableImageView: UIViewRepresentable {
    let image: UIImage
    var onSingleTap: (() -> Void)? = nil

    func makeCoordinator() -> ZoomScrollCoordinator {
        let coordinator = ZoomScrollCoordinator()
        coordinator.intrinsicContentSize = image.size
        coordinator.onSingleTap = onSingleTap
        return coordinator
    }

    func makeUIView(context: Context) -> ZoomScrollView {
        makeZoomScrollView(coordinator: context.coordinator) { scrollView in
            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFit
            imageView.isUserInteractionEnabled = true
            scrollView.addSubview(imageView)
            context.coordinator.contentView = imageView
        }
    }

    func updateUIView(_ scrollView: ZoomScrollView, context: Context) {
        guard let imageView = context.coordinator.contentView as? UIImageView else { return }
        context.coordinator.onSingleTap = onSingleTap
        if imageView.image !== image {
            imageView.image = image
            context.coordinator.intrinsicContentSize = image.size
            context.coordinator.resetZoom(animated: false)
        }
        context.coordinator.layoutContent()
    }
}

struct ZoomableVideoPlayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeCoordinator() -> ZoomScrollCoordinator {
        ZoomScrollCoordinator()
    }

    func makeUIView(context: Context) -> ZoomScrollView {
        makeZoomScrollView(coordinator: context.coordinator) { scrollView in
            let playerView = ZoomablePlayerContainerView()
            playerView.player = player
            scrollView.addSubview(playerView)
            context.coordinator.contentView = playerView
        }
    }

    func updateUIView(_ scrollView: ZoomScrollView, context: Context) {
        (context.coordinator.contentView as? ZoomablePlayerContainerView)?.player = player
        context.coordinator.intrinsicContentSize = scrollView.bounds.size
        context.coordinator.layoutContent()
    }
}

private func makeZoomScrollView(
    coordinator: ZoomScrollCoordinator,
    configure: (ZoomScrollView) -> Void
) -> ZoomScrollView {
    let scrollView = ZoomScrollView()
    scrollView.delegate = coordinator
    scrollView.minimumZoomScale = 1
    scrollView.maximumZoomScale = 4
    scrollView.bouncesZoom = true
    scrollView.showsHorizontalScrollIndicator = false
    scrollView.showsVerticalScrollIndicator = false
    scrollView.backgroundColor = .black
    scrollView.contentInsetAdjustmentBehavior = .never
    scrollView.onLayout = { [weak coordinator] in
        coordinator?.layoutContent()
    }

    configure(scrollView)

    coordinator.scrollView = scrollView
    coordinator.installDoubleTap(on: scrollView)
    coordinator.installSingleTap(on: scrollView)
    return scrollView
}

final class ZoomScrollView: UIScrollView {
    var onLayout: (() -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayout?()
    }
}

final class ZoomablePlayerContainerView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }

    private var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

    var player: AVPlayer? {
        get { playerLayer.player }
        set {
            playerLayer.player = newValue
            playerLayer.videoGravity = .resizeAspect
        }
    }
}

final class ZoomScrollCoordinator: NSObject, UIScrollViewDelegate {
    weak var scrollView: UIScrollView?
    weak var contentView: UIView?
    var intrinsicContentSize = CGSize.zero
    var onSingleTap: (() -> Void)?
    private var doubleTapRecognizer: UITapGestureRecognizer?

    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        contentView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerContent()
    }

    func installDoubleTap(on scrollView: UIScrollView) {
        let recognizer = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        recognizer.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(recognizer)
        doubleTapRecognizer = recognizer
    }

    func installSingleTap(on scrollView: UIScrollView) {
        guard onSingleTap != nil else { return }
        let recognizer = UITapGestureRecognizer(target: self, action: #selector(handleSingleTap(_:)))
        recognizer.numberOfTapsRequired = 1
        if let doubleTapRecognizer {
            recognizer.require(toFail: doubleTapRecognizer)
        }
        scrollView.addGestureRecognizer(recognizer)
    }

    @objc private func handleSingleTap(_ recognizer: UITapGestureRecognizer) {
        onSingleTap?()
    }

    func layoutContent() {
        guard let scrollView, let contentView else { return }
        guard scrollView.bounds.width > 0, scrollView.bounds.height > 0 else { return }

        let viewport = scrollView.bounds.size
        let natural = resolvedNaturalSize()
        guard natural.width > 0, natural.height > 0 else { return }

        let fitScale = min(viewport.width / natural.width, viewport.height / natural.height)
        let fitted = CGSize(width: natural.width * fitScale, height: natural.height * fitScale)
        if abs(scrollView.zoomScale - 1) < 0.01 {
            contentView.frame = CGRect(origin: .zero, size: fitted)
            scrollView.contentSize = fitted
        }
        centerContent()
    }

    private func resolvedNaturalSize() -> CGSize {
        if intrinsicContentSize.width > 0, intrinsicContentSize.height > 0 {
            return intrinsicContentSize
        }
        if let imageView = contentView as? UIImageView, let image = imageView.image {
            return image.size
        }
        return scrollView?.bounds.size ?? .zero
    }

    func resetZoom(animated: Bool) {
        scrollView?.setZoomScale(1, animated: animated)
        layoutContent()
    }

    func centerContent() {
        guard let scrollView, let contentView else { return }
        let bounds = scrollView.bounds.size
        var frame = contentView.frame
        frame.origin.x = frame.width < bounds.width ? (bounds.width - frame.width) * 0.5 : 0
        frame.origin.y = frame.height < bounds.height ? (bounds.height - frame.height) * 0.5 : 0
        contentView.frame = frame
    }

    @objc private func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        guard let scrollView, let contentView else { return }
        if scrollView.zoomScale > scrollView.minimumZoomScale + 0.01 {
            scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
            return
        }
        let point = recognizer.location(in: contentView)
        let targetScale = min(scrollView.maximumZoomScale, scrollView.minimumZoomScale * 2.5)
        let zoomSize = scrollView.bounds.size
        let width = zoomSize.width / targetScale
        let height = zoomSize.height / targetScale
        let rect = CGRect(
            x: point.x - width * 0.5,
            y: point.y - height * 0.5,
            width: width,
            height: height
        )
        scrollView.zoom(to: rect, animated: true)
    }
}

// MARK: - Video playback coordinator (editor / overlay audio focus)
//
// Viewer pages keep their `VideoPlayerController` alive under a full-screen
// editor cover — SwiftUI does not call `onDisappear` on the page beneath.
// This coordinator pauses every registered background player when an editing
// session starts and resumes only those that were actively playing.
@MainActor
final class VideoPlaybackCoordinator {
    static let shared = VideoPlaybackCoordinator()

    private var controllers: [ObjectIdentifier: VideoPlayerController] = [:]
    private var editorSessionDepth = 0
    private var resumeAfterEditor: Set<ObjectIdentifier> = []

    private init() {}

    func register(_ controller: VideoPlayerController) {
        controllers[ObjectIdentifier(controller)] = controller
    }

    func unregister(_ controller: VideoPlayerController) {
        let id = ObjectIdentifier(controller)
        controllers.removeValue(forKey: id)
        resumeAfterEditor.remove(id)
    }

    /// Call when a video editor (or other overlay player) is presented.
    func beginEditorSession() {
        editorSessionDepth += 1
        guard editorSessionDepth == 1 else { return }

        resumeAfterEditor.removeAll()
        for (id, controller) in controllers {
            if controller.suspendForEditorOverlay() {
                resumeAfterEditor.insert(id)
            }
        }
    }

    /// Call when the editor is dismissed. Restores playback for players that
    /// were active before the overlay appeared.
    func endEditorSession() {
        guard editorSessionDepth > 0 else { return }
        editorSessionDepth -= 1
        guard editorSessionDepth == 0 else { return }

        for id in resumeAfterEditor {
            controllers[id]?.resumeAfterEditorOverlayIfNeeded()
        }
        resumeAfterEditor.removeAll()
    }
}

// MARK: - Video player controller (lifecycle owner for AVPlayer)
//
// Why a controller instead of a `@State` AVPlayer in the view:
//   1. KVO + NotificationCenter observers must be torn down deterministically
//      when the page slides out, otherwise multiple "dead" AVPlayers keep
//      holding hardware decoders and audio focus.
//   2. The 11-locale UI needs bindings for `isPlaying`, `currentTime`,
//      `duration`, `rate` — easier to maintain as one @Published surface than
//      five separate SwiftUI @State vars.
//   3. `play()` / `pause()` and the time observer need to be reset/reinstalled
//      whenever `replaceCurrentItem` swaps to a new track, which a view-only
//      `task(id:)` cannot express cleanly.
@MainActor
final class VideoPlayerController: ObservableObject {
    // Backing AVPlayer. Reused across item swaps so we don't allocate a new
    // decoder pipeline for every slide.
    @Published private(set) var player: AVPlayer = AVPlayer()

    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var currentTime: Double = 0
    @Published private(set) var duration: Double = 0
    /// `true` after the current item reaches its end (non-looping playback).
    /// Drives the replay affordance in the controls overlay.
    @Published private(set) var hasFinishedPlaying: Bool = false
    /// Persisted desired playback rate (0.5/1/1.5/2). Distinct from
    /// `player.rate`, which is 0 while paused.
    @Published var rate: Float = 1.0

    private var timeObserver: Any?
    private var statusObserver: NSKeyValueObservation?
    private var rateObserver: NSKeyValueObservation?
    private var endObserver: NSObjectProtocol?
    private var loopEnabled: Bool = false
    @Published private(set) var isMuted: Bool = false
    private var shouldResumeAfterEditorOverlay = false

    var hasLoadedItem: Bool { player.currentItem != nil }

    init() {
        // Time observer fires 4x/second — frequent enough for a smooth slider,
        // cheap enough not to stutter the swiper. Closure is delivered on the
        // main queue, so we hop into MainActor explicitly to satisfy Swift 6
        // strict concurrency.
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.25, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            let seconds = time.seconds.isFinite ? time.seconds : 0
            Task { @MainActor in
                guard let self else { return }
                self.currentTime = seconds
            }
        }

        // Mirror the AVPlayer.timeControlStatus into `isPlaying` so the
        // center button stays in sync with the actual transport state
        // (loading, paused, playing, etc.).
        rateObserver = player.observe(\.timeControlStatus, options: [.new]) { [weak self] p, _ in
            Task { @MainActor in
                guard let self else { return }
                let playing = (p.timeControlStatus == .playing)
                self.isPlaying = playing
                if playing {
                    self.hasFinishedPlaying = false
                }
            }
        }
    }

    deinit {
        statusObserver?.invalidate()
        rateObserver?.invalidate()
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
    }

    // MARK: Item management

    /// Load a new item without starting playback. Call `play()` (or
    /// `replay()`) once the page is active so off-screen TabView pages
    /// don't grab audio focus while the user is still watching another
    /// video.
    func load(url: URL, mute: Bool, loop: Bool, startRate: Float) {
        self.isMuted = mute
        self.loopEnabled = loop
        self.rate = startRate

        if let endObserver { NotificationCenter.default.removeObserver(endObserver); self.endObserver = nil }

        let item = AVPlayerItem(url: url)

        statusObserver?.invalidate()
        statusObserver = item.observe(\.status, options: [.new]) { [weak self] observed, _ in
            Task { @MainActor in
                guard let self else { return }
                if observed.status == .readyToPlay {
                    let cmDuration = observed.duration
                    if cmDuration.isNumeric, !cmDuration.isIndefinite {
                        self.duration = CMTimeGetSeconds(cmDuration)
                    }
                }
            }
        }

        player.replaceCurrentItem(with: item)
        applyMute()
        currentTime = 0
        duration = 0
        isPlaying = false
        hasFinishedPlaying = false

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                if self.loopEnabled {
                    self.replay()
                } else {
                    self.isPlaying = false
                    self.hasFinishedPlaying = true
                    if self.duration > 0 {
                        self.currentTime = self.duration
                    }
                }
            }
        }

        ScreenCaptureProtector.shared.registerPlayback(self)
    }

    /// Backward-compatible helper — loads then immediately plays.
    func loadAndPlay(url: URL, mute: Bool, loop: Bool, startRate: Float) {
        load(url: url, mute: mute, loop: loop, startRate: startRate)
        beginPlayback()
    }

    /// Start or resume playback at the stored `rate`.
    func play() {
        if hasFinishedPlaying {
            replay()
            return
        }
        beginPlayback()
    }

    /// Seek to the beginning and play. Used for replay and auto-loop.
    func replay() {
        hasFinishedPlaying = false
        player.pause()
        player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.currentTime = 0
                self.beginPlayback()
            }
        }
    }

    private func beginPlayback() {
        guard player.currentItem != nil else { return }
        let playbackRate = max(0.1, rate)
        // `playImmediately(atRate:)` is the only reliable way to combine
        // "start" + "non-1× rate" on every iOS version we support (17+).
        // Calling `play()` then mutating `rate` races on older hardware and
        // silently falls back to 1×.
        player.playImmediately(atRate: playbackRate)
        hasFinishedPlaying = false
    }

    func pause() {
        player.pause()
    }

    func togglePlay() {
        if isPlaying {
            pause()
        } else if hasFinishedPlaying {
            replay()
        } else {
            play()
        }
    }

    /// Sets desired playback rate. Changing speed while paused does not
    /// start playback; it only affects the next `play()` / `replay()`.
    func setRate(_ newRate: Float) {
        rate = newRate
        if isPlaying {
            player.rate = newRate
        }
    }

    func seek(toFraction fraction: Double) {
        guard duration > 0 else { return }
        let target = max(0, min(1, fraction)) * duration
        let cm = CMTime(seconds: target, preferredTimescale: 600)
        hasFinishedPlaying = false
        player.seek(to: cm, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    /// Pause when the page slides out of view. Keeps the loaded item so a
    /// swipe-back does not need to decrypt + rebuild the temp file.
    func suspend() {
        player.pause()
        isPlaying = false
    }

    /// Pause for a full-screen overlay (e.g. video editor). Returns `true`
    /// when playback was active and should be restored after the overlay.
    @discardableResult
    func suspendForEditorOverlay() -> Bool {
        shouldResumeAfterEditorOverlay = isPlaying && !hasFinishedPlaying
        if isPlaying {
            suspend()
        }
        return shouldResumeAfterEditorOverlay
    }

    /// Resume background playback after the editor dismisses, if appropriate.
    func resumeAfterEditorOverlayIfNeeded() {
        guard shouldResumeAfterEditorOverlay else { return }
        shouldResumeAfterEditorOverlay = false
        play()
    }

    /// Stop and drop the current item. Only call when the owning view is
    /// permanently destroyed (not on every TabView page swap).
    func teardown() {
        ScreenCaptureProtector.shared.unregisterPlayback(self)
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        endObserver = nil
        statusObserver?.invalidate(); statusObserver = nil
        rateObserver?.invalidate(); rateObserver = nil
        player.pause()
        player.replaceCurrentItem(with: nil)
        currentTime = 0
        duration = 0
        isPlaying = false
        hasFinishedPlaying = false
    }

    private func applyMute() {
        player.isMuted = isMuted
        player.volume = isMuted ? 0 : 1
    }

    func setMute(_ value: Bool) {
        isMuted = value
        applyMute()
    }

    func toggleMute() {
        setMute(!isMuted)
    }
}

// MARK: - Video player controls overlay
//
// Photos-style chrome: hidden while playing, revealed on tap, auto-fades
// after a few seconds. Video stays visible — only top/bottom gradient scrims
// lift controls off the picture (no full-screen material blur).
struct VideoPlayerControlsOverlay: View {
    @ObservedObject var controller: VideoPlayerController
    let isVisible: Bool
    let onDismiss: () -> Void
    let onInteraction: () -> Void

    private var centerIconName: String {
        if controller.isPlaying {
            return "pause.fill"
        }
        if controller.hasFinishedPlaying {
            return "arrow.clockwise"
        }
        return "play.fill"
    }

    private var centerAccessibilityLabel: String {
        if controller.isPlaying {
            return L10n.videoPause
        }
        if controller.hasFinishedPlaying {
            return L10n.videoReplay
        }
        return L10n.videoPlay
    }

    var body: some View {
        ZStack {
            if isVisible {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { onDismiss() }
                    .background { chromeGradients }
                    .ignoresSafeArea()
                    .transition(.opacity)

                Button {
                    HapticFeedback.lightImpact()
                    controller.togglePlay()
                    onInteraction()
                } label: {
                    Image(systemName: centerIconName)
                        .font(.system(size: controller.hasFinishedPlaying && !controller.isPlaying ? 44 : 56, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 80, height: 80)
                        .background(Circle().fill(Color.black.opacity(0.45)))
                        .contentShape(Circle())
                }
                .buttonStyle(PhotosPressableButtonStyle(scale: 0.92))
                .accessibilityLabel(centerAccessibilityLabel)
                .accessibilityIdentifier(controller.hasFinishedPlaying && !controller.isPlaying ? "video.replay" : "video.togglePlay")
                .frame(minWidth: 64, minHeight: 64)
            }
        }
        .overlay(alignment: .topTrailing) {
            if isVisible {
                speedMenu
                    .padding(.top, 12)
                    .padding(.trailing, 16)
            }
        }
        .overlay(alignment: .bottom) {
            if isVisible {
                progressBar
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }
        }
        .allowsHitTesting(isVisible)
        .animation(AppSpring.control, value: isVisible)
    }

    /// Top/bottom vignettes — non-interactive; keeps controls legible without obscuring the frame.
    private var chromeGradients: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [Color.black.opacity(0.52), Color.black.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 112)
            .frame(maxWidth: .infinity, alignment: .top)

            LinearGradient(
                colors: [Color.black.opacity(0), Color.black.opacity(0.58)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 148)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .allowsHitTesting(false)
    }

    /// Compact speed capsule; options pop from the button (system `Menu`).
    private var speedMenu: some View {
        Menu {
            ForEach(VideoPlaybackSpeed.allCases, id: \.self) { option in
                Button {
                    Task { @MainActor in
                        controller.setRate(option.value)
                        onInteraction()
                    }
                } label: {
                    HStack {
                        Text(option.shortLabel)
                        if abs(controller.rate - option.value) < 0.01 {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Text(VideoPlaybackSpeed.shortLabel(for: controller.rate))
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.black.opacity(0.45)))
                .contentShape(Capsule())
                .frame(minWidth: 52, minHeight: 44)
        }
        .menuStyle(.button)
        .buttonStyle(PhotosPressableButtonStyle())
        .accessibilityLabel(L10n.videoSpeed)
        .accessibilityIdentifier("video.speedMenu")
    }

    private let muteControlWidth: CGFloat = 48
    private let transportSpacing: CGFloat = 12

    private var progressBar: some View {
        VStack(spacing: 6) {
            HStack(alignment: .center, spacing: transportSpacing) {
                muteButton
                Slider(
                    value: Binding(
                        get: { controller.duration > 0 ? controller.currentTime / controller.duration : 0 },
                        set: { fraction in
                            controller.seek(toFraction: fraction)
                            onInteraction()
                        }
                    ),
                    in: 0...1
                )
                .tint(.white)
                .accessibilityIdentifier("video.scrubber")
            }

            HStack {
                Text(formatTime(controller.currentTime))
                Spacer()
                Text(formatTime(controller.duration))
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.white.opacity(0.85))
            // Align timestamps with the slider track, not under the mute button.
            .padding(.leading, muteControlWidth + transportSpacing)
        }
        .padding(.leading, 4)
    }

    /// Photos places mute beside the scrubber; respects settings default on load,
    /// then per-video toggle until the page is dismissed.
    private var muteButton: some View {
        Button {
            HapticFeedback.lightImpact()
            controller.toggleMute()
            onInteraction()
        } label: {
            Image(systemName: controller.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: muteControlWidth, height: muteControlWidth)
                .contentShape(Rectangle())
        }
        .buttonStyle(PhotosPressableButtonStyle())
        .accessibilityLabel(controller.isMuted ? L10n.videoAudioOn : L10n.videoAudioOff)
        .accessibilityIdentifier(controller.isMuted ? "video.unmute" : "video.mute")
    }

    private func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds.rounded())
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        } else {
            return String(format: "%d:%02d", m, s)
        }
    }
}

enum VideoPlaybackSpeed: CaseIterable {
    case half
    case normal
    case oneAndHalf
    case double

    var value: Float {
        switch self {
        case .half: return 0.5
        case .normal: return 1.0
        case .oneAndHalf: return 1.5
        case .double: return 2.0
        }
    }

    /// Compact label shown in the speed capsule and menu (e.g. `x1.0`).
    var shortLabel: String {
        Self.shortLabel(for: value)
    }

    static func shortLabel(for rate: Float) -> String {
        if abs(rate - 0.5) < 0.01 { return "x0.5" }
        if abs(rate - 1.0) < 0.01 { return "x1.0" }
        if abs(rate - 1.5) < 0.01 { return "x1.5" }
        if abs(rate - 2.0) < 0.01 { return "x2.0" }
        return String(format: "x%.1f", rate)
    }
}

// MARK: - Screen capture protection

extension VideoPlayerController: ScreenCapturePlaybackClient {
    func suspendPlaybackForScreenCapture() -> ScreenCapturePlaybackSnapshot? {
        guard hasLoadedItem else { return nil }
        let snapshot = ScreenCapturePlaybackSnapshot(
            wasPlaying: isPlaying && !hasFinishedPlaying,
            volume: player.volume,
            wasMuted: isMuted
        )
        player.pause()
        player.volume = 0
        player.isMuted = true
        isPlaying = false
        return snapshot
    }

    func restorePlaybackAfterScreenCapture(_ snapshot: ScreenCapturePlaybackSnapshot) {
        guard hasLoadedItem else { return }
        player.volume = snapshot.volume
        setMute(snapshot.wasMuted)
        if snapshot.wasPlaying {
            play()
        }
    }
}
