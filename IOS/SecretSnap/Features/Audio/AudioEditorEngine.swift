import AVFoundation
import Foundation

// MARK: - Session phase

enum AudioSessionPhase: Equatable, Sendable {
    case idle
    case recording
    case editing
    case replacing
}

// MARK: - Session coordinator (state machine)

@MainActor
final class AudioSessionCoordinator: ObservableObject {
    @Published private(set) var phase: AudioSessionPhase = .idle
    @Published private(set) var trimStart: TimeInterval = 0
    @Published private(set) var trimEnd: TimeInterval = 0
    @Published private(set) var replaceRangeStart: TimeInterval = 0
    @Published private(set) var replaceRangeEnd: TimeInterval = 0

    private let engine = AudioCompositionEngine()

    func beginEditing(duration: TimeInterval) {
        phase = .editing
        let total = max(0, duration)
        trimStart = 0
        trimEnd = total
    }

    func beginReplacing() {
        guard phase == .editing else { return }
        replaceRangeStart = trimStart
        replaceRangeEnd = trimEnd
        phase = .replacing
    }

    func cancelReplacing() {
        guard phase == .replacing else { return }
        phase = .editing
    }

    func finishReplacing() {
        guard phase == .replacing else { return }
        phase = .editing
    }

    func reset() {
        phase = .idle
        trimStart = 0
        trimEnd = 0
    }

    func setTrimStart(_ value: TimeInterval, duration: TimeInterval) {
        let total = max(0, duration)
        let gap = min(0.05, max(0, trimEnd))
        trimStart = min(max(0, value), max(0, trimEnd - gap))
        trimEnd = min(max(trimStart, trimEnd), total)
    }

    func setTrimEnd(_ value: TimeInterval, duration: TimeInterval) {
        let total = max(0, duration)
        let gap = min(0.05, total)
        let minimumEnd = min(total, trimStart + gap)
        trimEnd = min(max(minimumEnd, value), total)
    }

    func restoreEditing(
        duration: TimeInterval,
        trimStart: TimeInterval,
        trimEnd: TimeInterval
    ) {
        phase = .editing
        self.trimStart = trimStart
        self.trimEnd = min(trimEnd, duration)
        replaceRangeStart = 0
        replaceRangeEnd = 0
    }

    /// Non-destructive trim export to a new temp file.
    func exportTrimmed(sourceURL: URL) async throws -> URL {
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("trim-\(UUID().uuidString).m4a")
        try await engine.exportTrim(
            sourceURL: sourceURL,
            timeRange: AudioTimeMath.alignedRange(
                start: AudioTimeMath.time(seconds: trimStart),
                duration: AudioTimeMath.time(seconds: trimEnd - trimStart)
            ),
            outputURL: output
        )
        return output
    }

    /// Insert a replacement clip over `[trimStart, trimEnd)` without mutating the source file.
    func exportWithReplacement(
        sourceURL: URL,
        replacementURL: URL
    ) async throws -> URL {
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("replace-\(UUID().uuidString).m4a")
        let rangeDuration = replaceRangeEnd - replaceRangeStart
        guard rangeDuration > 0.01 else { throw AudioCompositionEngine.CompositionError.invalidRange }
        try await engine.exportReplaceSegment(
            sourceURL: sourceURL,
            replacementURL: replacementURL,
            range: AudioTimeMath.alignedRange(
                start: AudioTimeMath.time(seconds: replaceRangeStart),
                duration: AudioTimeMath.time(seconds: rangeDuration)
            ),
            outputURL: output
        )
        return output
    }
}

// MARK: - Edit history (in-session undo)

struct AudioEditSnapshot: Sendable {
    let url: URL
    let duration: TimeInterval
    let waveform: [Float]
    let trimStart: TimeInterval
    let trimEnd: TimeInterval
}

@MainActor
final class AudioEditHistory {
    private var stack: [AudioEditSnapshot] = []
    private let limit: Int

    init(limit: Int = 12) {
        self.limit = limit
    }

    var canUndo: Bool { !stack.isEmpty }

