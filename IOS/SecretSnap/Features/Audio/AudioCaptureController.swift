import AVFoundation
import SwiftUI

// MARK: - Capture controller (DisplayLink metering, async stop)

@MainActor
final class AudioCaptureController: ObservableObject {
    @Published private(set) var phase: AudioSessionPhase = .idle
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var waveform = AudioWaveformBuffer()

    private var recorder: AVAudioRecorder?
    private var outputURL: URL?
    private let displayLink = AudioDisplayLinkDriver()

    func start() throws {
        guard phase == .idle else { return }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetoothHFP])
        try session.setActive(true)

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("recording-\(UUID().uuidString).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
        ]
        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.isMeteringEnabled = true
        recorder.prepareToRecord()
        guard recorder.record() else {
            throw RecordingError.failedToStart
        }

        self.recorder = recorder
        outputURL = url
        phase = .recording
        elapsed = 0
        waveform = AudioWaveformBuffer()

        displayLink.onTick = { [weak self] in
            guard let self, let recorder = self.recorder, self.phase == .recording else { return }
            recorder.updateMeters()
            self.elapsed = recorder.currentTime
            self.waveform.push(decibels: recorder.averagePower(forChannel: 0))
        }
        displayLink.start()
        ScreenCaptureProtector.shared.registerCapture(self)
    }

    func stop() async throws -> URL {
        guard phase == .recording, let recorder else {
            throw RecordingError.failedToStart
        }

        ScreenCaptureProtector.shared.unregisterCapture(self)

        let duration = max(recorder.currentTime, elapsed)
        displayLink.stop()
        displayLink.onTick = nil
        recorder.stop()
        self.recorder = nil
        phase = .idle
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])

        guard let url = outputURL else {
            throw RecordingError.failedToStart
        }
        outputURL = nil

        guard duration > 0 else {
            try? FileManager.default.removeItem(at: url)
            throw RecordingError.empty
        }

        return url
    }

    func cancel() {
        ScreenCaptureProtector.shared.unregisterCapture(self)
        displayLink.stop()
        displayLink.onTick = nil
        recorder?.stop()
        recorder = nil
        phase = .idle
        elapsed = 0
        waveform = AudioWaveformBuffer()
        if let url = outputURL { try? FileManager.default.removeItem(at: url) }
        outputURL = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    enum RecordingError: LocalizedError {
        case failedToStart
        case empty

        var errorDescription: String? {
            switch self {
            case .failedToStart: return L10n.recordingFailed("")
            case .empty: return L10n.recordingTooShort
            }
        }
    }
}

// MARK: - Screen capture protection

extension AudioCaptureController: ScreenCaptureCaptureClient {
    func suspendCaptureForScreenCapture() -> ScreenCaptureCaptureSnapshot? {
        guard phase == .recording, recorder != nil else { return nil }

        let session = AVAudioSession.sharedInstance()
        let snapshot = ScreenCaptureCaptureSnapshot(
            wasCapturing: true,
            category: session.category,
            mode: session.mode,
            options: session.categoryOptions
        )

        recorder?.pause()
        displayLink.stop()

        try? session.setCategory(.playback, mode: .spokenAudio, options: [])
        return snapshot
    }

    func restoreCaptureAfterScreenCapture(_ snapshot: ScreenCaptureCaptureSnapshot) {
        guard snapshot.wasCapturing, phase == .recording, let recorder else { return }

        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(snapshot.category, mode: snapshot.mode, options: snapshot.options)
        try? session.setActive(true)

        guard recorder.record() else { return }

        displayLink.onTick = { [weak self] in
            guard let self, let recorder = self.recorder, self.phase == .recording else { return }
            recorder.updateMeters()
            self.elapsed = recorder.currentTime
            self.waveform.push(decibels: recorder.averagePower(forChannel: 0))
        }
        displayLink.start()
    }
}
