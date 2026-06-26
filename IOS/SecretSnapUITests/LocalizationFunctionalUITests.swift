import XCTest

/// Regression sweep across every shipped language.
///
/// Each `test…` case loops the full 11-language matrix, restarting the app per
/// language with `-AppleLanguages` set. We rely on `accessibilityIdentifier`
/// from the SwiftUI views (`setup.create`, `unlock.submit`, `tab.gallery`, …)
/// so the helpers stay language-agnostic.
///
/// Failures log the failing language in the issue, and a snapshot PNG is saved
/// to `DerivedData/Regression/L10nSnapshots/<lang>/<case>.png` for visual
/// inspection of truncation / overlap / font issues that don't fail a query.
final class LocalizationFunctionalUITests: XCTestCase {

    /// Must match `supportedLanguages` in `LocalizationCoverageTests`.
    private let languages = [
        "en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt", "it", "ru", "vi",
    ]

    override func setUp() {
        super.setUp()
        continueAfterFailure = true
    }

    private func snapshotDir() -> URL {
        // Walk up from the test bundle URL to locate the IOS project root, then
        // write snapshots into DerivedData/Regression/L10nSnapshots.
        var url = Bundle(for: Self.self).bundleURL
        for _ in 0..<10 {
            let candidate = url.appendingPathComponent("IOS/DerivedData/Regression/L10nSnapshots", isDirectory: true)
            if FileManager.default.fileExists(atPath: candidate.path) {
                try? FileManager.default.createDirectory(at: candidate, withIntermediateDirectories: true)
                return candidate
            }
            let next = url.deletingLastPathComponent()
            if next.path == url.path { break }
            url = next
        }
        let fallback = URL(fileURLWithPath: "/tmp/L10nSnapshots", isDirectory: true)
        try? FileManager.default.createDirectory(at: fallback, withIntermediateDirectories: true)
        return fallback
    }

