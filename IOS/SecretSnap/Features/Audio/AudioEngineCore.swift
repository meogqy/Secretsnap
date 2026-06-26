import AVFoundation
import SwiftUI
import UIKit

// MARK: - CMTime precision

enum AudioTimeMath {
    static let preferredTimescale: CMTimeScale = 60_000

    static func time(seconds: Double) -> CMTime {
        CMTimeMakeWithSeconds(seconds, preferredTimescale: preferredTimescale)
    }

    static func seconds(from time: CMTime) -> Double {
        let s = CMTimeGetSeconds(time)
        return s.isFinite && s >= 0 ? s : 0
    }

    static func alignedRange(start: CMTime, duration: CMTime) -> CMTimeRange {
        CMTimeRange(start: start, duration: duration)
    }
}

// MARK: - Streaming peak buffer (record + live meter)

struct AudioWaveformBuffer: Sendable {
    private(set) var samples: [Float]
    private let capacity: Int

    init(capacity: Int = 120) {
        self.capacity = max(8, capacity)
        samples = Array(repeating: 0.08, count: self.capacity)
    }

    mutating func push(decibels: Float) {
        let normalized = max(0.08, min(1, (decibels + 50) / 50))
        if samples.count >= capacity {
            samples.removeFirst()
        }
        samples.append(normalized)
    }

    mutating func replace(with peaks: [Float]) {
        samples = peaks.isEmpty ? Array(repeating: 0.08, count: capacity) : peaks
    }
}

// MARK: - Offline peak extraction

enum AudioWaveformAnalyzer {
    static func placeholder(count: Int = 120) -> [Float] {
        Array(repeating: 0.08, count: count)
    }

    static func analyze(url: URL, sampleCount: Int = 120) async -> [Float] {
        await Task.detached(priority: .utility) {
            await analyzeSync(url: url, sampleCount: sampleCount)
        }.value
    }

    nonisolated private static func analyzeSync(url: URL, sampleCount: Int) async -> [Float] {
        let asset = AVURLAsset(url: url)
        guard let tracks = try? await asset.loadTracks(withMediaType: .audio),
              let track = tracks.first else {
            return Array(repeating: 0.08, count: sampleCount)
        }

        let reader: AVAssetReader
        do {
            reader = try AVAssetReader(asset: asset)
        } catch {
            return Array(repeating: 0.08, count: sampleCount)
        }

        let outputSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsNonInterleaved: false,
        ]
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: outputSettings)
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else {
            return Array(repeating: 0.08, count: sampleCount)
        }
        reader.add(output)
        guard reader.startReading() else {
            return Array(repeating: 0.08, count: sampleCount)
        }

        var chunkPeaks: [Float] = []
        while reader.status == .reading {
            guard let sampleBuffer = output.copyNextSampleBuffer(),
                  let block = CMSampleBufferGetDataBuffer(sampleBuffer) else { break }

            var length = 0
            var dataPointer: UnsafeMutablePointer<Int8>?
            let status = CMBlockBufferGetDataPointer(
                block,
                atOffset: 0,
                lengthAtOffsetOut: nil,
                totalLengthOut: &length,
                dataPointerOut: &dataPointer
            )
            guard status == kCMBlockBufferNoErr, let dataPointer, length >= MemoryLayout<Int16>.size else { continue }

            let frameCount = length / MemoryLayout<Int16>.size
            var peak: Float = 0
            dataPointer.withMemoryRebound(to: Int16.self, capacity: frameCount) { ptr in
                for index in 0..<frameCount {
                    peak = max(peak, abs(Float(ptr[index])) / Float(Int16.max))
                }
            }
            chunkPeaks.append(peak)
        }

        guard !chunkPeaks.isEmpty else {
            return Array(repeating: 0.08, count: sampleCount)
        }

        let window = max(1, chunkPeaks.count / sampleCount)
        var result: [Float] = []
        result.reserveCapacity(sampleCount)
        var index = 0
        while index < chunkPeaks.count {
            let end = min(chunkPeaks.count, index + window)
            let slice = chunkPeaks[index..<end]
            result.append(max(0.08, min(1, slice.max() ?? 0.08)))
            index += window
        }
        while result.count < sampleCount {
            result.append(result.last ?? 0.08)
        }
        return Array(result.prefix(sampleCount))
    }
}

// MARK: - CADisplayLink driver (MainActor, 60–120 Hz)

@MainActor
final class AudioDisplayLinkDriver: NSObject {
    var onTick: (() -> Void)?

