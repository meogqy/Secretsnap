import XCTest

/// End-to-end functional checks on the iOS Simulator.
final class FunctionalUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testOnboardingPaywallSetupAndReachMainTabs() {
        let app = UITestHelpers.launchApp(reset: true)
        UITestHelpers.completeOnboardingToSetup(app)
        UITestHelpers.createVault(app)
        UITestHelpers.waitForMainTabs(app)
        XCTAssertFalse(app.buttons["setup.create"].exists)
        XCTAssertFalse(app.secureTextFields["unlock.password"].exists)
    }

    func testVaultSetupRelaunchUnlockReachMainTabs() {
        var app = UITestHelpers.launchApp()
        UITestHelpers.installVaultForUnlockTests(&app)
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)
        XCTAssertFalse(app.secureTextFields["unlock.password"].exists)
    }

    func testPremiumLaunchUnlockShowsGalleryNotStorefront() {
        var app = UITestHelpers.launchApp(premium: true)
        UITestHelpers.installVaultForUnlockTests(&app)
        app.terminate()
        app = UITestHelpers.launchApp(reset: false, skipOnboarding: true, premium: true)
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)
        UITestHelpers.openGalleryTab(app)
        XCTAssertFalse(app.buttons["Start 7-Day Free Trial"].waitForExistence(timeout: 2))
    }

    func testSettingsTabOpensAfterUnlock() {
        var app = UITestHelpers.launchApp(premium: true)
        UITestHelpers.installVaultForUnlockTests(&app)
        app.terminate()
        app = UITestHelpers.launchApp(reset: false, skipOnboarding: true, premium: true)
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)
        UITestHelpers.dismissBlockingSheets(app)
        let settingsTab = app.tabBars.buttons.element(boundBy: 2)
        UITestHelpers.tap(settingsTab)
        XCTAssertTrue(settingsTab.isSelected)
    }

    func testWrongPasswordShowsErrorOnUnlock() {
        var app = UITestHelpers.launchApp()
        UITestHelpers.installVaultForUnlockTests(&app)
        XCTAssertTrue(app.secureTextFields["unlock.password"].waitForExistence(timeout: 8))
        UITestHelpers.type(into: app.secureTextFields["unlock.password"], text: "WrongPass99")
        UITestHelpers.tap(app.buttons["unlock.submit"])
        XCTAssertTrue(app.staticTexts["unlock.error"].waitForExistence(timeout: 8))
    }
}
