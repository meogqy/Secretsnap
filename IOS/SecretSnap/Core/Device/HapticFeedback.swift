import CoreHaptics
import UIKit

/// Centralized haptic feedback with MainActor isolation, generator reuse, and
/// defensive CoreHaptics lifecycle management (avoids -4805 / "Player was not running").
@MainActor
enum HapticFeedback {
    enum NotificationKind {
        case success
        case warning
        case error

        fileprivate var feedbackType: UINotificationFeedbackGenerator.FeedbackType {
            switch self {
            case .success: return .success
            case .warning: return .warning
            case .error: return .error
            }
        }
    }

    private static var impactGenerators: [UIImpactFeedbackGenerator.FeedbackStyle: UIImpactFeedbackGenerator] = [:]
    private static let notificationGenerator = UINotificationFeedbackGenerator()
    private static let coreEngine = CoreHapticsCoordinator()

    private static var lastThrottledLightImpact: CFAbsoluteTime = 0
    private static let throttledLightImpactMinInterval: CFAbsoluteTime = 0.04

    // MARK: - Public API

    static func lightImpact(throttled: Bool = false) {
        if throttled {
            playThrottledLightImpact()
        } else {
            playImpact(.light)
        }
    }

    static func mediumImpact() {
        playImpact(.medium)
    }

    /// Light tap when toggling a single grid item in selection mode.
    static func selectionChanged() {
        lightImpact()
    }

    /// Entering multi-select or bulk select/deselect.
    static func selectionModeChanged() {
        mediumImpact()
    }

    static func notification(_ kind: NotificationKind) {
        notificationGenerator.prepare()
        notificationGenerator.notificationOccurred(kind.feedbackType)
    }

    /// Prime the light impact generator before a burst of drag-select events.
    static func prepareLightImpact() {
        impactGenerator(for: .light).prepare()
        Task { await coreEngine.prepareEngine() }
    }

    // MARK: - UIFeedbackGenerator

    private static func playImpact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = impactGenerator(for: style)
        generator.prepare()
        generator.impactOccurred()
    }

    private static func impactGenerator(for style: UIImpactFeedbackGenerator.FeedbackStyle) -> UIImpactFeedbackGenerator {
        if let existing = impactGenerators[style] {
            return existing
        }
        let generator = UIImpactFeedbackGenerator(style: style)
        impactGenerators[style] = generator
        return generator
    }

    private static func playThrottledLightImpact() {
        let now = CFAbsoluteTimeGetCurrent()
        guard now - lastThrottledLightImpact >= throttledLightImpactMinInterval else { return }
        lastThrottledLightImpact = now

        if coreEngine.canPlayTransient {
            Task { await coreEngine.playLightTransient() }
        } else {
            playImpact(.light)
        }
    }
}

// MARK: - CoreHaptics lifecycle

@MainActor
private final class CoreHapticsCoordinator {
    private var engine: CHHapticEngine?
    private var isEngineRunning = false
    private var activePlayer: (any CHHapticPatternPlayer)?
    private var isPlayerRunning = false

    var canPlayTransient: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics && engine != nil
    }

    init() {
        configureEngine()
    }

    func prepareEngine() async {
        await ensureEngineRunning()
    }

    func playLightTransient() async {
        await ensureEngineRunning()
        guard isEngineRunning, let engine else { return }

        stopActivePlayerIfRunning()

        do {
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.45),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.35),
                ],
                relativeTime: 0
            )
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            activePlayer = player
            try player.start(atTime: CHHapticTimeImmediate)
            isPlayerRunning = true
        } catch {
            isPlayerRunning = false
            activePlayer = nil
        }
    }

    private func configureEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        do {
            let newEngine = try CHHapticEngine()
            newEngine.stoppedHandler = { [weak self] _ in
                Task { @MainActor in
                    self?.handleEngineStopped()
                }
            }
            newEngine.resetHandler = { [weak self] in
                Task { @MainActor in
                    self?.handleEngineReset()
                }
            }
            engine = newEngine
        } catch {
            engine = nil
            isEngineRunning = false
            isPlayerRunning = false
            activePlayer = nil
        }
    }

    private func ensureEngineRunning() async {
        guard let engine else { return }
        guard !isEngineRunning else { return }

        do {
            try await engine.start()
            isEngineRunning = true
        } catch {
            isEngineRunning = false
        }
    }

    private func stopActivePlayerIfRunning() {
        guard isPlayerRunning, let player = activePlayer else { return }

        do {
            try player.stop(atTime: CHHapticTimeImmediate)
        } catch {
            // Player already finished or engine stopped — safe to clear state.
        }
        isPlayerRunning = false
        activePlayer = nil
    }

    private func handleEngineStopped() {
        isEngineRunning = false
        isPlayerRunning = false
        activePlayer = nil
    }

    private func handleEngineReset() {
        isEngineRunning = false
        isPlayerRunning = false
        activePlayer = nil
        configureEngine()
        Task { await ensureEngineRunning() }
    }
}