    func push(_ snapshot: AudioEditSnapshot) {
        stack.append(snapshot)
        if stack.count > limit {
            stack.removeFirst(stack.count - limit)
        }
    }

    func pop() -> AudioEditSnapshot? {
        stack.popLast()
    }

    func clear() {
        stack.removeAll()
    }
}

// MARK: - Composition errors (shared)

extension AudioCompositionEngine {
    enum CompositionError: Error {
        case missingTrack
        case failed
        case invalidRange
    }
}

// MARK: - Non-destructive composition (background)

actor AudioCompositionEngine {
    func exportTrim(sourceURL: URL, timeRange: CMTimeRange, outputURL: URL) async throws {
        try await export(
            composition: try await makeTrimComposition(sourceURL: sourceURL, timeRange: timeRange),
            to: outputURL
        )
    }

    func exportReplaceSegment(
        sourceURL: URL,
        replacementURL: URL,
        range: CMTimeRange,
        outputURL: URL
    ) async throws {
        try await export(
            composition: try await makeReplaceComposition(
                sourceURL: sourceURL,
                replacementURL: replacementURL,
                range: range
            ),
            to: outputURL
        )
    }

    private func makeTrimComposition(sourceURL: URL, timeRange: CMTimeRange) async throws -> AVMutableComposition {
        let asset = AVURLAsset(url: sourceURL)
        guard let track = try await asset.loadTracks(withMediaType: .audio).first else {
            throw CompositionError.missingTrack
        }
        let composition = AVMutableComposition()
        guard let compositionTrack = composition.addMutableTrack(
            withMediaType: .audio,
            preferredTrackID: kCMPersistentTrackID_Invalid
        ) else {
            throw CompositionError.failed
        }
        try compositionTrack.insertTimeRange(timeRange, of: track, at: .zero)
        return composition
    }

    private func makeReplaceComposition(
        sourceURL: URL,
        replacementURL: URL,
        range: CMTimeRange
    ) async throws -> AVMutableComposition {
        let sourceAsset = AVURLAsset(url: sourceURL)
        let replacementAsset = AVURLAsset(url: replacementURL)
        guard let sourceTrack = try await sourceAsset.loadTracks(withMediaType: .audio).first,
              let replacementTrack = try await replacementAsset.loadTracks(withMediaType: .audio).first else {
            throw CompositionError.missingTrack
        }

        let composition = AVMutableComposition()
        guard let outputTrack = composition.addMutableTrack(
            withMediaType: .audio,
            preferredTrackID: kCMPersistentTrackID_Invalid
        ) else {
            throw CompositionError.failed
        }

        let sourceDuration = try await sourceAsset.load(.duration)
        let headRange = CMTimeRange(start: .zero, duration: range.start)
        if CMTimeGetSeconds(headRange.duration) > 0.001 {
            try outputTrack.insertTimeRange(headRange, of: sourceTrack, at: .zero)
        }

        let replacementDuration = try await replacementAsset.load(.duration)
        let insertAt = headRange.duration
        try outputTrack.insertTimeRange(
            CMTimeRange(start: .zero, duration: replacementDuration),
            of: replacementTrack,
            at: insertAt
        )

        let tailStart = CMTimeAdd(range.start, range.duration)
        let tailDuration = CMTimeSubtract(sourceDuration, tailStart)
        if CMTimeGetSeconds(tailDuration) > 0.001 {
            try outputTrack.insertTimeRange(
                CMTimeRange(start: tailStart, duration: tailDuration),
                of: sourceTrack,
                at: CMTimeAdd(insertAt, replacementDuration)
            )
        }

        return composition
    }

    private func export(composition: AVMutableComposition, to outputURL: URL) async throws {
        try? FileManager.default.removeItem(at: outputURL)
        guard let exportSession = AVAssetExportSession(
            asset: composition,
            presetName: AVAssetExportPresetAppleM4A
        ) else {
            throw CompositionError.failed
        }
        exportSession.outputURL = outputURL
        exportSession.outputFileType = .m4a
        try await AVAssetExportCompat.exportThrowing(exportSession)
    }
}
