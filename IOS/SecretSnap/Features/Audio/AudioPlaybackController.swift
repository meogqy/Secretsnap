import AVFoundation
import SwiftUI

// MARK: - AVPlayer playback (CMTime-accurate progress)

@MainActor
final class AudioPlaybackController: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var waveformSamples: [Float] = []
    @Published private(set) var isLoaded = false

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var segmentEndTime: TimeInterval?

    func load(prepared: AudioVaultLoader.PreparedAudio) {
        attachPlayer(url: prepared.url, duration: prepared.duration, waveform: prepared.waveform)
    }

    func load(url: URL, duration: TimeInterval, waveform: [Float] = []) {
        attachPlayer(url: url, duration: duration, waveform: waveform)
    }

    func play() {
        guard let player else { return }
        segmentEndTime = nil
        if currentTime >= duration - 0.05, duration > 0 {
            seek(to: 0)
        }
        player.play()
        isPlaying = true
    }

    func pause() {
        player?.pause()
        isPlaying = false
        segmentEndTime = nil
    }

    func togglePlay() {
        isPlaying ? pause() : play()
    }

    /// Plays `[start, end)` and stops precisely at `end`.
    func playRange(from start: TimeInterval, to end: TimeInterval) {
        guard let player, end > start + 0.02 else { return }
        segmentEndTime = end
        let startTime = AudioTimeMath.time(seconds: start)
        player.seek(to: startTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] finished in
            Task { @MainActor in
                guard finished, let self else { return }
                self.currentTime = start
                self.player?.play()
                self.isPlaying = true
            }
        }
    }

    func seek(to seconds: TimeInterval) {
        guard let player else { return }
        let clamped = min(max(0, seconds), duration)
        let time = AudioTimeMath.time(seconds: clamped)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = clamped
    }

    func seek(fraction: Double) {
        guard duration > 0 else { return }
        seek(to: fraction * duration)
    }

    func teardown() {
        ScreenCaptureProtector.shared.unregisterPlayback(self)
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        timeObserver = nil
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }
        endObserver = nil
        player?.pause()
        player = nil
        isPlaying = false
        isLoaded = false
        segmentEndTime = nil
    }

    private func attachPlayer(url: URL, duration: TimeInterval, waveform: [Float]) {
        teardown()
        waveformSamples = waveform
        self.duration = duration
        currentTime = 0

        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        self.player = player

        let interval = CMTime(value: 1, timescale: 60)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor in
                guard let self else { return }
                let seconds = AudioTimeMath.seconds(from: time)
                self.currentTime = seconds
                if let segmentEnd = self.segmentEndTime, seconds >= segmentEnd - 0.02 {
                    self.seek(to: segmentEnd)
                    self.pause()
                }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.isPlaying = false
                self.currentTime = self.duration
                self.segmentEndTime = nil
            }
        }

        configureAudioSession()
        isLoaded = true
        ScreenCaptureProtector.shared.registerPlayback(self)
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [])
            try session.setActive(true, options: [])
        } catch {
            AppLogger.warning("Audio playback session failed: \(error)", category: .general)
        }
    }
}

// MARK: - Screen capture protection

extension AudioPlaybackController: ScreenCapturePlaybackClient {
    func suspendPlaybackForScreenCapture() -> ScreenCapturePlaybackSnapshot? {
        guard isLoaded, player != nil else { return nil }
        let snapshot = ScreenCapturePlaybackSnapshot(
            wasPlaying: isPlaying,
            volume: player?.volume ?? 1,
            wasMuted: player?.isMuted ?? false
        )
        player?.pause()
        player?.volume = 0
        player?.isMuted = true
        isPlaying = false
        return snapshot
    }

    func restorePlaybackAfterScreenCapture(_ snapshot: ScreenCapturePlaybackSnapshot) {
        guard isLoaded, let player else { return }
        player.volume = snapshot.volume
        player.isMuted = snapshot.wasMuted
        if snapshot.wasPlaying {
            play()
        }
    }
}
