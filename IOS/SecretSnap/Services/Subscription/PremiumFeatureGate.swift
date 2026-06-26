import SwiftUI

enum PremiumFeature {
    case backupRestore
    case intrusionCapture
    case emergencyLock
    case settings
    case createAlbum
    case decoyPassword
}

enum PremiumFeatureGate {
    @MainActor
    static func canAccess(_ feature: PremiumFeature) -> Bool {
        UserSubscriptionManager.shared.isPremium
    }

    /// Returns `true` when the action was blocked and the paywall should show.
    @MainActor
    @discardableResult
    static func intercept(
        _ feature: PremiumFeature,
        showPaywall: Binding<Bool>
    ) -> Bool {
        guard !canAccess(feature) else { return false }
        showPaywall.wrappedValue = true
        return true
    }

    @MainActor
    @discardableResult
    static func intercept(
        _ feature: PremiumFeature,
        coordinator: AppCoordinator
    ) -> Bool {
        guard !canAccess(feature) else { return false }
        coordinator.showPaywall = true
        return true
    }
}
