import SwiftUI

/// Trailing status for settings security rows — shield when enabled, muted off label otherwise.
struct SettingsFeatureStatus: View {
    @Environment(\.colorScheme) private var colorScheme
    let isOn: Bool

    var body: some View {
        if isOn {
            Image(systemName: "checkmark.shield.fill")
                .font(.subheadline)
                .foregroundStyle(VaultPalette.accentPrimary(for: colorScheme))
                .accessibilityLabel(L10n.on)
        } else {
            Text(L10n.off)
                .font(.subheadline)
                .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
        }
    }
}