    private var displayLink: CADisplayLink?

    func start() {
        guard displayLink == nil else { return }
        let link = CADisplayLink(target: self, selector: #selector(step(_:)))
        if #available(iOS 15.0, *) {
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        }
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func step(_ link: CADisplayLink) {
        onTick?()
    }
}

// MARK: - Waveform view (playback + record + edit seek)

struct AudioWaveformView: View {
    let samples: [Float]
    var progress: Double = 0
    var selectionStart: Double?
    var selectionEnd: Double?
    var interactive: Bool = false
    var accentColor: Color = VaultPalette.primary
    var onSeek: ((Double) -> Void)?

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                drawWaveform(context: &context, size: size)
                if progress > 0 {
                    drawProgress(context: &context, size: size)
                }
                drawSelection(context: &context, size: size)
            }
            .contentShape(Rectangle())
            .gesture(interactive ? seekGesture(in: geometry.size) : nil)
        }
    }

    private func drawWaveform(context: inout GraphicsContext, size: CGSize, progressLimit: Double? = nil) {
        guard !samples.isEmpty else { return }
        let barWidth = max(2, (size.width - CGFloat(samples.count - 1) * 2) / CGFloat(samples.count))
        let spacing: CGFloat = 2
        let limit = progressLimit.map { min(1, max(0, $0)) }

        for (index, level) in samples.enumerated() {
            if let limit {
                let fraction = Double(index + 1) / Double(samples.count)
                if fraction > limit { continue }
            }
            let x = CGFloat(index) * (barWidth + spacing)
            let height = max(4, CGFloat(level) * size.height)
            let rect = CGRect(
                x: x,
                y: (size.height - height) / 2,
                width: barWidth,
                height: height
            )
            context.fill(
                Path(roundedRect: rect, cornerRadius: barWidth / 2),
                with: .color(accentColor.opacity(limit == nil ? 0.55 : 0.95))
            )
        }
    }

    private func drawProgress(context: inout GraphicsContext, size: CGSize) {
        guard progress > 0 else { return }
        drawWaveform(context: &context, size: size, progressLimit: progress)
    }

    private func drawSelection(context: inout GraphicsContext, size: CGSize) {
        guard let selectionStart, let selectionEnd else { return }
        let start = min(selectionStart, selectionEnd)
        let end = max(selectionStart, selectionEnd)
        let rect = CGRect(
            x: size.width * start,
            y: 0,
            width: size.width * (end - start),
            height: size.height
        )
        context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(accentColor.opacity(0.18)))
    }

    private func seekGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let fraction = min(1, max(0, value.location.x / max(1, size.width)))
                onSeek?(fraction)
            }
    }
}

// MARK: - Editable selection waveform (Voice Memos–style handles)

struct AudioSelectionWaveformView: View {
    let samples: [Float]
    var progress: Double = 0
    var selectionStart: Double
    var selectionEnd: Double
    var duration: TimeInterval
    var accentColor: Color = VaultPalette.primary
    var minimumGap: TimeInterval = 0.05
    var fineAdjustStep: TimeInterval = 0.1
    var onSeek: ((Double) -> Void)?
    var onSelectionStartChange: ((TimeInterval) -> Void)?
    var onSelectionEndChange: ((TimeInterval) -> Void)?

    private enum ActiveHandle {
        case start
        case end
    }

