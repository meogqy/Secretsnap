import XCTest

/// Captures marketing screenshots for lubanlock.app.
/// Run: xcodebuild test -project SecretSnap.xcodeproj -scheme SecretSnap \
///   -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' \
///   -only-testing:SecretSnapUITests/WebsiteScreenshotTests
final class WebsiteScreenshotTests: XCTestCase {
    private let outputDir = "/Users/qigangye/projects/Privatealbum/website/secretsnap/assets/screenshots"

    override func setUp() {
        continueAfterFailure = true
    }

    func testCaptureWebsiteScreenshots() throws {
        let app = UITestHelpers.launchApp(reset: true, language: "en")

        XCTAssertTrue(app.buttons["onboarding.next"].waitForExistence(timeout: 10))
        saveShot(app, "01-onboarding-privacy")

        UITestHelpers.tap(app.buttons["onboarding.next"])
        saveShot(app, "02-intrusion-capture")

        UITestHelpers.tap(app.buttons["onboarding.next"])
        saveShot(app, "03-decoy-vault")

        UITestHelpers.tap(app.buttons["onboarding.finish"])

        if app.buttons["paywall.close"].waitForExistence(timeout: 8) {
            saveShot(app, "04-paywall")
            UITestHelpers.dismissPaywallIfNeeded(app)
        }

        XCTAssertTrue(app.buttons["setup.create"].waitForExistence(timeout: 8))
        saveShot(app, "05-setup-password")

        UITestHelpers.createVault(app)
        UITestHelpers.waitForMainTabs(app)
        sleep(1)
        saveShot(app, "06-gallery-storefront")

        UITestHelpers.openSettingsTab(app)
        sleep(1)
        saveShot(app, "07-settings")
    }

    private func saveShot(_ app: XCUIApplication, _ name: String) {
        let shot = app.screenshot()
        let url = URL(fileURLWithPath: "\(outputDir)/\(name).png")
        do {
            try FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)
            try shot.pngRepresentation.write(to: url)
        } catch {
            XCTFail("Failed to write \(name): \(error)")
        }
        _ = app // keep app reference alive
    }
}
