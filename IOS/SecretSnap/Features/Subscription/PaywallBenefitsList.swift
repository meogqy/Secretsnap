import SwiftUI

/// Pro feature bullets shown on the paywall, aligned with `PremiumFeatureGate`.
struct PaywallBenefitsList: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            PaywallBenefitRow(icon: "externaldrive.fill.badge.checkmark", text: L10n.paywallBenefitBackup)
            PaywallBenefitRow(icon: "theatermasks.fill", text: L10n.paywallBenefitDecoy)
            PaywallBenefitRow(icon: "camera.fill", text: L10n.paywallBenefitIntrusion)
            PaywallBenefitRow(icon: "iphone.gen3.radiowaves.left.and.right", text: L10n.paywallBenefitEmergency)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(VaultPalette.tintedPanelFill(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("paywall.benefits")
    }
}

private struct PaywallBenefitRow: View {
    let icon: String
    let text: String
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(VaultPalette.accentPrimary(for: colorScheme))
                .frame(width: 22, alignment: .center)
                .accessibilityHidden(true)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
