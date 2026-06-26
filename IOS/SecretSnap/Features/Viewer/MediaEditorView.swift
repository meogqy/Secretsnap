import SwiftUI
import CoreImage
import AVFoundation
import AVKit
import UIKit

// MARK: - Sheet entry

struct MediaEditorSheet: View {
    let photo: PhotoItem
    var albumUUID: String? = nil
    let onSaved: () -> Void

    var body: some View {
        if photo.type.isVideo {
            VideoEditorView(photo: photo, albumUUID: albumUUID, onSaved: onSaved)
        } else if photo.type.isImage {
            PhotoEditorView(photo: photo, albumUUID: albumUUID, onSaved: onSaved)
        } else {
            Text(L10n.editUnsupported)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Photo tools (Photos.app order & naming)

private enum PhotoEditorTool: String, CaseIterable, Identifiable {
    case privacy
    case adjust
    case filter
    case crop
    case rotate

    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: return L10n.privacyMask
        case .adjust: return L10n.adjust
        case .filter: return L10n.filter
        case .crop: return L10n.crop
        case .rotate: return L10n.rotate
        }
    }

    var systemImage: String {
        switch self {
        case .privacy: return "square.grid.3x3.fill"
        case .adjust: return "dial.min"
        case .filter: return "camera.filters"
        case .crop: return "crop"
        case .rotate: return "rotate.right"
        }
    }
}

// MARK: - Photo editor

struct PhotoEditorView: View {
    let photo: PhotoItem
    var albumUUID: String? = nil
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var baseImage: UIImage?
    @State private var previewImage: UIImage?
    @State private var cropBaseImage: UIImage?
    @State private var editState = PhotoEditState()
    @State private var selectedTool: PhotoEditorTool = .adjust
    @State private var selectedAdjust: PhotoAdjustKind = .exposure
    @State private var filterThumbnails: [String: UIImage] = [:]
    @State private var undoStack: [PhotoEditState] = []
    @State private var redoStack: [PhotoEditState] = []
    @State private var isSaving = false
    @State private var showSaveOptions = false
    @State private var saveErrorMessage: String?
    @State private var showSaveError = false
    @State private var renderTask: Task<Void, Never>?
    @State private var undoSnapshotPending = false
    @State private var privacyMaskKind: PrivacyMaskKind = .mosaic

    private let photoRepo = PhotoRepository()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                previewArea
                toolPanel
                toolTabs
            }
            .background(Color(.systemBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { editorToolbar }
            .overlay {
                if isSaving {
                    EditorSavingOverlay(message: L10n.editSaving)
                }
            }
            .confirmationDialog(
                L10n.editSaveTitle,
                isPresented: $showSaveOptions,
                titleVisibility: .visible
            ) {
                Button(L10n.editOverwriteOriginal) {
                    Task { await performSave(mode: .overwriteOriginal) }
                }
                Button(L10n.editSaveAsNew) {
                    Task { await performSave(mode: .saveAsNewCopy) }
                }
                Button(L10n.cancel, role: .cancel) {}
            }
            .vaultInfoAlert(
                isPresented: $showSaveError,
                title: L10n.editSaveFailed,
                message: saveErrorMessage ?? L10n.editSaveFailed,
                onDismiss: { showSaveError = false }
            )
        }
        .task { await loadImage() }
        .onChange(of: editState) { old, new in
            if selectedTool == .privacy { return }
            if selectedTool == .crop && cropInteractionOnlyChanged(from: old, to: new) {
                return
            }
            scheduleRender()
        }
        .onChange(of: selectedTool) { _, tool in
            scheduleRender(includeCropBase: tool == .crop)
        }
        .onChange(of: editState.privacyStrokes.count) { _, _ in
            if selectedTool != .privacy { scheduleRender() }
        }
    }

    private var previewState: PhotoEditState {
        var state = editState
        if selectedTool == .privacy {
            state.privacyStrokes = []
        }
        return state
    }

    private func cropInteractionOnlyChanged(from old: PhotoEditState, to new: PhotoEditState) -> Bool {
        var oldCopy = old
        var newCopy = new
        oldCopy.crop.offsetX = 0
        oldCopy.crop.offsetY = 0
        oldCopy.crop.zoom = 1
        newCopy.crop.offsetX = 0
        newCopy.crop.offsetY = 0
        newCopy.crop.zoom = 1
        return oldCopy == newCopy && old.crop != new.crop
    }

