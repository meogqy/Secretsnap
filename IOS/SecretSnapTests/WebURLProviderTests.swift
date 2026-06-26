import XCTest
@testable import SecretSnap

final class WebURLProviderTests: XCTestCase {

    func testEnglishUsesRootPathWithoutLocalePrefix() {
        assertURL(
            page: .privacy,
            locale: "en",
            equals: "https://secretsnap.lubanlock.app/privacy/"
        )
        assertURL(
            page: .terms,
            locale: "en",
            equals: "https://secretsnap.lubanlock.app/terms/"
        )
    }

    func testSupportedLocalesUsePrefixedPaths() {
        let cases: [(WebURLProvider.Page, String, String)] = [
            (.privacy, "de", "https://secretsnap.lubanlock.app/de/privacy/"),
            (.terms, "fr", "https://secretsnap.lubanlock.app/fr/terms/"),
            (.privacy, "th", "https://secretsnap.lubanlock.app/th/privacy/"),
            (.support, "ja", "https://secretsnap.lubanlock.app/ja/support/"),
            (.privacy, "zh-Hans", "https://secretsnap.lubanlock.app/zh-Hans/privacy/"),
            (.terms, "zh-Hant", "https://secretsnap.lubanlock.app/zh-Hant/terms/"),
        ]

        for (page, locale, expected) in cases {
            assertURL(page: page, locale: locale, equals: expected)
        }
    }

    func testUnsupportedLocaleFallsBackToEnglishRoot() {
        assertURL(
            page: .privacy,
            locale: "ar",
            equals: "https://secretsnap.lubanlock.app/privacy/"
        )
        assertURL(
            page: .terms,
            locale: "xx-YY",
            equals: "https://secretsnap.lubanlock.app/terms/"
        )
    }

    func testChineseAliasesMapToWebsiteLocales() {
        XCTAssertEqual(WebURLProvider.normalizeLocaleCode("zh-CN"), "zh-Hans")
        XCTAssertEqual(WebURLProvider.normalizeLocaleCode("zh-TW"), "zh-Hant")
        XCTAssertEqual(WebURLProvider.normalizeLocaleCode("zh-Hans"), "zh-Hans")
    }

    func testResolveWebsiteLocalePrefersBundleLocalization() {
        let resolved = WebURLProvider.resolveWebsiteLocale(
            preferredLocalization: "de",
            fallbackLanguageCode: "en"
        )
        XCTAssertEqual(resolved, "de")
    }

    func testResolveWebsiteLocaleFallsBackWhenPreferredUnsupported() {
        let resolved = WebURLProvider.resolveWebsiteLocale(
            preferredLocalization: "ar",
            fallbackLanguageCode: "th"
        )
        XCTAssertEqual(resolved, "th")
    }

    func testResolveWebsiteLocaleDefaultsToEnglish() {
        let resolved = WebURLProvider.resolveWebsiteLocale(
            preferredLocalization: "ar",
            fallbackLanguageCode: "xx-YY"
        )
        XCTAssertEqual(resolved, "en")
    }

    func testPortugueseBrazilMapsToPortugueseWebsiteLocale() {
        assertURL(
            page: .privacy,
            locale: "pt-BR",
            equals: "https://secretsnap.lubanlock.app/pt/privacy/"
        )
    }

    // MARK: - Helpers

    private func assertURL(
        page: WebURLProvider.Page,
        locale: String,
        equals expected: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let url = WebURLProvider.url(for: page, localeCode: locale)
        XCTAssertEqual(url.absoluteString, expected, file: file, line: line)
    }
}
