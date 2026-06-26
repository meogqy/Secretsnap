import SwiftUI

struct NewFeaturesSheet: View {
    let features: [(title: String, body: String, systemImage: String)]
    let onDismiss: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(WhatsNew.title)
                        .font(.title2.bold())
                        .padding(.top, 8)

                    ForEach(Array(featureRows.enumerated()), id: \.offset) { _, feature in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: feature.systemImage)
                                .font(.title2)
                                .foregroundStyle(VaultPalette.primary)
                                .frame(width: 36)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(feature.title).font(.headline)
                                Text(feature.body).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
                .padding(20)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.ok) {
                        HapticFeedback.lightImpact()
                        onDismiss()
                        dismiss()
                    }
                    .accessibilityIdentifier("whatsnew.dismiss")
                }
            }
            .navigationTitle(L10n.whatsNewNav)
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier("whatsnew.sheet")
            .refreshOnLocaleChange()
        }
    }

    /// Always resolve from `WhatsNew` so locale switches refresh in-place.
    private var featureRows: [(title: String, body: String, systemImage: String)] {
        _ = locale.identifier
        return WhatsNew.currentFeatures
    }
}

@MainActor
enum WhatsNew {
    /// Sheet headline — always reflects the shipped app version from the bundle.
    static var title: String {
        L10n.whatsNewTitle(AppConfig.marketingVersion)
    }

    static var shouldPresent: Bool {
        guard !AppConfig.latestFeatureReleaseID.isEmpty, !currentFeatures.isEmpty else {
            return false
        }
        return AppConfig.shared.lastShownFeatureVersion != AppConfig.latestFeatureReleaseID
    }

    static func markAsShown() {
        AppConfig.shared.lastShownFeatureVersion = AppConfig.latestFeatureReleaseID
    }

    /// Features for `latestFeatureReleaseID`. Update when bumping the release ID.
    static var currentFeatures: [(title: String, body: String, systemImage: String)] {
        [
            (L10n.whatsNewDecoyTitle, L10n.whatsNewDecoyBody, "theatermasks.fill"),
            (L10n.whatsNewPinchTitle, L10n.whatsNewPinchBody, "arrow.up.left.and.arrow.down.right"),
            (L10n.whatsNewSubscriptionTitle, L10n.whatsNewSubscriptionBody, "creditcard.fill"),
            (L10n.whatsNewEmergencyLockTitle, L10n.whatsNewEmergencyLockBody, "iphone.gen3.radiowaves.left.and.right"),
        ]
    }
}