    @State private var activeHandle: ActiveHandle?
    @State private var lastHapticStep: Int = -1

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            ZStack {
                AudioWaveformView(
                    samples: samples,
                    progress: progress,
                    selectionStart: nil,
                    selectionEnd: nil,
                    interactive: false,
                    accentColor: accentColor
                )

                selectionDimmingOverlay(in: size)

                playheadLine(in: size)

                selectionHandle(isStart: true)
                    .position(
                        x: size.width * clamped(selectionStart),
                        y: size.height / 2
                    )
                    .gesture(handleGesture(.start, size: size))
                    .simultaneousGesture(doubleTapNudge(.start, delta: -fineAdjustStep))
                    .simultaneousGesture(longPressNudge(.start, delta: fineAdjustStep))

                selectionHandle(isStart: false)
                    .position(
                        x: size.width * clamped(selectionEnd),
                        y: size.height / 2
                    )
                    .gesture(handleGesture(.end, size: size))
                    .simultaneousGesture(doubleTapNudge(.end, delta: fineAdjustStep))
                    .simultaneousGesture(longPressNudge(.end, delta: -fineAdjustStep))
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .contentShape(Rectangle())
            .gesture(scrubGesture(size: size))
        }
    }

    @ViewBuilder
    private func selectionDimmingOverlay(in size: CGSize) -> some View {
        let startX = size.width * clamped(selectionStart)
        let endX = size.width * clamped(selectionEnd)
        let selectionWidth = max(0, endX - startX)

        ZStack(alignment: .topLeading) {
            if startX > 0 {
                Rectangle()
                    .fill(Color.black.opacity(0.44))
                    .frame(width: startX, height: size.height)
            }

            if endX < size.width {
                Rectangle()
                    .fill(Color.black.opacity(0.44))
                    .frame(width: size.width - endX, height: size.height)
                    .offset(x: endX)
            }

            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(accentColor.opacity(0.75), lineWidth: 1.5)
                .frame(width: selectionWidth, height: size.height)
                .offset(x: startX)
        }
        .allowsHitTesting(false)
        .animation(AppSpring.control, value: selectionStart)
        .animation(AppSpring.control, value: selectionEnd)
    }

    private func playheadLine(in size: CGSize) -> some View {
        Rectangle()
            .fill(accentColor.opacity(0.9))
            .frame(width: 2, height: size.height)
            .position(x: size.width * clamped(progress), y: size.height / 2)
            .allowsHitTesting(false)
    }

    private func selectionHandle(isStart: Bool) -> some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(accentColor)
            .frame(width: 4, height: 72)
            .shadow(color: accentColor.opacity(0.35), radius: 3, y: 1)
            .scaleEffect(activeHandle == (isStart ? .start : .end) ? 1.08 : 1)
            .animation(.spring(response: 0.24, dampingFraction: 0.72), value: activeHandle)
            .padding(.horizontal, 14)
            .contentShape(Rectangle())
            .accessibilityLabel(isStart ? L10n.audioTrimStart : L10n.audioTrimEnd)
            .accessibilityHint(L10n.audioHandleFineAdjustHint)
            .accessibilityAddTraits(.isButton)
    }

    private func doubleTapNudge(_ handle: ActiveHandle, delta: TimeInterval) -> some Gesture {
        TapGesture(count: 2).onEnded {
            applyNudge(handle: handle, delta: delta)
        }
    }

    private func longPressNudge(_ handle: ActiveHandle, delta: TimeInterval) -> some Gesture {
        LongPressGesture(minimumDuration: 0.35).onEnded { _ in
            applyNudge(handle: handle, delta: delta)
        }
    }

    private func applyNudge(handle: ActiveHandle, delta: TimeInterval) {
        switch handle {
        case .start:
            let next = selectionStart * duration + delta
            onSelectionStartChange?(next)
        case .end:
            let next = selectionEnd * duration + delta
            onSelectionEndChange?(next)
        }
        HapticFeedback.lightImpact()
    }

    private func handleGesture(_ handle: ActiveHandle, size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                activeHandle = handle
                let fraction = clamped(value.location.x / max(1, size.width))
                let time = fraction * max(duration, 0.001)
                switch handle {
                case .start:
                    onSelectionStartChange?(time)
                case .end:
                    onSelectionEndChange?(time)
                }
                emitSelectionHaptic(for: time)
            }
            .onEnded { _ in
                activeHandle = nil
                lastHapticStep = -1
                HapticFeedback.lightImpact()
            }
    }

    private func scrubGesture(size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard activeHandle == nil else { return }
                let fraction = clamped(value.location.x / max(1, size.width))
                let startX = size.width * clamped(selectionStart)
                let endX = size.width * clamped(selectionEnd)
                guard abs(value.location.x - startX) > 22, abs(value.location.x - endX) > 22 else { return }
                onSeek?(fraction)
            }
    }

    private func emitSelectionHaptic(for time: TimeInterval) {
        let step = Int((time / max(minimumGap, 0.001)).rounded())
        guard step != lastHapticStep else { return }
        lastHapticStep = step
        HapticFeedback.selectionChanged()
    }

    private func clamped(_ fraction: Double) -> Double {
        min(1, max(0, fraction))
    }
}

// MARK: - Native-style record control (shared capture + editor)

struct NativeAudioRecordButton: View {
    let isRecording: Bool
    var ringColor: Color = .white
    var fillColor: Color = .red
    let action: () -> Void

