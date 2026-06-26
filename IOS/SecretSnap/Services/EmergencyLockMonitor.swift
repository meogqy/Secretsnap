import CoreMotion
import Foundation

/// Detects when the device is placed face-down and triggers an immediate lock.
@MainActor
final class EmergencyLockMonitor {
    static let shared = EmergencyLockMonitor()

    private let motionManager = CMMotionManager()
    private var isLockedForCurrentFlip = false
    private var faceDownCandidateSince: Date?
    private var onLock: (() -> Void)?

    /// Screen-down, nearly flat on a surface (flip-to-lock gesture).
    /// Requires z ≈ +1 with small x/y so ~45° tilts do not trigger.
    private let faceDownGravityZ: Double = 0.94
    private let maxTiltComponent: Double = 0.18
    /// Must stay face-down for this long to ignore transient angles while flipping.
    private let holdDuration: TimeInterval = 0.35
    /// Reset flip latch when device is clearly not face-down anymore.
    private let releaseGravityZ: Double = 0.55

    private init() {}

    func start(onLock: @escaping () -> Void) {
        guard AppConfig.shared.securityEmergencyLockEnabled else { return }
        guard motionManager.isDeviceMotionAvailable else { return }
        stop()

        self.onLock = onLock
        isLockedForCurrentFlip = false
        faceDownCandidateSince = nil
        motionManager.deviceMotionUpdateInterval = 0.2
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let gravity = motion?.gravity else { return }
            self.evaluate(gravity: gravity)
        }
    }

    func stop() {
        motionManager.stopDeviceMotionUpdates()
        onLock = nil
        isLockedForCurrentFlip = false
        faceDownCandidateSince = nil
    }

    private func evaluate(gravity: CMAcceleration) {
        let isFlatFaceDown =
            gravity.z > faceDownGravityZ
            && abs(gravity.x) < maxTiltComponent
            && abs(gravity.y) < maxTiltComponent

        if isFlatFaceDown {
            if faceDownCandidateSince == nil {
                faceDownCandidateSince = Date()
            } else if !isLockedForCurrentFlip,
                      let since = faceDownCandidateSince,
                      Date().timeIntervalSince(since) >= holdDuration {
                isLockedForCurrentFlip = true
                onLock?()
            }
        } else {
            faceDownCandidateSince = nil
            if gravity.z < releaseGravityZ {
                isLockedForCurrentFlip = false
            }
        }
    }
}
