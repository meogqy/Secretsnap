import Foundation

/// Builds localized URLs for the SecretSnap marketing / legal static site.
///
/// English uses the root path (`/privacy/`). Other supported locales use
/// `/{locale}/privacy/`, matching `website/secretsnap` folder structure.
enum WebURLProvider {

    enum Page: String, CaseIterable, Identifiable {
        case privacy
        case terms
        case support

        var id: String { rawValue }

        var pathSegment: String { rawValue }
    }

    static let host = "https://secretsnap.lubanlock.app"
    static let defaultLocale = "en"

    /// Website locale folders — keep in sync with `website/secretsnap/scripts/locale_config.py`.
    static let websiteLocales: Set<String> = Set(LocalizationManager.supportedLocales)

    // MARK: - Public API

    /// URL for `page` using the active app localization (re-resolved on each call).
    static func url(for page: Page) -> URL {
        url(for: page, localeCode: currentWebsiteLocaleCode())
    }

    /// URL for `page` and an explicit BCP-47 / website locale code (unit-test entry point).
    static func url(for page: Page, localeCode: String) -> URL {
        let locale = normalizeLocaleCode(localeCode)
        let path = path(for: page, locale: locale)
        guard let url = URL(string: host + path) else {
            preconditionFailure("Invalid website URL: \(host)\(path)")
        }
        return url
    }

    /// Active website locale derived from the main bundle's preferred localizations.
    static func currentWebsiteLocaleCode(bundle: Bundle = .main) -> String {
        resolveWebsiteLocale(
            preferredLocalization: bundle.preferredLocalizations.first,
            fallbackLanguageCode: LocalizationManager.currentLanguageCode
        )
    }

    // MARK: - Resolution

    static func resolveWebsiteLocale(
        preferredLocalization: String?,
        fallbackLanguageCode: String
    ) -> String {
        for candidate in [preferredLocalization, fallbackLanguageCode].compactMap({ $0 }) {
            if let resolved = matchingWebsiteLocale(candidate) {
                return resolved
            }
        }
        return defaultLocale
    }

    /// Maps a BCP-47 code to a supported website locale, or `nil` when unsupported.
    static func matchingWebsiteLocale(_ code: String) -> String? {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if websiteLocales.contains(trimmed) {
            return trimmed
        }

        let lower = trimmed.lowercased()

        if lower == "zh-cn" || lower.hasPrefix("zh-hans") || lower.hasSuffix("-cn") || lower.hasSuffix("-sg") {
            return websiteLocales.contains("zh-Hans") ? "zh-Hans" : nil
        }
        if lower == "zh-tw" || lower == "zh-hk" || lower == "zh-mo"
            || lower.hasPrefix("zh-hant") || lower.hasSuffix("-tw") || lower.hasSuffix("-hk") || lower.hasSuffix("-mo") {
            return websiteLocales.contains("zh-Hant") ? "zh-Hant" : nil
        }

        let locale = Locale(identifier: trimmed)
        if let language = locale.language.languageCode?.identifier, websiteLocales.contains(language) {
            return language
        }

        if let base = trimmed.split(separator: "-").first.map(String.init), websiteLocales.contains(base) {
            return base
        }

        return nil
    }

    static func normalizeLocaleCode(_ code: String) -> String {
        matchingWebsiteLocale(code) ?? defaultLocale
    }

    static func path(for page: Page, locale: String) -> String {
        let segment = page.pathSegment
        if locale == defaultLocale {
            return "/\(segment)/"
        }
        return "/\(locale)/\(segment)/"
    }
}