    private enum Metrics {
        static let controlSize: CGFloat = 76
        static let ringWidth: CGFloat = 4
        static let idleInner: CGFloat = 62
        static let recordingInner: CGFloat = 28
        static let recordingCorner: CGFloat = 6
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .strokeBorder(ringColor, lineWidth: Metrics.ringWidth)
                    .frame(width: Metrics.controlSize, height: Metrics.controlSize)

                RoundedRectangle(
                    cornerRadius: isRecording ? Metrics.recordingCorner : Metrics.idleInner / 2,
                    style: .continuous
                )
                .fill(fillColor)
                .frame(
                    width: isRecording ? Metrics.recordingInner : Metrics.idleInner,
                    height: isRecording ? Metrics.recordingInner : Metrics.idleInner
                )
                .animation(.spring(response: 0.28, dampingFraction: 0.72), value: isRecording)
            }
            .frame(width: Metrics.controlSize, height: Metrics.controlSize)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isRecording ? L10n.recordingInProgress : L10n.recordingTapStart)
        .accessibilityIdentifier("capture.audio.record")
    }
}

// MARK: - Vault I/O (decrypt on MainActor, write + analyze off-thread)

@MainActor
enum AudioVaultLoader {
    struct PreparedAudio: Sendable {
        let url: URL
        let duration: TimeInterval
        let waveform: [Float]
    }

    private static var playbackCache: [String: PreparedAudio] = [:]

    static func store(_ prepared: PreparedAudio, for photoUUID: String) {
        playbackCache[photoUUID] = prepared
    }

    static func cached(for photoUUID: String) -> PreparedAudio? {
        playbackCache[photoUUID]
    }

    static func invalidate(for photoUUID: String) {
        playbackCache.removeValue(forKey: photoUUID)
    }

    /// Decrypts vault audio once, writes a temp file, and reads duration.
    /// Waveform analysis is optional — skip it for instant editor open.
    static func preparePlayback(
        for photo: PhotoItem,
        vmk: Data,
        analyzeWaveform: Bool = true
    ) async throws -> PreparedAudio {
        if let cached = playbackCache[photo.uuid] {
            if analyzeWaveform || !cached.waveform.allSatisfy({ $0 == 0.08 }) {
                return cached
            }
        }

        let data = try PhotoRepository().decryptedData(for: photo, vmk: vmk)
        let ext = photo.fileName.split(separator: ".").last.map(String.init) ?? "m4a"
        let temp = FileManager.default.temporaryDirectory
            .appendingPathComponent(photo.uuid)
            .appendingPathExtension(ext)

        try await Task.detached(priority: .userInitiated) {
            try data.write(to: temp, options: .atomic)
        }.value

        let asset = AVURLAsset(url: temp)
        let durationCM = try await asset.load(.duration)
        let duration = AudioTimeMath.seconds(from: durationCM)
        let waveform: [Float]
        if analyzeWaveform {
            waveform = await AudioWaveformAnalyzer.analyze(url: temp)
        } else {
            waveform = AudioWaveformAnalyzer.placeholder()
        }

        let prepared = PreparedAudio(url: temp, duration: duration, waveform: waveform)
        playbackCache[photo.uuid] = prepared
        return prepared
    }

    /// Prefer viewer cache; otherwise open quickly with a flat waveform placeholder.
    static func prepareForEditor(
        for photo: PhotoItem,
        vmk: Data,
        prefetched: PreparedAudio?
    ) async throws -> PreparedAudio {
        if let prefetched { return prefetched }
        if let cached = playbackCache[photo.uuid] { return cached }
        return try await preparePlayback(for: photo, vmk: vmk, analyzeWaveform: false)
    }

    static func refineWaveform(for prepared: PreparedAudio) async -> PreparedAudio {
        let waveform = await AudioWaveformAnalyzer.analyze(url: prepared.url)
        let refined = PreparedAudio(url: prepared.url, duration: prepared.duration, waveform: waveform)
        return refined
    }

    static func inspect(url: URL) async throws -> PreparedAudio {
        let asset = AVURLAsset(url: url)
        let durationCM = try await asset.load(.duration)
        let duration = AudioTimeMath.seconds(from: durationCM)
        let waveform = await AudioWaveformAnalyzer.analyze(url: url)
        return PreparedAudio(url: url, duration: duration, waveform: waveform)
    }
}

extension Notification.Name {
    /// Posted before presenting the audio editor so the viewer pauses its AVPlayer.
    static let audioViewerPausePlayback = Notification.Name("SecretSnap.audioViewerPausePlayback")
}
