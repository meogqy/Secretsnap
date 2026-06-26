import Foundation

/// Region-specific behavior that should not be duplicated per language fork.
enum RegionConfig {
    static var privacyURL: URL { WebURLProvider.url(for: .privacy) }
    static var termsURL: URL { WebURLProvider.url(for: .terms) }
    static var supportURL: URL { WebURLProvider.url(for: .support) }

    /// Display name can stay global; App Store localizes the product name per locale.
    static var appDisplayName: String { L10n.appName }

    /// Public App Store listing used by home-screen quick actions and marketing share flows.
    /// Set `AppStoreID` in Info.plist when the listing is live; falls back to the website.
    static var appStoreURL: URL {
        if let id = Bundle.main.object(forInfoDictionaryKey: "AppStoreID") as? String,
           !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           let url = URL(string: "https://apps.apple.com/app/id\(id)") {
            return url
        }
        return URL(string: "https://secretsnap.lubanlock.app")!
    }
}
