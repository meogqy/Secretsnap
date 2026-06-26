import SwiftUI

/// Non-destructive trim + replace editor for vault audio (Voice Memos–style).
struct AudioEditorSheet: View {
    let sourceURL: URL
    let duration: TimeInterval
    let waveformSamples: [Float]
    let onSave: (URL) -> Void

    private enum EditorTab: String, CaseIterable, Identifiable {
        case trim
        case replace

        var id: String { rawValue }

        var label: String {
            switch self {
            case .trim: return L10n.audioEditModeTrim
            case .replace: return L10n.audioEditModeReplace
            }
        }
    }

    @Environment(\.dismiss) private var dismiss
    @StateObject private var coordinator: AudioSessionCoordinator
    @StateObject private var capture = AudioCaptureController()
    @StateObject private var preview = AudioPlaybackController()

    @State private var workingURL: URL
    @State private var workingDuration: TimeInterval
    @State private var workingWaveform: [Float]
    @State private var isRefiningWaveform = false
    @State private var tab: EditorTab = .trim
    @State private var isExporting = false
    @State private var errorMessage: String?
    @State private var editHistory = AudioEditHistory()

    private enum TrimMetrics {
        static let minimumGap: TimeInterval = 0.05
    }

    init(
        sourceURL: URL,
        duration: TimeInterval,
        waveformSamples: [Float],
        onSave: @escaping (URL) -> Void
    ) {
        self.sourceURL = sourceURL
        self.duration = duration
        self.waveformSamples = waveformSamples
        self.onSave = onSave
        _workingURL = State(initialValue: sourceURL)
        _workingDuration = State(initialValue: duration)
        _workingWaveform = State(initialValue: waveformSamples)

        let session = AudioSessionCoordinator()
        session.beginEditing(duration: duration)
        _coordinator = StateObject(wrappedValue: session)
    }

    private var isEditingReady: Bool {
        workingDuration > TrimMetrics.minimumGap
    }

    private var startSliderRange: ClosedRange<TimeInterval> {
        let upper = max(0, coordinator.trimEnd - TrimMetrics.minimumGap)
        return 0...upper
    }

    private var endSliderRange: ClosedRange<TimeInterval> {
        let lower = min(workingDuration, coordinator.trimStart + TrimMetrics.minimumGap)
        let upper = max(workingDuration, lower)
        return lower...upper
    }

    private var isRecordingReplacement: Bool {
        tab == .replace && capture.phase == .recording
    }

    private var selectionStartFraction: Double? {
        guard workingDuration > 0 else { return nil }
        return coordinator.trimStart / workingDuration
    }

    private var selectionEndFraction: Double? {
        guard workingDuration > 0 else { return nil }
        return coordinator.trimEnd / workingDuration
    }

    private var waveformProgress: Double {
        guard workingDuration > 0, preview.isLoaded else { return 0 }
        return preview.currentTime / workingDuration
    }

    private var canPreviewSelection: Bool {
        coordinator.trimEnd - coordinator.trimStart >= TrimMetrics.minimumGap && preview.isLoaded
    }

    private var isFullSelection: Bool {
        coordinator.trimStart <= 0.01 && coordinator.trimEnd >= workingDuration - 0.01
    }

    private var selectionDuration: TimeInterval {
        max(0, coordinator.trimEnd - coordinator.trimStart)
    }

