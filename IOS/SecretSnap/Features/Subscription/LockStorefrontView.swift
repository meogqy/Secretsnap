import SwiftUI

/// Full-screen premium gate when the vault is empty and the user is not subscribed.
struct LockStorefrontView: View {
    let onStartTrial: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var accentColor: Color { VaultPalette.accentPrimary(for: colorScheme) }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 32)

                ZStack {
                    Circle()
                        .fill(VaultPalette.tintedPanelFill(for: colorScheme, lightOpacity: 0.15))
                        .frame(width: 112, height: 112)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundStyle(accentColor)
                }

                VStack(spacing: 12) {
                    Text(L10n.lockStorefrontTitle)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(L10n.lockStorefrontSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 8)

                Button(L10n.lockStorefrontCTA, action: onStartTrial)
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(UserSubscriptionManager.shared.isLoading)
                    .accessibilityIdentifier("gallery.storefront.cta")

                Spacer(minLength: 40)
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .accessibilityIdentifier("gallery.locked")
    }
}
