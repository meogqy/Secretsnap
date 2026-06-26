import Foundation

enum SubscriptionConfig {
    enum Environment: String, Equatable {
        case test
        case production
    }

    enum ConfigurationState: Equatable {
        case ready(apiKey: String, environment: Environment)
        case missingKey(debugBuild: Bool)
        case productionKeyMissing
        case testKeyBlockedInRelease
        case invalidKeyFormat

        var logMessage: String {
            switch self {
            case .ready(let key, let environment):
                return "RevenueCat configured (\(environment.rawValue) key: \(SubscriptionConfig.masked(key)))"
            case .missingKey:
                return """
                RevenueCat API key missing for Debug build. \
                Set REVENUECAT_PRODUCTION_API_KEY (appl_…) or REVENUECAT_TEST_API_KEY (test_…) \
                in iOS/Config/Secrets.xcconfig, then Product → Clean Build Folder and reinstall.
                """
            case .productionKeyMissing:
                return """
                RevenueCat PRODUCTION API key missing for Release build. \
                Set REVENUECAT_PRODUCTION_API_KEY (appl_…) in iOS/Config/Secrets.xcconfig. \
                Subscriptions are disabled — the app will NOT fall back to a test key.
                """
            case .testKeyBlockedInRelease:
                return """
                RevenueCat test API key is not allowed in Release/TestFlight/App Store builds. \
                Set REVENUECAT_PRODUCTION_API_KEY (appl_…) in IOS/Config/Secrets.xcconfig.
                """
            case .invalidKeyFormat:
                return "RevenueCat API key format is invalid (expected test_… for Debug or appl_… for Release)."
            }
        }
    }

    static var termsOfServiceURL: URL { WebURLProvider.url(for: .terms) }
    static var privacyPolicyURL: URL { WebURLProvider.url(for: .privacy) }

    static var configurationState: ConfigurationState {
        evaluate(rawAPIKey())
    }

    static var revenueCatAPIKey: String {
        if case .ready(let key, _) = configurationState { return key }
        return ""
    }

    static var isConfigured: Bool {
        if case .ready = configurationState { return true }
        return false
    }

    /// Reads the build-time key injected via xcconfig → Info.plist, with an
    /// optional `REVENUECAT_API_KEY` process environment override for CI.
    private static func rawAPIKey() -> String {
        if let override = ProcessInfo.processInfo.environment["REVENUECAT_API_KEY"]?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !override.isEmpty,
           !isUnexpandedBuildSetting(override) {
            return override
        }

        guard let plistValue = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String else {
            return ""
        }
        let trimmed = plistValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isUnexpandedBuildSetting(trimmed) else { return "" }
        return trimmed
    }

    private static func isUnexpandedBuildSetting(_ value: String) -> Bool {
        value.hasPrefix("$(") && value.hasSuffix(")")
    }

    private static func evaluate(_ raw: String) -> ConfigurationState {
        guard !raw.isEmpty else {
            #if DEBUG
            return .missingKey(debugBuild: true)
            #else
            return .productionKeyMissing
            #endif
        }

        #if DEBUG
        if raw.hasPrefix("test_") {
            return .ready(apiKey: raw, environment: .test)
        }
        if raw.hasPrefix("appl_") {
            return .ready(apiKey: raw, environment: .production)
        }
        return .invalidKeyFormat
        #else
        if raw.hasPrefix("test_") {
            return .testKeyBlockedInRelease
        }
        if raw.hasPrefix("appl_") {
            return .ready(apiKey: raw, environment: .production)
        }
        return .invalidKeyFormat
        #endif
    }

    static func masked(_ key: String) -> String {
        guard key.count > 8 else { return "****" }
        return String(key.prefix(5)) + "…" + String(key.suffix(4))
    }
}

enum SubscriptionProductID {
    static let annual = "com.secretsnap.app.premium.annual"
    static let monthly = "com.secretsnap.app.premium.monthly"
    static let weekly = "com.secretsnap.app.premium.weekly"
    static let lifetime = "com.secretsnap.app.premium.lifetime"
    static let entitlement = "Secret Snap Pro"
}
