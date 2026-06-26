import UIKit

enum LeakAttemptKind: Equatable {
    case screenshot
    case screenRecording
}

/// Locks the vault when the user takes a screenshot or starts screen recording
/// while viewing sensitive content. Always active in the main vault — not user-configurable.
@MainActor
final class LeakAttemptLockMonitor {
    static let shared = LeakAttemptLockMonitor()

    private var onLock: ((LeakAttemptKind) -> Void)?
    private var screenshotObserver: NSObjectProtocol?
    private var captureObserver: NSObjectProtocol?
    private var wasScreenCaptured = UIScreen.main.isCaptured

    private init() {}

    func start(onLock: @escaping (LeakAttemptKind) -> Void) {
        guard !UITestLaunchSupport.isEnabled else { return }
        stop()

        self.onLock = onLock
        wasScreenCaptured = UIScreen.main.isCaptured

        if wasScreenCaptured {
            onLock(.screenRecording)
        }

        screenshotObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.onLock?(.screenshot)
            }
        }

        captureObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleCaptureStateChanged()
            }
        }
    }

    func stop() {
        if let screenshotObserver {
            NotificationCenter.default.removeObserver(screenshotObserver)
        }
        if let captureObserver {
            NotificationCenter.default.removeObserver(captureObserver)
        }
        screenshotObserver = nil
        captureObserver = nil
        onLock = nil
    }

    private func handleCaptureStateChanged() {
        let captured = UIScreen.main.isCaptured
        defer { wasScreenCaptured = captured }
        guard captured, !wasScreenCaptured else { return }
        onLock?(.screenRecording)
    }
}
