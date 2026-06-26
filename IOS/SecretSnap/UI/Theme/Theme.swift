import SwiftUI
import UIKit

struct VaultTheme {
    static func colorScheme(for mode: AppThemeMode) -> ColorScheme? {
        switch mode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

/// Brand wordmark — system typography only (Silent Archive).
struct BrandNameView: View {
    var useSemanticForeground = false

    var body: some View {
        Text(L10n.appName)
            .font(.system(size: 26, weight: .bold, design: .rounded))
            .foregroundStyle(useSemanticForeground ? Color(.label) : VaultPalette.primaryDeep)
    }
}

/// Backward-compatible alias while call sites migrate.
typealias AppNameView = BrandNameView
typealias AppTheme = VaultTheme

struct PrimaryButtonStyle: ButtonStyle {
    @ScaledMetric(relativeTo: .headline) private var vPad: CGFloat = 14
    @ScaledMetric(relativeTo: .headline) private var hPad: CGFloat = 20
    @Environment(\.isEnabled) private var isEnabled

    private let pressSpring: Animation = .spring(response: 0.22, dampingFraction: 0.72)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, hPad)
            .padding(.vertical, vPad)
            .background(VaultPalette.primaryDeep)
            .foregroundStyle(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(buttonOpacity(isPressed: configuration.isPressed, isEnabled: isEnabled))
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(pressSpring, value: configuration.isPressed)
            .contentShape(Rectangle())
    }

    private func buttonOpacity(isPressed: Bool, isEnabled: Bool) -> Double {
        if !isEnabled { return 0.45 }
        return isPressed ? 0.88 : 1
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @ScaledMetric(relativeTo: .headline) private var vPad: CGFloat = 14
    @ScaledMetric(relativeTo: .headline) private var hPad: CGFloat = 20
    @Environment(\.colorScheme) private var colorScheme

    private let pressSpring: Animation = .spring(response: 0.22, dampingFraction: 0.72)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, hPad)
            .padding(.vertical, vPad)
            .background(VaultPalette.backgroundSecondary(for: colorScheme))
            .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(VaultPalette.borderSubtle(for: colorScheme), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(configuration.isPressed ? 0.78 : 1)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(pressSpring, value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

struct PasswordField: View {
    let placeholder: String
    @Binding var text: String

    var body: some View {
        IconPasswordField(placeholder: placeholder, text: $text)
    }
}

struct ProcessSheet: View {
    let title: String
    let progress: Double
    let status: String
    let isFinished: Bool
    let onClose: () -> Void
    var onCancel: (() -> Void)? = nil

    var body: some View {
        Group {
            if isFinished {
                VaultDialogKit.successCard(
                    title: title,
                    message: status,
                    confirmTitle: L10n.close,
                    onConfirm: onClose
                )
            } else {
                VaultDialogKit.processingOverlay(
                    title: title,
                    subtitle: L10n.assetTaskPreparing,
                    progress: progress,
                    detail: status,
                    allowsCancel: onCancel != nil,
                    onCancel: onCancel
                )
            }
        }
        .padding()
    }
}

/// Elevated card surface with scheme-aware fill so semantic text colors remain readable.
struct VaultElevatedCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .background(
                VaultPalette.surfaceCard(for: colorScheme),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(VaultPalette.borderSubtle(for: colorScheme), lineWidth: 1)
            }
            .shadow(
                color: .black.opacity(VaultPalette.cardShadowOpacity(for: colorScheme)),
                radius: VaultPalette.cardShadowRadius(for: colorScheme),
                x: 0,
                y: colorScheme == .dark ? 1 : 2
            )
    }
}