    private var previewArea: some View {
        Group {
            if selectedTool == .crop, let cropBaseImage {
                CropInteractivePreview(image: cropBaseImage, crop: $editState.crop)
            } else if selectedTool == .privacy, let previewImage {
                ZStack {
                    Image(uiImage: previewImage)
                        .resizable()
                        .scaledToFit()
                    PrivacyMaskCanvas(
                        image: previewImage,
                        strokes: $editState.privacyStrokes,
                        maskKind: privacyMaskKind
                    )
                }
            } else if let previewImage {
                Image(uiImage: previewImage)
                    .resizable()
                    .scaledToFit()
            } else {
                ProgressView(L10n.loading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }

    @ToolbarContentBuilder
    private var editorToolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(L10n.cancel) { dismiss() }
        }
        ToolbarItem(placement: .principal) {
            HStack(spacing: 24) {
                Button { undo() } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .disabled(undoStack.isEmpty)
                Button { redo() } label: {
                    Image(systemName: "arrow.uturn.forward")
                }
                .disabled(redoStack.isEmpty)
            }
        }
        ToolbarItem(placement: .confirmationAction) {
            Button(L10n.complete) { showSaveOptions = true }
                .fontWeight(.semibold)
                .disabled(previewImage == nil || isSaving)
        }
    }

    @ViewBuilder
    private var toolPanel: some View {
        switch selectedTool {
        case .privacy: privacyPanel
        case .filter: filterPanel
        case .adjust: adjustPanel
        case .crop: cropPanel
        case .rotate: rotatePanel
        }
    }

    private var privacyPanel: some View {
        VStack(spacing: 10) {
            Picker("", selection: $privacyMaskKind) {
                ForEach(PrivacyMaskKind.allCases) { kind in
                    Text(kind.title).tag(kind)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)

            HStack {
                Text(L10n.privacyDrawHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(L10n.clear) {
                    pushUndo()
                    editState.privacyStrokes.removeAll()
                }
                .font(.caption)
                .disabled(editState.privacyStrokes.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 6)
        }
        .frame(height: 88)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private var filterPanel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(PhotoFilterPreset.all) { preset in
                    FilterThumbnailCell(
                        title: preset.title,
                        image: filterThumbnails[preset.id],
                        isSelected: editState.filterID == preset.id
                    ) {
                        pushUndo()
                        editState.filterID = preset.id
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .frame(height: 96)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private var adjustPanel: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(PhotoAdjustKind.allCases) { kind in
                        Button {
                            HapticFeedback.selectionChanged()
                            selectedAdjust = kind
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: kind.systemImage).font(.caption)
                                Text(kind.title).font(.caption2).lineLimit(1)
                            }
                            .frame(width: 56)
                            .padding(.vertical, 6)
                            .foregroundStyle(selectedAdjust == kind ? VaultPalette.primaryDeep : .secondary)
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
            .frame(height: 54)

            HStack {
                Text(selectedAdjust.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(formatAdjustValue(editState.adjustments[selectedAdjust]))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
                Button(L10n.revert) {
                    HapticFeedback.lightImpact()
                    pushUndo()
                    editState.adjustments[selectedAdjust] = 0
                }
                .font(.caption)
                .disabled(abs(editState.adjustments[selectedAdjust]) < 0.001)
            }
            .padding(.horizontal, 16)

            Slider(
                value: Binding(
                    get: { editState.adjustments[selectedAdjust] },
                    set: { newValue in
                        if abs(editState.adjustments[selectedAdjust] - newValue) > 0.001 {
                            pushUndoIfNeeded()
                            // Throttled tick on every cross-zero crossing or
                            // coarse drag — matches Photos editor's micro bumps.
                            HapticFeedback.lightImpact(throttled: true)
                            editState.adjustments[selectedAdjust] = newValue
                        }
                    }
                ),
                in: selectedAdjust.range
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
        .frame(height: 130)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private var cropPanel: some View {
        VStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(CropAspect.allCases) { aspect in
                        Button {
                            HapticFeedback.selectionChanged()
                            pushUndo()
                            editState.crop.aspect = aspect
                            editState.crop.offsetX = 0
                            editState.crop.offsetY = 0
                        } label: {
                            Text(aspect.title)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(editState.crop.aspect == aspect ? VaultPalette.primaryDeep : Color(.tertiarySystemGroupedBackground))
                                .foregroundStyle(editState.crop.aspect == aspect ? .white : .primary)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal, 12)
            }

            HStack {
                Image(systemName: "minus.magnifyingglass")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(
                    value: Binding(
                        get: { Double(editState.crop.zoom) },
                        set: { editState.crop.zoom = CGFloat($0) }
                    ),
                    in: 1...4
                )
                .onChange(of: editState.crop.zoom) { old, new in
                    if abs(old - new) > 0.01 { pushUndoIfNeeded() }
                }
                Image(systemName: "plus.magnifyingglass")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)

            HStack {
                Text(L10n.horizontal)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(
                    value: Binding(
                        get: { editState.crop.straightenDegrees },
                        set: { editState.crop.straightenDegrees = $0 }
                    ),
                    in: -45...45
                )
                .onChange(of: editState.crop.straightenDegrees) { old, new in
                    if abs(old - new) > 0.1 { pushUndoIfNeeded() }
                }
                Button(L10n.revert) {
                    HapticFeedback.lightImpact()
                    pushUndo()
                    editState.crop.reset()
                }
                .font(.caption)
                .disabled(editState.crop.isDefault)
            }
            Text(L10n.cropHint)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.bottom, 6)
        }
        .frame(height: 128)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private var rotatePanel: some View {
        HStack(spacing: 0) {
            rotateButton(title: L10n.rotateLeft, systemImage: "rotate.left") {
                HapticFeedback.mediumImpact()
                pushUndo()
                editState.quarterTurns = (editState.quarterTurns + 3) % 4
            }
            rotateButton(title: L10n.rotateRight, systemImage: "rotate.right") {
                HapticFeedback.mediumImpact()
                pushUndo()
                editState.quarterTurns = (editState.quarterTurns + 1) % 4
            }
            rotateButton(title: L10n.flip, systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right") {
                HapticFeedback.mediumImpact()
                pushUndo()
                editState.quarterTurns = (editState.quarterTurns + 2) % 4
            }
        }
        .frame(height: 72)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private func rotateButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: systemImage).font(.title2)
                Text(title).font(.caption)
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(.primary)
        }
    }

    private var toolTabs: some View {
        HStack(spacing: 0) {
            ForEach(PhotoEditorTool.allCases) { tool in
                Button { selectedTool = tool } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tool.systemImage).font(.title3)
                        Text(tool.title).font(.caption2)
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(selectedTool == tool ? VaultPalette.primaryDeep : .primary)
                }
            }
        }
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func scheduleRender(includeCropBase: Bool? = nil) {
        renderTask?.cancel()
        let needsCropBase = includeCropBase ?? (selectedTool == .crop)
        renderTask = Task {
            try? await Task.sleep(nanoseconds: 80_000_000)
            guard !Task.isCancelled else { return }
            await renderPreview(includeCropBase: needsCropBase)
        }
    }

    private func renderPreview(includeCropBase: Bool) async {
        guard let baseImage else { return }
        let state = previewState
        let image = baseImage

        let rendered = await Task.detached(priority: .utility) {
            PhotoEditEngine.render(source: image, state: state)
        }.value

        let cropBase: UIImage?
        if includeCropBase {
            cropBase = await Task.detached(priority: .utility) {
                PhotoEditEngine.render(source: image, state: state, includeCrop: false)
            }.value
        } else {
            cropBase = nil
        }

        await MainActor.run {
            if let rendered { previewImage = rendered }
            if let cropBase { cropBaseImage = cropBase }
        }
    }

    private func loadImage() async {
        guard let vmk = SessionRepository.shared.session?.vmk,
              let data = try? PhotoRepository().decryptedData(for: photo, vmk: vmk),
              let image = UIImage(data: data) else { return }

        let thumbs = await Task.detached(priority: .utility) {
            Self.buildFilterThumbnails(from: image)
        }.value

        await MainActor.run {
            baseImage = image
            previewImage = image
            cropBaseImage = image
            filterThumbnails = thumbs
        }
    }

    nonisolated private static func buildFilterThumbnails(from image: UIImage) -> [String: UIImage] {
        guard var ciSource = CIImage(image: image) else { return [:] }
        let extent = ciSource.extent
        let maxSide = max(extent.width, extent.height)
        if maxSide > 512 {
            let scale = 512 / maxSide
            ciSource = ciSource.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        }
        return FilterEngine.shared.buildThumbnails(from: ciSource)
    }

    private func pushUndoIfNeeded() {
        guard !undoSnapshotPending else { return }
        pushUndo()
        undoSnapshotPending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            undoSnapshotPending = false
        }
    }

    private func pushUndo() {
        undoStack.append(editState)
        redoStack.removeAll()
    }

    private func undo() {
        guard let previous = undoStack.popLast() else { return }
        redoStack.append(editState)
        editState = previous
    }

    private func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(editState)
        editState = next
    }

    private func formatAdjustValue(_ value: Double) -> String {
        let intVal = Int((value * 100).rounded())
        return intVal == 0 ? "0" : (intVal > 0 ? "+\(intVal)" : "\(intVal)")
    }

    private func performSave(mode: EditorSaveMode) async {
        guard let baseImage, let vmk = SessionRepository.shared.session?.vmk else { return }
        isSaving = true
        defer { isSaving = false }

        let state = editState
        let source = baseImage

        do {
            let final = await Task.detached(priority: .userInitiated) {
                PhotoEditEngine.render(source: source, state: state)
            }.value
            guard let output = final else { throw PhotoEditEngine.PhotoEditExportError.exportFailed }

            let data: Data
            if let jpeg = output.jpegData(compressionQuality: 0.92) {
                data = jpeg
            } else if let png = output.pngData() {
                data = png
            } else {
                throw PhotoEditEngine.PhotoEditExportError.exportFailed
            }

            let saved = try await photoRepo.persistEditedMedia(
                source: photo,
                data: data,
                vmk: vmk,
                modelContext: modelContext,
                mode: mode,
                linkToAlbumUUID: albumUUID
            )
            await GalleryThumbnailLoader.shared.invalidate(uuid: saved.uuid)
            if mode == .overwriteOriginal, saved.uuid == photo.uuid {
                await GalleryThumbnailLoader.shared.invalidate(uuid: photo.uuid)
            }
            onSaved()
            dismiss()
        } catch {
            saveErrorMessage = error.localizedDescription
            showSaveError = true
        }
    }
}

// MARK: - Video editor

private enum VideoEditorTool: String, CaseIterable, Identifiable {
    case trim
    case filter
    case rotate

    var id: String { rawValue }

    var title: String {
        switch self {
        case .trim: return L10n.trim
        case .filter: return L10n.filter
        case .rotate: return L10n.rotate
        }
    }

    var systemImage: String {
        switch self {
        case .trim: return "timeline.selection"
        case .filter: return "camera.filters"
        case .rotate: return "rotate.right"
        }
    }
}

struct VideoEditorView: View {
    let photo: PhotoItem
    var albumUUID: String? = nil
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var player: AVPlayer?
    @State private var videoAsset: AVURLAsset?
    @State private var assetURL: URL?
    @State private var duration: TimeInterval = 0
    @State private var trimStart: TimeInterval = 0
    @State private var trimEnd: TimeInterval = 0
    @State private var selectedTool: VideoEditorTool = .trim
    @State private var rotationQuarterTurns = 0
    @State private var filterID = PhotoFilterPreset.all[0].id
    @State private var filterThumbnails: [String: UIImage] = [:]
    @State private var isSaving = false
    @State private var showSaveOptions = false
    @State private var saveErrorMessage: String?
    @State private var showSaveError = false

    private let videoCompositor = VideoFilterCompositor()
    private let photoRepo = PhotoRepository()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Group {
                    if let player {
                        VideoPlayer(player: player)
                    } else {
                        ProgressView(L10n.loading)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)

                toolPanel
                toolTabs
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.complete) { showSaveOptions = true }
                        .fontWeight(.semibold)
                        .disabled(assetURL == nil || isSaving)
                }
            }
            .overlay {
                if isSaving {
                    EditorSavingOverlay(message: L10n.editSaving)
                }
            }
            .confirmationDialog(
                L10n.editSaveTitle,
                isPresented: $showSaveOptions,
                titleVisibility: .visible
            ) {
                Button(L10n.editOverwriteOriginal) {
                    Task { await performSave(mode: .overwriteOriginal) }
                }
                Button(L10n.editSaveAsNew) {
                    Task { await performSave(mode: .saveAsNewCopy) }
                }
                Button(L10n.cancel, role: .cancel) {}
            }
            .vaultInfoAlert(
                isPresented: $showSaveError,
                title: L10n.editSaveFailed,
                message: saveErrorMessage ?? L10n.editSaveFailed,
                onDismiss: { showSaveError = false }
            )
        }
        .onAppear {
            VideoPlaybackCoordinator.shared.beginEditorSession()
        }
        .task { await loadVideo() }
        .onChange(of: filterID) { _, _ in
            syncVideoComposition()
        }
        .onChange(of: rotationQuarterTurns) { _, _ in
            syncVideoComposition()
        }
        .onDisappear {
            player?.pause()
            VideoPlaybackCoordinator.shared.endEditorSession()
        }
    }

    @ViewBuilder
    private var toolPanel: some View {
        switch selectedTool {
        case .trim:
            if duration > 0 {
                VStack(spacing: 6) {
                    Text("\(formatTime(trimStart)) – \(formatTime(trimEnd))")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                    VideoTrimBar(start: $trimStart, end: $trimEnd, duration: duration)
                        .padding(.horizontal, 16)
                }
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground))
            }
        case .filter:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(PhotoFilterPreset.all) { preset in
                        FilterThumbnailCell(
                            title: preset.title,
                            image: filterThumbnails[preset.id],
                            isSelected: filterID == preset.id
                        ) {
                            filterID = preset.id
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .frame(height: 72)
            .background(Color(.secondarySystemGroupedBackground))
        case .rotate:
            HStack(spacing: 0) {
                videoRotateButton(title: L10n.rotateLeft, icon: "rotate.left") {
                    rotationQuarterTurns = (rotationQuarterTurns + 3) % 4
                }
                videoRotateButton(title: L10n.rotateRight, icon: "rotate.right") {
                    rotationQuarterTurns = (rotationQuarterTurns + 1) % 4
                }
            }
            .frame(height: 72)
            .background(Color(.secondarySystemGroupedBackground))
        }
    }

    private func videoRotateButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title2)
                Text(title).font(.caption)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var toolTabs: some View {
        HStack(spacing: 0) {
            ForEach(VideoEditorTool.allCases) { tool in
                Button { selectedTool = tool } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tool.systemImage).font(.title3)
                        Text(tool.title).font(.caption2)
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(selectedTool == tool ? VaultPalette.primaryDeep : .primary)
                }
            }
        }
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func loadVideo() async {
        guard let vmk = SessionRepository.shared.session?.vmk,
              let data = try? PhotoRepository().decryptedData(for: photo, vmk: vmk) else { return }
        let temp = FileManager.default.temporaryDirectory
            .appendingPathComponent("edit_\(photo.uuid).mp4")
        try? data.write(to: temp)
        let asset = AVURLAsset(url: temp)
        let dur = try? await asset.load(.duration)
        let seconds = dur.map { CMTimeGetSeconds($0) } ?? 0
        let thumbs = await Task.detached(priority: .utility) {
            Self.buildVideoFilterThumbnails(asset: asset)
        }.value
        await MainActor.run {
            assetURL = temp
            videoAsset = asset
            duration = seconds
            trimEnd = seconds
            filterThumbnails = thumbs

            let item = AVPlayerItem(asset: asset)
            videoCompositor.bind(
                parameters: currentFilterParameters,
                to: item,
                asset: asset
            )
            let newPlayer = AVPlayer(playerItem: item)
            player = newPlayer
            newPlayer.play()
        }
    }

    private var currentFilterParameters: FilterParameters {
        FilterParameters(filterID: filterID, rotationQuarterTurns: rotationQuarterTurns)
    }

    nonisolated private static func buildVideoFilterThumbnails(asset: AVURLAsset) -> [String: UIImage] {
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 512, height: 512)
        guard let cgImage = try? generator.copyCGImage(at: .zero, actualTime: nil) else { return [:] }
        let ciSource = CIImage(cgImage: cgImage)
        return FilterEngine.shared.buildThumbnails(from: ciSource)
    }

    /// Rebinds `AVPlayerItem.videoComposition` when filter or rotation changes.
    private func syncVideoComposition() {
        guard let videoAsset, let item = player?.currentItem else { return }
        let wasPlaying = player?.timeControlStatus == .playing
        let time = player?.currentTime() ?? .zero

        videoCompositor.bind(
            parameters: currentFilterParameters,
            to: item,
            asset: videoAsset
        )

        // Nudge AVPlayer to render subsequent frames with the new instruction.
        player?.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
        if wasPlaying {
            player?.play()
        }
    }

    private func performSave(mode: EditorSaveMode) async {
        guard let assetURL, let vmk = SessionRepository.shared.session?.vmk else { return }
        isSaving = true
        defer { isSaving = false }

        do {
            let outputURL = try await PhotoEditEngine.exportEditedVideo(
                assetURL: assetURL,
                trimStart: trimStart,
                trimEnd: trimEnd,
                filterID: filterID,
                rotationQuarterTurns: rotationQuarterTurns
            )
            defer { try? FileManager.default.removeItem(at: outputURL) }

            let data = try Data(contentsOf: outputURL)
            let saved = try await photoRepo.persistEditedMedia(
                source: photo,
                data: data,
                vmk: vmk,
                modelContext: modelContext,
                mode: mode,
                linkToAlbumUUID: albumUUID
            )
            await GalleryThumbnailLoader.shared.invalidate(uuid: saved.uuid)
            if mode == .overwriteOriginal, saved.uuid == photo.uuid {
                await GalleryThumbnailLoader.shared.invalidate(uuid: photo.uuid)
            }
            onSaved()
            dismiss()
        } catch {
            saveErrorMessage = error.localizedDescription
            showSaveError = true
        }
    }

    private func formatTime(_ t: TimeInterval) -> String {
        let total = max(0, Int(t))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

// MARK: - Shared UI

private struct FilterThumbnailCell: View {
    let title: String
    let image: UIImage?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Group {
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Color(.tertiarySystemGroupedBackground)
                            .overlay {
                                Image(systemName: "camera.filters")
                                    .foregroundStyle(.secondary)
                            }
                    }
                }
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(isSelected ? VaultPalette.primaryDeep : .clear, lineWidth: 2)
                }

                Text(title)
                    .font(.caption2)
                    .foregroundStyle(isSelected ? VaultPalette.primaryDeep : .secondary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct VideoTrimBar: View {
    @Binding var start: TimeInterval
    @Binding var end: TimeInterval
    let duration: TimeInterval

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let startX = CGFloat(start / max(duration, 0.01)) * width
            let endX = CGFloat(end / max(duration, 0.01)) * width

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color(.tertiarySystemGroupedBackground))
                    .frame(height: 8)

                Capsule()
                    .fill(VaultPalette.primaryDeep)
                    .frame(width: max(endX - startX, 4), height: 8)
                    .offset(x: startX)

                trimHandle(at: startX, height: height, width: width) { start = clamped($0) }
                trimHandle(at: endX, height: height, width: width) { end = clamped($0, minGap: start + 0.5) }
            }
        }
        .frame(height: 36)
    }

    private func trimHandle(at x: CGFloat, height: CGFloat, width: CGFloat, onChange: @escaping (TimeInterval) -> Void) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Color.white)
            .frame(width: 14, height: height - 4)
            .shadow(radius: 2)
            .offset(x: x - 7)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let fraction = min(max(value.location.x / width, 0), 1)
                        onChange(TimeInterval(fraction) * duration)
                    }
            )
    }

    private func clamped(_ value: TimeInterval, minGap: TimeInterval = 0) -> TimeInterval {
        min(max(value, minGap), duration)
    }
}
