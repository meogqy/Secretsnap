import Foundation
import RevenueCat

// MARK: - Package kind

enum PaywallPackageKind: String, Codable, CaseIterable {
    case annual
    case weekly
    case monthly
    case lifetime

    init?(packageType: PackageType) {
        switch packageType {
        case .annual: self = .annual
        case .weekly: self = .weekly
        case .monthly: self = .monthly
        case .lifetime: self = .lifetime
        default: return nil
        }
    }

    var sortPriority: Int {
        switch self {
        case .annual: return 0
        case .weekly: return 1
        case .monthly: return 2
        case .lifetime: return 3
        }
    }
}

// MARK: - StoreKit period bridge

enum PaywallPeriodUnit: String, Codable {
    case day
    case week
    case month
    case year

    init?(subscriptionPeriod: SubscriptionPeriod?) {
        guard let subscriptionPeriod else { return nil }
        switch subscriptionPeriod.unit {
        case .day: self = .day
        case .week: self = .week
        case .month: self = .month
        case .year: self = .year
        }
    }
}

// MARK: - Pricing copy (Tier 2 — LocalizationManager / L10n)

enum PaywallPricingFormatter {
    /// Plan name only — never includes price or billing cadence.
    static func planTitle(for kind: PaywallPackageKind) -> String {
        switch kind {
        case .annual: return L10n.paywallAnnual
        case .weekly: return L10n.paywallWeekly
        case .monthly: return L10n.paywallMonthly
        case .lifetime: return L10n.paywallLifetime
        }
    }

    /// Period unit from RevenueCat `StoreProduct.subscriptionPeriod`, localized via catalog.
    static func periodLabel(for storeProduct: StoreProduct) -> String? {
        guard let unit = PaywallPeriodUnit(subscriptionPeriod: storeProduct.subscriptionPeriod) else {
            return nil
        }
        let value = storeProduct.subscriptionPeriod?.value ?? 1
        return periodLabel(unit: unit, value: value)
    }

    static func periodLabel(unit: PaywallPeriodUnit, value: Int) -> String {
        switch unit {
        case .week:
            return L10n.paywallPeriodWeek
        case .month:
            return L10n.paywallPeriodMonth
        case .year:
            return L10n.paywallPeriodYear
        case .day:
            if value == 7 { return L10n.paywallPeriodWeek }
            return L10n.paywallPeriodDay(value)
        }
    }

    /// Accessibility / copy helper: `¥198.00/年` (single slash, no spaces).
    static func priceWithPeriod(price: String, periodLabel: String?) -> String {
        guard let periodLabel, !periodLabel.isEmpty else { return price }
        return "\(price)/\(periodLabel)"
    }

    /// Secondary billing note shown under the price line.
    static func billingNote(for kind: PaywallPackageKind) -> String? {
        switch kind {
        case .weekly, .monthly: return L10n.paywallBilledImmediately
        case .annual, .lifetime: return nil
        }
    }

    /// Settings trailing label for an active plan (e.g. lifetime → 永久有效).
    static func settingsStatusLabel(for kind: PaywallPackageKind) -> String {
        switch kind {
        case .lifetime: return L10n.settingsSubscriptionStatusLifetime
        case .annual: return L10n.settingsSubscriptionStatusAnnual
        case .monthly: return L10n.settingsSubscriptionStatusMonthly
        case .weekly: return L10n.settingsSubscriptionStatusWeekly
        }
    }
}

// MARK: - Active plan resolution (RevenueCat / StoreKit)

enum SubscriptionPlanResolver {
    static func planKind(for productIdentifier: String) -> PaywallPackageKind? {
        switch productIdentifier {
        case SubscriptionProductID.lifetime: return .lifetime
        case SubscriptionProductID.annual: return .annual
        case SubscriptionProductID.monthly: return .monthly
        case SubscriptionProductID.weekly: return .weekly
        default: return nil
        }
    }

    static func resolvePlanKind(from entitlement: EntitlementInfo) -> PaywallPackageKind? {
        if let kind = planKind(for: entitlement.productIdentifier) {
            return kind
        }
        if entitlement.expirationDate == nil {
            return .lifetime
        }
        return nil
    }
}

// MARK: - Layout constants (prevent paywall jump)

enum PaywallLayout {
    static let heroCardMinHeight: CGFloat = 188
    static let standardCardMinHeight: CGFloat = 68
    static let cardSpacing: CGFloat = 12
    static let placeholderSupportingCount = 3

    static var plansBlockMinHeight: CGFloat {
        heroCardMinHeight
            + cardSpacing
            + (standardCardMinHeight * CGFloat(placeholderSupportingCount))
            + (cardSpacing * CGFloat(placeholderSupportingCount - 1))
    }
}

// MARK: - UserDefaults cache

struct PaywallProductCacheEntry: Codable, Equatable {
    let id: String
    let priceText: String
    let periodUnit: PaywallPeriodUnit?
    let periodValue: Int
    let badge: String?
    let savingsTag: String?
    let isHero: Bool
    let hasFreeTrial: Bool
    let packageKind: PaywallPackageKind
}

enum PaywallProductCache {
    private static let storageKey = "paywall.products.cache.v2"

    static func load() -> [PaywallProductCacheEntry] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return [] }
        return (try? JSONDecoder().decode([PaywallProductCacheEntry].self, from: data)) ?? []
    }

    static func save(_ entries: [PaywallProductCacheEntry]) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
