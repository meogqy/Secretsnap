import XCTest

final class TransferUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testGalleryShowsShareInSelectionMode() {
        var app = UITestHelpers.launchApp(seedVault: true, premium: true, seedVideo: true)
        UITestHelpers.installVaultForUnlockTests(&app)
        app.terminate()
        app = UITestHelpers.launchApp(reset: false, skipOnboarding: true, premium: true)
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)
        UITestHelpers.dismissBlockingSheets(app)
        UITestHelpers.openGalleryTab(app)

        XCTAssertFalse(
            app.buttons["gallery.privateTransfer"].waitForExistence(timeout: 2),
            "Share should not appear outside selection mode"
        )

        let select = app.buttons["gallery.select"]
        XCTAssertTrue(select.waitForExistence(timeout: 4), "Gallery select control missing")
        UITestHelpers.tap(select)

        XCTAssertTrue(
            app.buttons["gallery.privateTransfer"].waitForExistence(timeout: 4),
            "Share should appear in selection mode"
        )

        UITestHelpers.tap(app.buttons["gallery.privateTransfer"])
        XCTAssertTrue(
            app.otherElements["transfer.screen"].waitForExistence(timeout: 6),
            "Private transfer sheet should open from gallery share"
        )
    }

    func testSettingsReceiveOpensTransferScreen() {
        var app = UITestHelpers.launchApp(premium: true)
        UITestHelpers.installVaultForUnlockTests(&app)
        app.terminate()
        app = UITestHelpers.launchApp(reset: false, skipOnboarding: true, premium: true)
        UITestHelpers.unlockVault(app)
        UITestHelpers.waitForMainTabs(app)
        UITestHelpers.dismissBlockingSheets(app)
        UITestHelpers.openSettingsTab(app)

        let receive = app.buttons["settings.row.privateTransferReceive"]
        XCTAssertTrue(receive.waitForExistence(timeout: 4), "Settings receive entry missing")
        UITestHelpers.tap(receive)

        XCTAssertTrue(
            app.otherElements["transfer.screen"].waitForExistence(timeout: 6),
            "Private transfer screen should open from settings receive"
        )
    }
}
