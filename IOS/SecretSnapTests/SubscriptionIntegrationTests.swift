import XCTest
@testable import SecretSnap

@MainActor
final class SubscriptionIntegrationTests: XCTestCase {
    func testSubscriptionConfigIsValid() throws {
        try XCTSkipUnless(
            SubscriptionConfig.isConfigured,
            "Copy iOS/Config/Secrets.example.xcconfig to iOS/Config/Secrets.xcconfig and set REVENUECAT_TEST_API_KEY, or export REVENUECAT_API_KEY for CI."
        )

        if case .ready(let key, let environment) = SubscriptionConfig.configurationState {
            #if DEBUG
            XCTAssertTrue(
                key.hasPrefix("test_") || key.hasPrefix("appl_"),
                "Debug key should start with test_ or appl_"
            )
            if key.hasPrefix("test_") {
                XCTAssertEqual(environment, .test)
            } else {
                XCTAssertEqual(environment, .production)
            }
            #else
            XCTAssertEqual(environment, .production, "Release builds must use the App Store key (appl_…)")
            XCTAssertTrue(key.hasPrefix("appl_"), "Release key should start with appl_")
            #endif
        } else {
            XCTFail("Expected ready configuration state")
        }
    }

    func testReleaseBuildNeverAcceptsTestKey() {
        let state = SubscriptionConfig.ConfigurationState.testKeyBlockedInRelease
        XCTAssertTrue(state.logMessage.contains("not allowed"))
        XCTAssertFalse(SubscriptionConfig.isConfigured)
    }

    func testRevenueCatConnectsAndLoadsOfferings() async throws {
        try XCTSkipUnless(
            ProcessInfo.processInfo.environment["RUN_REVENUECAT_INTEGRATION"] == "1",
            "Set RUN_REVENUECAT_INTEGRATION=1 to run live RevenueCat network test"
        )
        try XCTSkipUnless(
            SubscriptionConfig.isConfigured,
            "RevenueCat API key not configured — set REVENUECAT_API_KEY or Secrets.xcconfig"
        )

        let manager = UserSubscriptionManager.shared
        manager.configure()
        await manager.refreshStatus()

        if let error = manager.lastError {
            XCTFail("RevenueCat request failed: \(error)")
        }

        print("RevenueCat integration — isPremium: \(manager.isPremium)")
        print("RevenueCat integration — products loaded: \(manager.products.count)")
        for product in manager.products {
            print("  • \(product.title): \(product.priceWithPeriod) hero=\(product.isHero) trial=\(product.hasFreeTrial)")
        }

        if manager.products.isEmpty {
            print("WARNING: No paywall products mapped. Create a default offering with annual/weekly/monthly/lifetime packages in RevenueCat.")
        }
    }
}
