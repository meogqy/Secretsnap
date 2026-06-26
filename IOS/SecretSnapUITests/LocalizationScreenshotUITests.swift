import XCTest
import Foundation

/// Captures core localized screens for all 12 shipped languages.
///
/// Run once (all languages):
/// ```bash
/// xcodebuild test \
///   -project IOS/SecretSnap.xcodeproj -scheme SecretSnap \
///   -destination 'platform=iOS Simulator,name=iPhone 17' \
///   -only-testing:SecretSnapUITests/LocalizationScreenshotUITests
/// ```
///
/// Output: `DerivedData/Regression/L10nScreenshots/<locale>/01_onboarding_01.png` (step_id filenames)
/// Override directory: `L10N_SCREENSHOT_DIR=/path/to/out`
final class LocalizationScreenshotUITests: XCTestCase {

    private var locales: [String] { LocalizationScreenshotStore.localesToRun() }

    override func setUp() {
        super.setUp()
        continueAfterFailure = true
    }


    // MARK: - Screenshot sweep

    /// ASO store listing: 5 onboarding slides → paywall → setup → gallery → settings → albums.
    /// Marketing frames per locale:
    ///   1-5. onboarding slides (`01_onboarding_01` … `05_onboarding_05`)
    ///   6.   paywall
    ///   7+.  setup, gallery, albums, settings (see `captureOnboardingAndSetup` / phase 2)
    func testCaptureASOStoreScreenshots() {
        for locale in locales {
            // Phase 1: fresh install → onboarding → paywall (free trial surface)
            let app = UITestHelpers.launchApp(
                reset: true,
                premium: false,
                language: locale
            )
            captureOnboardingAndSetup(app: app, locale: locale)
            app.terminate()

            // Phase 2: seed vault with 12 real media files, set up 3 named albums,
            // then walk to settings, gallery, and albums pages.
            let seeded = UITestHelpers.launchApp(
                reset: true,
                skipOnboarding: true,
                seedVault: true,
                seedFromData: true,
                premium: true,
                disableTransferAutoStart: true,
                language: locale
            )
            captureSeededASOScreenshots(app: seeded, locale: locale)
            seeded.terminate()
        }
    }

    private func captureSeededASOScreenshots(app: XCUIApplication, locale: String) {
        // Unlock the freshly seeded vault
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)

