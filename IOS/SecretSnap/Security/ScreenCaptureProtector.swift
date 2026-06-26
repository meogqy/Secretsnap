import AVFoundation
import SwiftUI
import UIKit

// MARK: - Snapshots

struct ScreenCapturePlaybackSnapshot: Sendable {
    var wasPlaying: Bool
    var volume: Float
    var wasMuted: Bool
}

struct ScreenCaptureCaptureSnapshot: Sendable {
    var wasCapturing: Bool
    var category: AVAudioSession.Category
    var mode: AVAudioSession.Mode
    var options: AVAudioSession.CategoryOptions
}

// MARK: - Client protocols

@MainActor
protocol ScreenCapturePlaybackClient: AnyObject {
    func suspendPlaybackForScreenCapture() -> ScreenCapturePlaybackSnapshot?
    func restorePlaybackAfterScreenCapture(_ snapshot: ScreenCapturePlaybackSnapshot)
}

@MainActor
protocol ScreenCaptureCaptureClient: AnyObject {
    func suspendCaptureForScreenCapture() -> ScreenCaptureCaptureSnapshot?
    func restoreCaptureAfterScreenCapture(_ snapshot: ScreenCaptureCaptureSnapshot)
}

// MARK: - Protector

/// Mutes in-app audio output and suspends microphone capture while iOS screen
/// recording / mirroring is active (`UIScreen.isCaptured`).
@MainActor
final class ScreenCaptureProtector: ObservableObject {
    static let shared = ScreenCaptureProtector()

    @Published private(set) var isScreenCaptured = UIScreen.main.isCaptured
    @Published private(set) var showAudioMutedNotice = false

    private var protectsSensitiveContent = false
    private var playbackClients: [ObjectIdentifier: ScreenCapturePlaybackClient] = [:]
    private var captureClients: [ObjectIdentifier: ScreenCaptureCaptureClient] = [:]
    private var playbackSnapshots: [ObjectIdentifier: ScreenCapturePlaybackSnapshot] = [:]
    private var captureSnapshots: [ObjectIdentifier: ScreenCaptureCaptureSnapshot] = [:]
    private var captureObserver: NSObjectProtocol?

    private init() {
        captureObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleCaptureStateChanged()
            }
        }
        handleCaptureStateChanged()
    }

    func setSensitiveContentProtected(_ enabled: Bool) {
        protectsSensitiveContent = enabled
        if enabled {
            handleCaptureStateChanged()
        } else {
            releaseSuppression(force: true)
        }
    }

    func registerPlayback(_ client: ScreenCapturePlaybackClient) {
        let id = ObjectIdentifier(client)
        playbackClients[id] = client
        if protectsSensitiveContent, isScreenCaptured, playbackSnapshots[id] == nil {
            if let snapshot = client.suspendPlaybackForScreenCapture() {
                playbackSnapshots[id] = snapshot
            }
        }
    }

    func unregisterPlayback(_ client: ScreenCapturePlaybackClient) {
        let id = ObjectIdentifier(client)
        playbackClients.removeValue(forKey: id)
        playbackSnapshots.removeValue(forKey: id)
    }

    func registerCapture(_ client: ScreenCaptureCaptureClient) {
        let id = ObjectIdentifier(client)
        captureClients[id] = client
        if protectsSensitiveContent, isScreenCaptured, captureSnapshots[id] == nil {
            if let snapshot = client.suspendCaptureForScreenCapture() {
                captureSnapshots[id] = snapshot
            }
        }
    }

    func unregisterCapture(_ client: ScreenCaptureCaptureClient) {
        let id = ObjectIdentifier(client)
        captureClients.removeValue(forKey: id)
        captureSnapshots.removeValue(forKey: id)
    }

    private func handleCaptureStateChanged() {
        isScreenCaptured = UIScreen.main.isCaptured
        guard protectsSensitiveContent else {
            showAudioMutedNotice = false
            return
        }

        if isScreenCaptured {
            applySuppression()
        } else {
            releaseSuppression(force: false)
        }
    }

    private func applySuppression() {
        for (id, client) in playbackClients where playbackSnapshots[id] == nil {
            if let snapshot = client.suspendPlaybackForScreenCapture() {
                playbackSnapshots[id] = snapshot
            }
        }

        for (id, client) in captureClients where captureSnapshots[id] == nil {
            if let snapshot = client.suspendCaptureForScreenCapture() {
                captureSnapshots[id] = snapshot
            }
        }

        showAudioMutedNotice = true
    }

    private func releaseSuppression(force: Bool) {
        guard force || !isScreenCaptured else { return }

        for (id, snapshot) in playbackSnapshots {
            playbackClients[id]?.restorePlaybackAfterScreenCapture(snapshot)
        }
        playbackSnapshots.removeAll()

        for (id, snapshot) in captureSnapshots {
            captureClients[id]?.restoreCaptureAfterScreenCapture(snapshot)
        }
        captureSnapshots.removeAll()

        showAudioMutedNotice = false
    }
}

// MARK: - Privacy banner

struct ScreenCapturePrivacyBanner: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "record.circle")
                .font(.body.weight(.semibold))
                .foregroundStyle(.red)
                .accessibilityHidden(true)

            Text(L10n.screenCaptureAudioMutedNotice)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .overlay(alignment: .bottom) {
            Divider()
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("screenCapture.audioMutedBanner")
    }
}

extension View {
    func screenCapturePrivacyBanner() -> some View {
        modifier(ScreenCapturePrivacyBannerModifier())
    }
}

private struct ScreenCapturePrivacyBannerModifier: ViewModifier {
    @ObservedObject private var protector = ScreenCaptureProtector.shared

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if protector.showAudioMutedNotice {
                    ScreenCapturePrivacyBanner()
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(1000)
                }
            }
            .animation(AppSpring.control, value: protector.showAudioMutedNotice)
    }
}
