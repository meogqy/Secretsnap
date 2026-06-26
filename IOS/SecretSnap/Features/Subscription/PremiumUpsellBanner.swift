import SwiftUI

/// Compact upgrade prompt shown at the top of browse surfaces for non‑Pro users.
struct PremiumUpsellBanner: View {
    let onUpgrade: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.title3)
                .foregroundStyle(VaultPalette.accentPrimary(for: colorScheme))
                .accessibilityHidden(true)
                // Pulse the crown to draw attention to the upgrade nudge.
                .symbolEffect(.pulse, options: .repeating, value: colorScheme)

            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.lockStorefrontTitle)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                Text(L10n.lockStorefrontSubtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }

            Spacer(minLength: 8)

            Button {
                HapticFeedback.mediumImpact()
                onUpgrade()
            } label: {
                Text(L10n.lockStorefrontCTA)
            }
            .font(.caption.weight(.semibold))
            .buttonStyle(.borderedProminent)
            .tint(VaultPalette.primaryDeep)
            .accessibilityIdentifier("gallery.storefront.cta")
        }
        .padding(12)
        .background(VaultPalette.tintedPanelFill(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .accessibilityIdentifier("gallery.premium.banner")
    }
}