        UITestHelpers.openGalleryTab(app)
        sleep(1)
        if app.otherElements["gallery.empty-state"].waitForExistence(timeout: 3) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "09_gallery")
        } else {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "10_gallery")
        }

        UITestHelpers.openContentValiditySheet(app)
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "11_content_validity")
        UITestHelpers.dismissContentValiditySheetIfNeeded(app)

        UITestHelpers.openAlbumsTab(app)
        sleep(1)
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "12_albums")

        UITestHelpers.openSettingsHubForScreenshot(app)
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "13_settings")

        UITestHelpers.openPrivateTransferScreen(app, selectFileCount: 0)
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "14_private_transfer")
    }

    /// Walks launch → browse → hide/settings → subscribe surfaces and saves PNGs per locale.
    func testCaptureCoreLocalizedScreenshots() {
        for locale in locales {
            captureCoreFlow(for: locale)
        }
    }

    /// Optional: OCR sanity-check after capture (same run, second pass per locale).
    func testValidateScreenshotScriptsWithVision() {
        for locale in locales {
            let shots = LocalizationScreenshotStore.allScreenshots(for: locale)
            XCTAssertFalse(
                shots.isEmpty,
                "[\(locale)] No screenshots — run testCaptureCoreLocalizedScreenshots first"
            )
            for url in shots {
                LocalizationLanguageVision.validateScreenshot(at: url, locale: locale)
            }
        }
    }

    // MARK: - Flow

    private func captureCoreFlow(for locale: String) {
        // Phase 1 — fresh install: onboarding → paywall → setup → locked gallery (subscribe gate)
        var app = UITestHelpers.launchApp(reset: true, language: locale)
        captureOnboardingAndSetup(app: app, locale: locale)
        app.terminate()

        // Phase 2 — premium vault: unlock → gallery → albums → settings
        app = UITestHelpers.launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: true,
            premium: true,
            language: locale
        )
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)
        captureBrowseSurfaces(app: app, locale: locale)
        app.terminate()

        // Phase 3 — restore-password sheet (UITest hook)
        captureRestorePasswordSheet(locale: locale)

        // Phase 4 — non-premium subscription settings + paywall from upgrade
        captureSubscriptionSurfaces(locale: locale)

        // Phase 5 — unlock + wrong-password error
        app = UITestHelpers.launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: true,
            premium: true,
            language: locale
        )
        captureUnlockSurfaces(app: app, locale: locale)
        app.terminate()

        // Phase 6 — forgot-password recovery sheet
        captureUnlockRecoverySurfaces(locale: locale)

        // Phase 7 — What's New sheet on main entry
        captureWhatsNewSheet(locale: locale)

        // Phase 8 — configured recovery answer step
        captureUnlockRecoveryConfiguredSurfaces(locale: locale)
    }

    private func captureOnboardingAndSetup(app: XCUIApplication, locale: String) {
        let onboardingSteps: [(slide: Int, stepId: String)] = [
            (1, "01_onboarding_01"),
            (2, "02_onboarding_02"),
            (3, "03_onboarding_03"),
            (4, "04_onboarding_04"),
            (5, "05_onboarding_05"),
        ]

        for (index, step) in onboardingSteps.enumerated() {
            XCTAssertTrue(
                UITestHelpers.waitForOnboardingSlide(app, slide: step.slide),
                "[\(locale)] onboarding.slide.\(String(format: "%02d", step.slide)) missing"
            )
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: step.stepId)

            let isLastSlide = index == onboardingSteps.count - 1
            if isLastSlide {
                XCTAssertTrue(app.buttons["onboarding.finish"].waitForExistence(timeout: 4),
                              "[\(locale)] onboarding.finish missing on slide 5")
                UITestHelpers.tap(app.buttons["onboarding.finish"])
            } else {
                UITestHelpers.tap(app.buttons["onboarding.next"])
                sleep(1) // spring animation between slides
            }
        }

        if app.buttons["paywall.close"].waitForExistence(timeout: 8) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "06_paywall")
            UITestHelpers.dismissPaywallIfNeeded(app)
        }

        XCTAssertTrue(app.buttons["setup.create"].waitForExistence(timeout: 8),
                      "[\(locale)] setup.create missing")
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "07_setup")

        UITestHelpers.createVault(app)
        UITestHelpers.waitForMainTabs(app)

        if app.otherElements["gallery.locked"].waitForExistence(timeout: 4)
            || app.buttons["gallery.storefront.cta"].waitForExistence(timeout: 2) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "09_gallery_locked")
        } else if app.otherElements["gallery.empty-state"].waitForExistence(timeout: 3) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "09_gallery")
        } else {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "10_gallery")
        }
    }

    private func captureBrowseSurfaces(app: XCUIApplication, locale: String) {
        UITestHelpers.openGalleryTab(app)
        sleep(1)

        if app.otherElements["gallery.empty-state"].waitForExistence(timeout: 3) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "09_gallery")
        } else {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "10_gallery")
        }

        UITestHelpers.openAlbumsTab(app)
        sleep(1)
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "12_albums")

        UITestHelpers.openSettingsHubForScreenshot(app)
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "13_settings")

        if app.otherElements["settings.section.subscription"].waitForExistence(timeout: 3) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "settings_subscription_premium")
        }

        captureSecurityAndAboutSurfaces(app: app, locale: locale)
        captureBackupRecoverySurfaces(app: app, locale: locale)
    }

    private func captureBackupRecoverySurfaces(app: XCUIApplication, locale: String) {
        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.recovery")
        if app.otherElements["settings.security.recovery"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "security_recovery")
            UITestHelpers.popNavigationIfPossible(app)
        }

        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.backup")
        if app.otherElements["settings.sheet.backupPassword"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "backup_password_sheet")
            UITestHelpers.dismissSheet(cancelIdentifier: "settings.sheet.backupPassword.cancel", app: app)
        } else if app.buttons["paywall.close"].waitForExistence(timeout: 4) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "paywall_backup_gate")
            UITestHelpers.dismissPaywallIfNeeded(app)
        }

        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.restore")
        if app.otherElements["settings.sheet.restorePicker"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "restore_picker_sheet")
            UITestHelpers.dismissSheet(cancelIdentifier: "settings.sheet.restorePicker.cancel", app: app)
        } else if app.buttons["paywall.close"].waitForExistence(timeout: 4) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "paywall_restore_gate")
            UITestHelpers.dismissPaywallIfNeeded(app)
        }

        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.resetVault")
        if app.otherElements["settings.sheet.resetVault"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "reset_vault_sheet")
            UITestHelpers.dismissSheet(cancelIdentifier: "settings.sheet.resetVault.cancel", app: app)
        }
    }

    private func captureSecurityAndAboutSurfaces(app: XCUIApplication, locale: String) {
        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.decoy")
        if app.otherElements["settings.security.decoy"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "security_decoy")
            UITestHelpers.popNavigationIfPossible(app)
        } else if app.buttons["paywall.close"].waitForExistence(timeout: 4) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "paywall_decoy_gate")
            UITestHelpers.dismissPaywallIfNeeded(app)
        }

        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.intrusion")
        if app.otherElements["settings.security.intrusion"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "security_intrusion")
            UITestHelpers.popNavigationIfPossible(app)
        }

        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.emergency")
        if app.otherElements["settings.security.emergency"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "security_emergency")
            UITestHelpers.popNavigationIfPossible(app)
        }

        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.changePassword")
        if app.otherElements["settings.sheet.changePassword"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "change_password_sheet")
            if app.buttons["settings.sheet.changePassword.cancel"].waitForExistence(timeout: 3) {
                UITestHelpers.tap(app.buttons["settings.sheet.changePassword.cancel"])
            } else {
                app.swipeDown()
            }
            sleep(1)
        }

        UITestHelpers.tapSettingsRow(app, identifier: "settings.row.about")
        if app.otherElements["settings.about"].waitForExistence(timeout: 6) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "about")
            UITestHelpers.popNavigationIfPossible(app)
        }
    }

    private func captureRestorePasswordSheet(locale: String) {
        let app = UITestHelpers.launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: true,
            premium: true,
            showRestorePassword: true,
            language: locale
        )
        UITestHelpers.unlockVault(app)
        UITestHelpers.openSettingsTab(app)
        if app.otherElements["settings.sheet.restorePassword"].waitForExistence(timeout: 8) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "restore_password_sheet")
            UITestHelpers.dismissSheet(cancelIdentifier: "settings.sheet.restorePassword.cancel", app: app)
        }
        app.terminate()
    }

    private func captureSubscriptionSurfaces(locale: String) {
        let app = UITestHelpers.launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: true,
            premium: false,
            language: locale
        )
        UITestHelpers.unlockVault(app)
        UITestHelpers.openSettingsTab(app)
        XCTAssertTrue(app.otherElements["settings.root"].waitForExistence(timeout: 6),
                      "[\(locale)] settings.root missing (free tier)")

        if app.otherElements["settings.section.subscription"].waitForExistence(timeout: 4) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "settings_subscription_free")
        }

        if app.buttons["settings.row.upgradePlan"].waitForExistence(timeout: 4) {
            UITestHelpers.tap(app.buttons["settings.row.upgradePlan"])
            if app.buttons["paywall.close"].waitForExistence(timeout: 8) {
                LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "paywall_from_settings")
                UITestHelpers.dismissPaywallIfNeeded(app)
            }
        }
        app.terminate()
    }

    private func captureUnlockSurfaces(app: XCUIApplication, locale: String) {
        XCTAssertTrue(app.secureTextFields["unlock.password"].waitForExistence(timeout: 8),
                      "[\(locale)] unlock.password missing")
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "08_unlock")

        UITestHelpers.type(into: app.secureTextFields["unlock.password"], text: "WrongPass99")
        UITestHelpers.tap(app.buttons["unlock.submit"])
        XCTAssertTrue(app.staticTexts["unlock.error"].waitForExistence(timeout: 8),
                      "[\(locale)] unlock.error missing")
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "unlock_wrong_password")
    }

    private func captureUnlockRecoverySurfaces(locale: String) {
        let app = UITestHelpers.launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: true,
            premium: true,
            showForgotPassword: true,
            language: locale
        )
        XCTAssertTrue(app.secureTextFields["unlock.password"].waitForExistence(timeout: 8),
                      "[\(locale)] unlock.password missing (recovery phase)")
        XCTAssertTrue(app.buttons["unlock.forgotPassword"].waitForExistence(timeout: 6),
                      "[\(locale)] unlock.forgotPassword missing")
        LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "unlock_forgot_visible")

        UITestHelpers.tap(app.buttons["unlock.forgotPassword"])
        if app.otherElements["unlock.recoveryFlow"].waitForExistence(timeout: 8) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "unlock_recovery_not_configured")
            if app.buttons["unlock.recoveryFlow.cancel"].waitForExistence(timeout: 3) {
                UITestHelpers.tap(app.buttons["unlock.recoveryFlow.cancel"])
            } else {
                app.swipeDown()
            }
        }
        app.terminate()
    }

    private func captureWhatsNewSheet(locale: String) {
        let app = UITestHelpers.launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: true,
            premium: true,
            showWhatsNew: true,
            language: locale
        )
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)
        // RootView defers What's New ~600ms after reaching main.
        sleep(2)

        if app.otherElements["whatsnew.sheet"].waitForExistence(timeout: 8) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "whatsnew_sheet")
            if app.buttons["whatsnew.dismiss"].waitForExistence(timeout: 3) {
                UITestHelpers.tap(app.buttons["whatsnew.dismiss"])
            }
        }
        app.terminate()
    }

    private func captureUnlockRecoveryConfiguredSurfaces(locale: String) {
        let app = UITestHelpers.launchApp(
            reset: false,
            skipOnboarding: true,
            seedVault: true,
            premium: true,
            showForgotPassword: true,
            seedRecovery: true,
            language: locale
        )
        XCTAssertTrue(app.buttons["unlock.forgotPassword"].waitForExistence(timeout: 8),
                      "[\(locale)] unlock.forgotPassword missing (seeded recovery)")
        UITestHelpers.tap(app.buttons["unlock.forgotPassword"])
        if app.otherElements["unlock.recoveryFlow"].waitForExistence(timeout: 8) {
            LocalizationScreenshotStore.capture(app: app, locale: locale, pageName: "unlock_recovery_answer")
            if app.buttons["unlock.recoveryFlow.cancel"].waitForExistence(timeout: 3) {
                UITestHelpers.tap(app.buttons["unlock.recoveryFlow.cancel"])
            } else {
                app.swipeDown()
            }
        }
        app.terminate()
    }
}
