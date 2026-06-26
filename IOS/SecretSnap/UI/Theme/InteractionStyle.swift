import SwiftUI

// MARK: - Native spring curves (Apple Photos / system baseline)

enum AppSpring {
    /// Page transitions, sheets, modals.
    static let presentation = Animation.spring(response: 0.42, dampingFraction: 0.86)
    /// Toolbar chrome, control visibility, small UI toggles.
    static let control = Animation.spring(response: 0.3, dampingFraction: 0.72)
    /// Selection checkmarks, tile scale, plan cards.
    static let selection = Animation.spring(response: 0.24, dampingFraction: 0.78)
    /// Button press scale.
    static let press = Animation.spring(response: 0.28, dampingFraction: 0.72)
    /// Browse grid touch-down (matches UICollectionView highlight spring).
    static let browseTouchDown = Animation.spring(response: 0.15, dampingFraction: 0.7)
}

// MARK: - Press feedback (scale + optional opacity)

private struct PressScaleModifier: ViewModifier {
    let isPressed: Bool
    var scale: CGFloat = 0.97
    var dimWhenPressed = true

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? scale : 1)
            .opacity(dimWhenPressed && isPressed ? 0.88 : 1)
            .animation(AppSpring.press, value: isPressed)
    }
}

extension View {
    func photosPressFeedback(isPressed: Bool, scale: CGFloat = 0.97, dimWhenPressed: Bool = true) -> some View {
        modifier(PressScaleModifier(isPressed: isPressed, scale: scale, dimWhenPressed: dimWhenPressed))
    }
}

/// Toolbar / list row buttons — scale on press (pair with `HapticFeedback` in actions).
struct PhotosPressableButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.97

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .photosPressFeedback(isPressed: configuration.isPressed, scale: scale)
    }
}

/// Circular FAB — slightly deeper scale for floating actions.
struct PhotosFABButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .photosPressFeedback(isPressed: configuration.isPressed, scale: 0.94, dimWhenPressed: false)
    }
}

/// Tap vs long-press on photo tiles (Photos-style mutual exclusion).
extension View {
    func photoBrowseGestures(
        onNavigate: @escaping () -> Void,
        onLongPress: @escaping () -> Void
    ) -> some View {
        gesture(
            TapGesture()
                .exclusively(before: LongPressGesture(minimumDuration: 0.4))
                .onEnded { value in
                    switch value {
                    case .first:
                        HapticFeedback.lightImpact()
                        onNavigate()
                    case .second:
                        onLongPress()
                    }
                }
        )
    }
}

/// Runs an action after a light impact (toolbar / bar items).
@MainActor
func withLightHaptic(_ action: @escaping () -> Void) -> () -> Void {
    {
        HapticFeedback.lightImpact()
        action()
    }
}

@MainActor
func withMediumHaptic(_ action: @escaping () -> Void) -> () -> Void {
    {
        HapticFeedback.mediumImpact()
        action()
    }
}
