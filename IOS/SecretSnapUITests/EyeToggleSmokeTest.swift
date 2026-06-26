import XCTest

/// One-shot UI test that exercises the new show/hide eye toggle on the
/// unlock screen. Verifies that tapping the eye swaps SecureField → TextField
/// and reveals the typed value.
final class EyeToggleSmokeTest: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testEyeToggleRevealsAndHidesPassword() throws {
        // Set up a vault so we land on the unlock screen.
        var app = XCUIApplication()
        UITestHelpers.installVaultForUnlockTests(&app)

        // Land on unlock: type something, then tap the eye.
        let pwd = app.secureTextFields["unlock.password"]
        XCTAssertTrue(pwd.waitForExistence(timeout: 8))
        // Explicit tap first so the field receives keyboard focus; on iOS 17+
        // SecureField rejects typeText() if focus hasn't been granted.
        pwd.tap()
        pwd.typeText("TestPass1234")

        let eye = app.buttons["unlock.password.reveal"]
        XCTAssertTrue(eye.waitForExistence(timeout: 4),
                      "Eye toggle button should be present next to the password field")
        eye.tap()

        // SecureField should now be a plain TextField exposing the typed value.
        let plain = app.textFields["unlock.password"]
        XCTAssertTrue(plain.waitForExistence(timeout: 4),
                      "After tapping the eye, unlock.password should become a plain TextField")
        XCTAssertEqual(plain.value as? String, "TestPass1234",
                       "Plain field should expose the typed password verbatim")

        // Tap again to hide → SecureField should come back.
        eye.tap()
        let secureAgain = app.secureTextFields["unlock.password"]
        XCTAssertTrue(secureAgain.waitForExistence(timeout: 4),
                      "Tapping the eye again should restore the SecureField")
    }
}
