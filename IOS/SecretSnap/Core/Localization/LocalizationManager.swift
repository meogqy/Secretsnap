import Foundation
import SwiftUI

// MARK: - Localization tiers

/// How user-visible copy is sourced in SecretSnap.
///
/// **Tier 1 — System native** (`systemNative`)
/// UI owned by iOS: share sheets, Files save picker, camera capture, document
/// import, biometric prompts, Photos permission dialogs. These surfaces localize
/// automatically from the OS. Do **not** pass custom button labels or re-wrap
/// system chrome in app strings.
///
/// **Tier 2 — App custom** (`appCustom`)
/// All SecretSnap SwiftUI/UIKit we author: alerts, sheets, onboarding, settings,
/// grids, dialogs. Must use `L10n` (backed by `Localizable.xcstrings`).
enum LocalizationTier {
    case systemNative
    case appCustom
}

// MARK: - LocalizationManager

/// Central localization utilities. UI code should prefer typed `L10n.*` accessors;
/// use this type for bundle/locale introspection and shared extension lookups.
enum LocalizationManager {

    /// BCP-47 codes shipped in `Localizable.xcstrings` (41 LTR locales — see iOS/languages.yml).
    static let supportedLocales: [String] = [
        "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi", "th",
        "hi", "bn", "pa", "mr", "ml", "ta", "te", "kn", "gu", "or",
        "pl", "nl", "cs", "hr", "ro", "sv", "sk", "sl", "uk", "el", "hu", "da", "fi", "nb", "ca",
        "tr", "ms", "id",
    ]

    /// Product policy: custom UI is authored LTR-only. Pin layout even when the
    /// system preferred language is RTL (e.g. user runs Arabic iOS with English app copy).
    static let layoutDirection: LayoutDirection = .leftToRight

    /// Bundle that ships `Localizable.xcstrings` for the main app target.
    static var appBundle: Bundle { Bundle(for: L10nProbeClass.self) }

    /// BCP-47 language code for the user's current locale (e.g. `en`, `zh-Hans`, `ja`).
    static var currentLanguageCode: String {
        let preferred = Locale.preferredLanguages.first ?? "en"
        return Locale(identifier: preferred).language.languageCode?.identifier ?? "en"
    }

    /// Resolve a catalog key in the main app bundle for the active locale.
    static func localized(_ key: String.LocalizationValue, comment: StaticString? = nil) -> String {
        LocalizationDebugMode.resolve(key, bundle: appBundle)
    }

    /// Resolve a catalog key for an explicit locale (tests, diagnostics).
    static func localized(
        _ key: String.LocalizationValue,
        locale: Locale,
        bundle: Bundle = appBundle
    ) -> String {
        LocalizationDebugMode.resolve(key, bundle: bundle, locale: locale)
    }

    /// APIs whose UI is localized by iOS — never add manual labels for these surfaces.
    static let systemNativeComponents: [String] = [
        "UIActivityViewController",
        "UIDocumentPickerViewController",
        "UIImagePickerController",
        "SwiftUI.fileImporter",
        "PHPhotoLibrary authorization dialogs",
        "LAContext biometric prompts",
        "RevenueCat system StoreKit sheets",
    ]
}