    private var hasPendingChanges: Bool {
        if editHistory.canUndo { return true }
        guard isEditingReady else { return false }
        return !isFullSelection
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                editorTabControl
                    .disabled(isRecordingReplacement || isExporting)

                Text(tab == .trim ? L10n.audioTrimHint : L10n.audioReplaceHint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                ZStack {
                    if isRecordingReplacement {
                        AudioWaveformView(
                            samples: capture.waveform.samples,
                            accentColor: VaultPalette.primary
                        )
                    } else {
                        AudioSelectionWaveformView(
                            samples: workingWaveform,
                            progress: waveformProgress,
                            selectionStart: selectionStartFraction ?? 0,
                            selectionEnd: selectionEndFraction ?? 1,
                            duration: workingDuration,
                            accentColor: VaultPalette.primary,
                            onSeek: { fraction in
                                preview.seek(fraction: fraction)
                            },
                            onSelectionStartChange: { time in
                                preview.pause()
                                coordinator.setTrimStart(time, duration: workingDuration)
                            },
                            onSelectionEndChange: { time in
                                preview.pause()
                                coordinator.setTrimEnd(time, duration: workingDuration)
                            }
                        )
                    }

                    if isRefiningWaveform {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(.ultraThinMaterial)
                        ProgressView()
                            .controlSize(.small)
                    }
                }
                .frame(height: 88)
                .padding(.horizontal, 24)
                .animation(AppSpring.control, value: isRecordingReplacement)
                .disabled(isExporting)

                if isEditingReady, !isRecordingReplacement {
                    selectionSummary
                }

                if isRecordingReplacement {
                    Text(formatTime(capture.elapsed))
                        .font(.title2.monospacedDigit().weight(.medium))
                } else {
                    previewTransport
                }

                rangeSliders
                    .padding(.horizontal, 24)
                    .disabled(isRecordingReplacement || isExporting)
                    .onChange(of: coordinator.trimStart) { _, _ in preview.pause() }
                    .onChange(of: coordinator.trimEnd) { _, _ in preview.pause() }

                Spacer(minLength: 8)

                if tab == .replace {
                    replaceControls
                }
            }
            .padding(.top, 16)
            .navigationTitle(L10n.edit)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: 16) {
                        Button(L10n.cancel) {
                            preview.teardown()
                            capture.cancel()
                            dismiss()
                        }
                        .disabled(isExporting)

                        if editHistory.canUndo {
                            Button(L10n.audioUndoEdit) {
                                undoLastEdit()
                            }
                            .disabled(isExporting || isRecordingReplacement)
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.save) { Task { await saveEdits() } }
                        .disabled(isExporting || isRecordingReplacement || !hasPendingChanges)
                }
            }
            .overlay {
                if isExporting {
                    ProgressView()
                        .padding(24)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .onAppear {
                coordinator.beginEditing(duration: workingDuration)
                reloadPreview()
                refineWaveformIfNeeded()
            }
            .onDisappear {
                preview.teardown()
            }
            .alert(L10n.error, isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button(L10n.ok) { errorMessage = nil }
            } message: {
                if let errorMessage { Text(errorMessage) }
            }
        }
    }

    private var editorTabControl: some View {
        HStack(spacing: 0) {
            ForEach(EditorTab.allCases) { item in
                Button {
                    guard tab != item else { return }
                    preview.pause()
                    withAnimation(AppSpring.control) {
                        tab = item
                    }
                    HapticFeedback.selectionChanged()
                } label: {
                    Text(item.label)
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .foregroundStyle(tab == item ? Color.primary : Color.secondary)
                        .background {
                            if tab == item {
                                Capsule(style: .continuous)
                                    .fill(Color(.secondarySystemGroupedBackground))
                                    .shadow(color: .black.opacity(0.06), radius: 2, y: 1)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(tab == item ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Color(.tertiarySystemFill), in: Capsule())
        .padding(.horizontal, 24)
    }

    private var selectionSummary: some View {
        HStack(spacing: 12) {
            Label(formatTime(coordinator.trimStart), systemImage: "arrow.right.to.line")
            Spacer()
            Text(L10n.audioSelectionDuration(formatTime(selectionDuration)))
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundStyle(VaultPalette.primary)
            Spacer()
            Label(formatTime(coordinator.trimEnd), systemImage: "arrow.left.to.line")
        }
        .font(.caption.monospacedDigit())
        .foregroundStyle(.secondary)
        .padding(.horizontal, 24)
        .accessibilityElement(children: .combine)
    }

    private var previewTransport: some View {
        HStack(spacing: 16) {
            Button {
                if preview.isPlaying {
                    preview.pause()
                    HapticFeedback.lightImpact()
                } else if canPreviewSelection && !isFullSelection {
                    preview.playRange(from: coordinator.trimStart, to: coordinator.trimEnd)
                    HapticFeedback.lightImpact()
                } else {
                    preview.play()
                    HapticFeedback.lightImpact()
                }
            } label: {
                Image(systemName: preview.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(VaultPalette.primary)
            }
            .accessibilityLabel(preview.isPlaying ? L10n.pause : L10n.play)

            VStack(alignment: .leading, spacing: 2) {
                Text(formatTime(preview.currentTime))
                    .font(.subheadline.monospacedDigit().weight(.semibold))
                Text(
                    canPreviewSelection && !isFullSelection
                        ? L10n.audioPreviewSelectionRange(
                            formatTime(coordinator.trimStart),
                            formatTime(coordinator.trimEnd)
                        )
                        : L10n.audioWaveformEditHint
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            }

            Spacer()
        }
        .padding(.horizontal, 24)
    }

    @ViewBuilder
    private var rangeSliders: some View {
        if isEditingReady {
            VStack(spacing: 16) {
                trimSlider(
                    title: tab == .replace ? L10n.audioReplaceStart : L10n.audioTrimStart,
                    value: coordinator.trimStart,
                    range: startSliderRange
                ) { coordinator.setTrimStart($0, duration: workingDuration) }

                trimSlider(
                    title: tab == .replace ? L10n.audioReplaceEnd : L10n.audioTrimEnd,
                    value: coordinator.trimEnd,
                    range: endSliderRange
                ) { coordinator.setTrimEnd($0, duration: workingDuration) }
            }
        } else {
            Text(L10n.audioReplaceRangeTooShort)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
    }

    @ViewBuilder
    private var replaceControls: some View {
        VStack(spacing: 12) {
            Text(L10n.audioReplaceRecordHint)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            NativeAudioRecordButton(
                isRecording: capture.phase == .recording,
                ringColor: VaultPalette.primary,
                fillColor: VaultPalette.primary
            ) {
                Task { await handleReplaceRecordTap() }
            }
            .disabled(isExporting)
            .padding(.bottom, 16)
        }
    }

    private func trimSlider(
        title: String,
        value: TimeInterval,
        range: ClosedRange<TimeInterval>,
        onChange: @escaping (TimeInterval) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption.weight(.semibold))
                Spacer()
                Text(formatTime(value))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Slider(
                value: Binding(
                    get: { value },
                    set: { onChange($0) }
                ),
                in: range
            )
            .tint(VaultPalette.primary)
        }
    }

    private func handleReplaceRecordTap() async {
        if capture.phase == .recording {
            HapticFeedback.lightImpact()
            preview.pause()
            isExporting = true
            defer { isExporting = false }
            do {
                let recordedURL = try await capture.stop()
                pushUndoSnapshot()
                let mergedURL = try await coordinator.exportWithReplacement(
                    sourceURL: workingURL,
                    replacementURL: recordedURL
                )
                try? FileManager.default.removeItem(at: recordedURL)
                try await applyWorkingCopy(from: mergedURL)
                coordinator.finishReplacing()
                reloadPreview()
                HapticFeedback.notification(.success)
            } catch {
                _ = editHistory.pop()
                coordinator.cancelReplacing()
                capture.cancel()
                HapticFeedback.notification(.error)
                errorMessage = error.localizedDescription
            }
        } else {
            guard coordinator.trimEnd - coordinator.trimStart >= 0.05 else {
                errorMessage = L10n.audioReplaceRangeTooShort
                return
            }
            preview.pause()
            HapticFeedback.mediumImpact()
            coordinator.beginReplacing()
            do {
                try capture.start()
            } catch {
                coordinator.cancelReplacing()
                HapticFeedback.notification(.warning)
                errorMessage = error.localizedDescription
            }
        }
    }

    private func pushUndoSnapshot() {
        editHistory.push(
            AudioEditSnapshot(
                url: workingURL,
                duration: workingDuration,
                waveform: workingWaveform,
                trimStart: coordinator.trimStart,
                trimEnd: coordinator.trimEnd
            )
        )
    }

    private func undoLastEdit() {
        guard let snapshot = editHistory.pop() else { return }
        preview.pause()
        workingURL = snapshot.url
        workingDuration = snapshot.duration
        workingWaveform = snapshot.waveform
        coordinator.restoreEditing(
            duration: snapshot.duration,
            trimStart: snapshot.trimStart,
            trimEnd: snapshot.trimEnd
        )
        reloadPreview()
        HapticFeedback.notification(.warning)
    }

    private func saveEdits() async {
        guard hasPendingChanges else { return }
        preview.pause()
        isExporting = true
        defer { isExporting = false }
        do {
            let output: URL
            if !isFullSelection {
                output = try await coordinator.exportTrimmed(sourceURL: workingURL)
            } else {
                output = workingURL
            }
            HapticFeedback.notification(.success)
            onSave(output)
            dismiss()
        } catch {
            HapticFeedback.notification(.error)
            errorMessage = error.localizedDescription
        }
    }

    private func reloadPreview() {
        preview.load(
            url: workingURL,
            duration: workingDuration,
            waveform: workingWaveform
        )
    }

    private func refineWaveformIfNeeded() {
        guard !isRefiningWaveform else { return }
        guard workingWaveform.allSatisfy({ $0 == 0.08 }) else { return }
        isRefiningWaveform = true
        Task {
            let refined = await AudioVaultLoader.refineWaveform(
                for: AudioVaultLoader.PreparedAudio(
                    url: workingURL,
                    duration: workingDuration,
                    waveform: workingWaveform
                )
            )
            await MainActor.run {
                workingWaveform = refined.waveform
                reloadPreview()
                isRefiningWaveform = false
            }
        }
    }

    @MainActor
    private func applyWorkingCopy(from url: URL) async throws {
        let inspected = try await AudioVaultLoader.inspect(url: url)
        workingURL = inspected.url
        workingDuration = inspected.duration
        workingWaveform = inspected.waveform
        coordinator.beginEditing(duration: workingDuration)
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