    private func takeSnapshot(named name: String, lang: String, app: XCUIApplication) {
        let dir = snapshotDir().appendingPathComponent(lang, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let shot = app.screenshot()
        let png = shot.pngRepresentation
        let url = dir.appendingPathComponent("\(name).png")
        try? png.write(to: url)
    }

    // MARK: - Tests

    func testOnboardingPaywallSetupAndReachMainTabs() {
        for lang in languages {
            let app = UITestHelpers.launchApp(language: lang)
            UITestHelpers.completeOnboardingToSetup(app)
            UITestHelpers.createVault(app)
            UITestHelpers.waitForMainTabs(app)
            takeSnapshot(named: "01_onboarding_to_main", lang: lang, app: app)
            XCTAssertFalse(app.buttons["setup.create"].exists,
                "[\(lang)] setup.create should disappear after vault creation")
            XCTAssertFalse(app.secureTextFields["unlock.password"].exists,
                "[\(lang)] unlock.password should not be visible on main tabs")
            app.terminate()
        }
    }

    func testVaultSetupRelaunchUnlockReachMainTabs() {
        for lang in languages {
            var app = UITestHelpers.launchApp(language: lang)
            UITestHelpers.installVaultForUnlockTests(&app, language: lang)
            UITestHelpers.unlockVault(app)
            UITestHelpers.waitForMainTabs(app)
            takeSnapshot(named: "02_relaunch_unlock_main", lang: lang, app: app)
            XCTAssertFalse(app.secureTextFields["unlock.password"].exists,
                "[\(lang)] unlock.password should disappear after unlock")
            app.terminate()
        }
    }

    func testPremiumLaunchUnlockShowsGalleryNotStorefront() {
        for lang in languages {
            var app = UITestHelpers.launchApp(premium: true, language: lang)
            UITestHelpers.installVaultForUnlockTests(&app, language: lang)
            app.terminate()
            app = UITestHelpers.launchApp(reset: false, skipOnboarding: true,
                                          premium: true, language: lang)
            UITestHelpers.unlockVault(app)
            UITestHelpers.waitForMainTabs(app)
            UITestHelpers.openGalleryTab(app)
            takeSnapshot(named: "03_premium_gallery", lang: lang, app: app)
            // The paywall CTA must NOT show after premium unlock — but the label
            // text varies by language, so we assert the identifier is absent.
            XCTAssertFalse(app.buttons["paywall.close"].exists,
                "[\(lang)] paywall.close should not be visible for premium users on gallery")
            app.terminate()
        }
    }

    func testSettingsTabOpensAfterUnlock() {
        for lang in languages {
            var app = UITestHelpers.launchApp(premium: true, language: lang)
            UITestHelpers.installVaultForUnlockTests(&app, language: lang)
            app.terminate()
            app = UITestHelpers.launchApp(reset: false, skipOnboarding: true,
                                          premium: true, language: lang)
            UITestHelpers.unlockVault(app)
            UITestHelpers.waitForMainTabs(app)
            UITestHelpers.dismissBlockingSheets(app)
            // Prefer the custom bottom tab bar; fall back to legacy UITabBar for older builds.
            let settingsTab = app.buttons["root.tab.settings"]
            if settingsTab.waitForExistence(timeout: 5) {
                UITestHelpers.tap(settingsTab)
                XCTAssertTrue(settingsTab.isSelected,
                    "[\(lang)] settings tab did not become selected after tap")
            } else {
                let tabBar = app.tabBars.firstMatch
                XCTAssertTrue(tabBar.waitForExistence(timeout: 5),
                    "[\(lang)] tabBar missing on main screen")
                let legacySettings = tabBar.buttons.element(boundBy: 2)
                XCTAssertTrue(legacySettings.waitForExistence(timeout: 5),
                    "[\(lang)] third tab (settings) missing")
                UITestHelpers.tap(legacySettings)
                XCTAssertTrue(legacySettings.isSelected,
                    "[\(lang)] settings tab did not become selected after tap")
            }
            takeSnapshot(named: "04_settings_tab", lang: lang, app: app)
            app.terminate()
        }
    }

    func testWrongPasswordShowsErrorOnUnlock() {
        for lang in languages {
            var app = UITestHelpers.launchApp(language: lang)
            UITestHelpers.installVaultForUnlockTests(&app, language: lang)
            XCTAssertTrue(app.secureTextFields["unlock.password"].waitForExistence(timeout: 8),
                "[\(lang)] unlock.password field never appeared")
            UITestHelpers.type(into: app.secureTextFields["unlock.password"], text: "WrongPass99")
            UITestHelpers.tap(app.buttons["unlock.submit"])
            XCTAssertTrue(app.staticTexts["unlock.error"].waitForExistence(timeout: 8),
                "[\(lang)] unlock.error static text never appeared after wrong password")
            takeSnapshot(named: "05_wrong_password", lang: lang, app: app)
            app.terminate()
        }
    }

    func testTransferEntryPointInSelectionModeAllLanguages() {
        for lang in languages {
            var app = UITestHelpers.launchApp(seedVault: true, premium: true, seedVideo: true, language: lang)
            UITestHelpers.installVaultForUnlockTests(&app, language: lang)
            app.terminate()
            app = UITestHelpers.launchApp(reset: false, skipOnboarding: true,
                                          premium: true, language: lang)
            UITestHelpers.unlockVault(app)
            UITestHelpers.waitForMainTabs(app)
            UITestHelpers.dismissBlockingSheets(app)
            UITestHelpers.openGalleryTab(app)

            XCTAssertFalse(
                app.buttons["gallery.privateTransfer"].waitForExistence(timeout: 2),
                "[\(lang)] gallery.privateTransfer should not appear outside selection mode"
            )

            let select = app.buttons["gallery.select"]
            XCTAssertTrue(select.waitForExistence(timeout: 4), "[\(lang)] gallery.select missing")
            UITestHelpers.tap(select)

            XCTAssertTrue(
                app.buttons["gallery.privateTransfer"].waitForExistence(timeout: 4),
                "[\(lang)] gallery.privateTransfer should appear in selection mode"
            )
            takeSnapshot(named: "06_gallery_transfer_selection", lang: lang, app: app)
            app.terminate()
        }
    }
}