import SwiftUI
import UIKit

/// Silent Archive design tokens — semantic layers for Light / Dark with WCAG-friendly contrast.
enum VaultPalette {
    // MARK: Brand — Archive Indigo

    static let primary = Color(red: 0.31, green: 0.36, blue: 1.0) // #4F5DFF
    static let primaryMuted = Color(red: 0.91, green: 0.92, blue: 1.0) // #E8EAFF
    static let primaryDeep = Color(red: 0.165, green: 0.20, blue: 0.50) // #2A3380
    static let primaryDarkMode = Color(red: 0.545, green: 0.58, blue: 1.0) // #8B94FF

    // MARK: Legacy surface constants (prefer scheme-aware helpers below)

    static let surfaceBackground = Color(red: 0.957, green: 0.949, blue: 0.933) // #F4F2EE
    static let surfaceElevated = Color.white // #FFFFFF
    static let surfaceOverlay = Color(red: 0.925, green: 0.914, blue: 0.890) // #ECE9E3
    static let surfaceBackgroundDark = Color(red: 0.11, green: 0.11, blue: 0.118) // #1C1C1E
    static let surfaceElevatedDark = Color(red: 0.173, green: 0.173, blue: 0.180) // #2C2C2E
    static let surfaceSecondaryDark = Color(red: 0.227, green: 0.227, blue: 0.235) // #3A3A3C

    // MARK: Accent

    static let warning = Color(red: 0.769, green: 0.478, blue: 0.102) // #C47A1A
    static let destructive = Color(red: 0.706, green: 0.137, blue: 0.235) // #B4233C
    static let success = Color(red: 0.122, green: 0.478, blue: 0.333) // #1F7A55

    // MARK: Legacy border

    static let cardBorder = Color(red: 0.847, green: 0.831, blue: 0.800) // #D8D4CC

    // MARK: Semantic palette — use these in UI

    /// App canvas behind grouped content (Settings scroll, tab shell).
    static func backgroundPrimary(for scheme: ColorScheme) -> Color {
        scheme == .dark ? surfaceBackgroundDark : surfaceBackground
    }

    /// Nested / higher elevation surfaces (chips, inset panels).
    static func backgroundSecondary(for scheme: ColorScheme) -> Color {
        scheme == .dark ? surfaceSecondaryDark : surfaceOverlay
    }

    /// Cards, tiles, dialogs — must track `colorScheme` so `.primary` text stays legible.
    static func surfaceCard(for scheme: ColorScheme) -> Color {
        scheme == .dark ? surfaceElevatedDark : surfaceElevated
    }

    static func textPrimary(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.98, green: 0.98, blue: 0.99)
            : Color(red: 0.09, green: 0.09, blue: 0.10)
    }

    /// Secondary labels — tuned for ≥4.5:1 on `surfaceCard` in each mode.
    static func textSecondary(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.72, green: 0.72, blue: 0.74)
            : Color(red: 0.38, green: 0.38, blue: 0.40)
    }

    static func textTertiary(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.58, green: 0.58, blue: 0.62)
            : Color(red: 0.52, green: 0.50, blue: 0.48)
    }

    static func borderSubtle(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.10) : cardBorder
    }

    static func accentPrimary(for scheme: ColorScheme) -> Color {
        scheme == .dark ? primaryDarkMode : primaryDeep
    }

    static func sectionHeader(for scheme: ColorScheme) -> Color {
        scheme == .dark ? primaryDarkMode : primaryDeep
    }

    static func tintedPanelFill(for scheme: ColorScheme, lightOpacity: Double = 0.12) -> Color {
        primary.opacity(scheme == .dark ? min(lightOpacity * 1.75, 0.28) : lightOpacity)
    }

    static func surfaceBackground(for scheme: ColorScheme) -> Color {
        backgroundPrimary(for: scheme)
    }

    static func cardShadowOpacity(for scheme: ColorScheme) -> Double {
        scheme == .dark ? 0.28 : 0.08
    }

    static func cardShadowRadius(for scheme: ColorScheme) -> CGFloat {
        scheme == .dark ? 4 : 8
    }

    static var primaryUIColor: UIColor {
        UIColor(red: 0.31, green: 0.36, blue: 1.0, alpha: 1)
    }
}
