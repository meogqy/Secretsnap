import Foundation
import RevenueCat
import Combine

struct PaywallProduct: Identifiable, Equatable {
    let id: String
    let title: String
    /// StoreKit / RevenueCat formatted price (e.g. "¥198.00", "US$29.99").
    let priceText: String
    /// Localized cadence unit from `subscriptionPeriod` (e.g. "年", "周").
    let periodLabel: String?
    let periodUnit: PaywallPeriodUnit?
    let periodValue: Int
    let billingNote: String?
    let badge: String?
    let savingsTag: String?
    let isHero: Bool
    let hasFreeTrial: Bool
    let packageKind: PaywallPackageKind
    let package: Package?

    var isPurchasable: Bool { package != nil }

    var priceWithPeriod: String {
        PaywallPricingFormatter.priceWithPeriod(price: priceText, periodLabel: periodLabel)
    }

    static func == (lhs: PaywallProduct, rhs: PaywallProduct) -> Bool {
        lhs.id == rhs.id
    }

    init(
        id: String,
        title: String,
        priceText: String,
        periodLabel: String?,
        periodUnit: PaywallPeriodUnit?,
        periodValue: Int,
        billingNote: String?,
        badge: String?,
        savingsTag: String?,
        isHero: Bool,
        hasFreeTrial: Bool,
        packageKind: PaywallPackageKind,
        package: Package?
    ) {
        self.id = id
        self.title = title
        self.priceText = priceText
        self.periodLabel = periodLabel
        self.periodUnit = periodUnit
        self.periodValue = periodValue
        self.billingNote = billingNote
        self.badge = badge
        self.savingsTag = savingsTag
        self.isHero = isHero
        self.hasFreeTrial = hasFreeTrial
        self.packageKind = packageKind
        self.package = package
    }

    init(cache: PaywallProductCacheEntry) {
        id = cache.id
        priceText = cache.priceText
        packageKind = cache.packageKind
        title = PaywallPricingFormatter.planTitle(for: cache.packageKind)
        periodLabel = cache.periodUnit.map {
            PaywallPricingFormatter.periodLabel(unit: $0, value: cache.periodValue)
        }
        periodUnit = cache.periodUnit
        periodValue = cache.periodValue
        billingNote = PaywallPricingFormatter.billingNote(for: cache.packageKind)
        badge = cache.badge
        savingsTag = cache.savingsTag
        isHero = cache.isHero
        hasFreeTrial = cache.hasFreeTrial
        package = nil
    }

    var cacheEntry: PaywallProductCacheEntry {
        PaywallProductCacheEntry(
            id: id,
            priceText: priceText,
            periodUnit: periodUnit,
            periodValue: periodValue,
            badge: badge,
            savingsTag: savingsTag,
            isHero: isHero,
            hasFreeTrial: hasFreeTrial,
            packageKind: packageKind
        )
    }
}

@MainActor
final class UserSubscriptionManager: NSObject, ObservableObject {
    static let shared = UserSubscriptionManager()

    private static let offeringsFetchTimeout: Duration = .seconds(8)
    private static let maxOfferingsRetries = 3
    private static let retryBaseDelay: TimeInterval = 1.0
    private static let failedRefreshCooldown: TimeInterval = 30

    @Published private(set) var isPremium = false
    @Published private(set) var activePlanKind: PaywallPackageKind?
    @Published private(set) var isLoading = false
    @Published private(set) var isFetchingOfferings = false
    @Published private(set) var offeringsFetchTimedOut = false
    /// True only after all retry attempts failed with no live packages to purchase.
    @Published private(set) var offeringsLoadExhausted = false
    @Published private(set) var products: [PaywallProduct] = []
    @Published private(set) var cachedProducts: [PaywallProduct] = []
    @Published var lastError: String?

    private var isConfigured = false
    private var premiumOverrideForTesting: Bool?
    private var inFlightRefresh: Task<Void, Never>?
    private var networkRecoveryRefreshTask: Task<Void, Never>?
    private var lastFailedRefreshAt: Date?

    private enum OfferingsFetchError: Error {
        case timedOut
        case emptyOffering
    }

    private override init() {
        super.init()
        loadCachedProducts()
    }

    func setPremiumOverrideForTesting(_ enabled: Bool) {
        premiumOverrideForTesting = enabled
        isPremium = enabled
        activePlanKind = enabled ? .lifetime : nil
    }

    var subscriptionStatusLabel: String {
        guard isPremium else { return L10n.settingsSubscriptionInactive }
        if let activePlanKind {
            return PaywallPricingFormatter.settingsStatusLabel(for: activePlanKind)
        }
        return L10n.settingsSubscriptionActive
    }

    func configure() {
        guard !isConfigured else { return }

        let state = SubscriptionConfig.configurationState
        switch state {
        case .ready(let apiKey, _):
            isConfigured = true
            #if DEBUG
            Purchases.logLevel = .debug
            #else
            Purchases.logLevel = .warn
            #endif
            AppLogger.info(state.logMessage, category: .subscription)
            Purchases.configure(withAPIKey: apiKey)
            Purchases.shared.delegate = self
            applyRevenueCatCachedOfferingsIfAvailable()
            setupNetworkRecovery()
            prefetchOfferingsAtLaunch()

        case .missingKey, .productionKeyMissing, .testKeyBlockedInRelease, .invalidKeyFormat:
            AppLogger.warning(state.logMessage, category: .subscription)
            lastError = L10n.subscriptionNotConfigured
            offeringsLoadExhausted = true
            #if !DEBUG
            assertionFailure(state.logMessage)
            #endif
        }
    }

    /// Coalesced refresh: awaits an in-flight prefetch, skips duplicate offerings fetches when live
    /// packages are already loaded, and only re-fetches entitlements on the fast path.
    func refreshStatus(force: Bool = false) async {
        guard isConfigured else {
            lastError = L10n.subscriptionNotConfigured
            offeringsLoadExhausted = true
            return
        }

        if force {
            lastError = nil
            offeringsFetchTimedOut = false
            offeringsLoadExhausted = false
            lastFailedRefreshAt = nil
            inFlightRefresh?.cancel()
            inFlightRefresh = nil
        } else if let inFlightRefresh {
            await inFlightRefresh.value
            return
        } else if shouldSkipRefreshDueToRecentFailure {
            return
        } else if !products.isEmpty {
            await refreshCustomerInfoOnly()
            return
        }

        applyLocalCachesFirst()

        let task = Task { await performFullRefresh() }
        inFlightRefresh = task
        await task.value
        inFlightRefresh = nil
    }

    private var shouldSkipRefreshDueToRecentFailure: Bool {
        guard products.isEmpty, cachedProducts.isEmpty, offeringsLoadExhausted,
              let lastFailedRefreshAt else { return false }
        return Date().timeIntervalSince(lastFailedRefreshAt) < Self.failedRefreshCooldown
    }

    private var hasDisplayableOfferings: Bool {
        !products.isEmpty || !cachedProducts.isEmpty
    }

    /// RevenueCat memory cache + UserDefaults pricing cache — synchronous, no network.
    private func applyLocalCachesFirst() {
        applyRevenueCatCachedOfferingsIfAvailable()
        if products.isEmpty, cachedProducts.isEmpty {
            loadCachedProducts()
        }
    }

    private func setupNetworkRecovery() {
        NetworkConnectivityMonitor.shared.onBecameConnected = { [weak self] in
            guard let self else { return }
            self.networkRecoveryRefreshTask?.cancel()
            self.networkRecoveryRefreshTask = Task { @MainActor in
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled else { return }
                self.lastFailedRefreshAt = nil
                await self.refreshStatus(force: false)
            }
        }
    }

    private func prefetchOfferingsAtLaunch() {
        Task { await refreshStatus() }
    }

    /// Synchronous RevenueCat in-memory cache — instant paywall when SDK already fetched offerings.
    private func applyRevenueCatCachedOfferingsIfAvailable() {
        guard let offerings = Purchases.shared.cachedOfferings,
              let current = offerings.current else { return }
        _ = applyOffering(current, clearError: false)
    }

    private func refreshCustomerInfoOnly() async {
        guard NetworkConnectivityMonitor.shared.isConnected else { return }
        do {
            let info = try await Purchases.shared.customerInfo()
            apply(info)
            lastFailedRefreshAt = nil
        } catch {
            if Self.isOfflineError(error) {
                AppLogger.warning(
                    "subscription customerInfo refresh skipped — offline",
                    category: .subscription
                )
            } else {
                AppLogger.error(
                    "subscription customerInfo refresh failed: \(error.localizedDescription)",
                    category: .subscription
                )
            }
        }
    }

    private func performFullRefresh() async {
        guard !Task.isCancelled else { return }

        applyLocalCachesFirst()
        let hadVisibleCache = hasDisplayableOfferings

        guard NetworkConnectivityMonitor.shared.isConnected else {
            if hadVisibleCache {
                AppLogger.warning(
                    "subscription background refresh skipped — offline",
                    category: .subscription
                )
            } else {
                handleOfferingsFetchFailure(
                    URLError(.notConnectedToInternet),
                    hadVisibleCache: false
                )
            }
            return
        }

        isFetchingOfferings = true
        offeringsFetchTimedOut = false
        offeringsLoadExhausted = false
        if !hadVisibleCache {
            lastError = nil
        }
        defer { isFetchingOfferings = false }

        do {
            async let customerInfoTask = fetchCustomerInfoWithRetry()
            let offerings = try await fetchOfferingsWithRetry()
            guard !Task.isCancelled else { return }

            try applyOfferingFromNetwork(offerings)
            if let info = try? await customerInfoTask {
                apply(info)
            }
            lastFailedRefreshAt = nil
            offeringsLoadExhausted = false
            offeringsFetchTimedOut = false
        } catch OfferingsFetchError.emptyOffering {
            guard !Task.isCancelled else { return }
            handleOfferingsFetchFailure(
                OfferingsFetchError.emptyOffering,
                hadVisibleCache: hadVisibleCache
            )
        } catch {
            guard !Task.isCancelled else { return }
            handleOfferingsFetchFailure(error, hadVisibleCache: hadVisibleCache)
        }
    }

    private func handleOfferingsFetchFailure(_ error: Error, hadVisibleCache: Bool) {
        if hadVisibleCache || hasDisplayableOfferings {
            AppLogger.warning(
                "subscription background refresh failed (showing cached offerings): \(error.localizedDescription)",
                category: .subscription
            )
            return
        }

        offeringsLoadExhausted = true
        if case OfferingsFetchError.timedOut = error {
            offeringsFetchTimedOut = true
        } else {
            offeringsFetchTimedOut = false
        }

        let offline = Self.isOfflineError(error)
        if case OfferingsFetchError.emptyOffering = error {
            lastError = L10n.subscriptionNotConfigured
        } else {
            lastError = offline
                ? URLError(.notConnectedToInternet).localizedDescription
                : error.localizedDescription
        }
        lastFailedRefreshAt = Date()

        if offline {
            AppLogger.warning(
                "subscription offerings unavailable — offline",
                category: .subscription
            )
        } else {
            AppLogger.error(
                "subscription offerings unavailable after retries: \(error.localizedDescription)",
                category: .subscription
            )
        }
    }

    private func fetchOfferingsWithRetry() async throws -> Offerings {
        guard NetworkConnectivityMonitor.shared.isConnected else {
            throw URLError(.notConnectedToInternet)
        }

        var lastError: Error = OfferingsFetchError.timedOut
        for attempt in 0..<Self.maxOfferingsRetries {
            guard NetworkConnectivityMonitor.shared.isConnected else {
                throw URLError(.notConnectedToInternet)
            }
            try Task.checkCancellation()
            do {
                return try await fetchOfferingsWithTimeout()
            } catch {
                lastError = error
                AppLogger.warning(
                    "subscription offerings attempt \(attempt + 1)/\(Self.maxOfferingsRetries) failed: \(error.localizedDescription)",
                    category: .subscription
                )
                guard attempt < Self.maxOfferingsRetries - 1 else { break }
                let delay = Self.retryBaseDelay * pow(2.0, Double(attempt))
                try await Task.sleep(for: .seconds(delay))
            }
        }
        throw lastError
    }

    private func fetchCustomerInfoWithRetry() async throws -> CustomerInfo {
        guard NetworkConnectivityMonitor.shared.isConnected else {
            throw URLError(.notConnectedToInternet)
        }

        var lastError: Error = URLError(.unknown)
        for attempt in 0..<Self.maxOfferingsRetries {
            guard NetworkConnectivityMonitor.shared.isConnected else {
                throw URLError(.notConnectedToInternet)
            }
            try Task.checkCancellation()
            do {
                return try await Purchases.shared.customerInfo()
            } catch {
                lastError = error
                guard attempt < Self.maxOfferingsRetries - 1 else { break }
                let delay = Self.retryBaseDelay * pow(2.0, Double(attempt))
                try await Task.sleep(for: .seconds(delay))
            }
        }
        throw lastError
    }

    private func fetchOfferingsWithTimeout() async throws -> Offerings {
        try await withThrowingTaskGroup(of: Offerings.self) { group in
            group.addTask {
                try await Purchases.shared.offerings()
            }
            group.addTask {
                try await Task.sleep(for: Self.offeringsFetchTimeout)
                throw OfferingsFetchError.timedOut
            }
            guard let offerings = try await group.next() else {
                throw OfferingsFetchError.timedOut
            }
            group.cancelAll()
            return offerings
        }
    }

    private func loadCachedProducts() {
        cachedProducts = PaywallProductCache.load().map(PaywallProduct.init(cache:))
    }

    private func persistProducts(_ mapped: [PaywallProduct]) {
        PaywallProductCache.save(mapped.map(\.cacheEntry))
        cachedProducts = mapped.map { PaywallProduct(cache: $0.cacheEntry) }
    }

    @discardableResult
    private func applyOffering(_ offering: Offering, clearError: Bool) -> Bool {
        var mapped: [PaywallProduct] = []
        for package in offering.availablePackages {
            if let product = mapPackage(package) {
                mapped.append(product)
            }
        }

        guard !mapped.isEmpty else { return false }

        if clearError {
            lastError = nil
        }
        offeringsFetchTimedOut = false
        offeringsLoadExhausted = false
        let sorted = sortProducts(mapped)
        guard sorted.map(\.id) != products.map(\.id)
            || sorted.map(\.priceText) != products.map(\.priceText) else {
            return true
        }
        products = sorted
        persistProducts(products)
        return true
    }

    private func applyOfferingFromNetwork(_ offerings: Offerings) throws {
        guard let current = offerings.current else {
            throw OfferingsFetchError.emptyOffering
        }
        guard applyOffering(current, clearError: true) else {
            throw OfferingsFetchError.emptyOffering
        }
    }

    private func sortProducts(_ mapped: [PaywallProduct]) -> [PaywallProduct] {
        mapped.sorted { lhs, rhs in
            if lhs.isHero != rhs.isHero { return lhs.isHero }
            return lhs.packageKind.sortPriority < rhs.packageKind.sortPriority
        }
    }

    func purchase(_ product: PaywallProduct) async -> Bool {
        guard isConfigured else {
            lastError = L10n.subscriptionNotConfigured
            return false
        }
        guard let package = product.package else {
            lastError = L10n.subscriptionNotConfigured
            return false
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await Purchases.shared.purchase(package: package)
            if result.userCancelled { return false }
            apply(result.customerInfo)
            if !isPremium {
                lastError = Self.entitlementInactiveMessage(customerInfo: result.customerInfo)
            }
            return isPremium
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    func purchaseAnnualTrial() async -> Bool {
        guard let annual = products.first(where: { $0.hasFreeTrial }) else { return false }
        return await purchase(annual)
    }

    func restorePurchases() async -> Bool {
        guard isConfigured else {
            lastError = L10n.subscriptionNotConfigured
            return false
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let info = try await Purchases.shared.restorePurchases()
            apply(info)
            return isPremium
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    private func apply(_ info: CustomerInfo) {
        if let premiumOverrideForTesting {
            isPremium = premiumOverrideForTesting
            activePlanKind = premiumOverrideForTesting ? .lifetime : nil
            return
        }
        let entitlement = info.entitlements[SubscriptionProductID.entitlement]
        isPremium = entitlement?.isActive == true
        activePlanKind = entitlement.flatMap { SubscriptionPlanResolver.resolvePlanKind(from: $0) }
    }

    private static func entitlementInactiveMessage(customerInfo: CustomerInfo) -> String {
        let active = customerInfo.entitlements.active.keys.sorted().joined(separator: ", ")
        let expected = SubscriptionProductID.entitlement
        if active.isEmpty {
            return "Purchase finished but no entitlement is active. In RevenueCat, link product \"yearly\" to entitlement \"\(expected)\"."
        }
        return "Purchase finished but \"\(expected)\" is inactive. Active entitlements: \(active)."
    }

    private func mapPackage(_ package: Package) -> PaywallProduct? {
        guard let kind = PaywallPackageKind(packageType: package.packageType) else { return nil }
        let store = package.storeProduct
        let price = store.localizedPriceString
        let periodUnit = PaywallPeriodUnit(subscriptionPeriod: store.subscriptionPeriod)
        let periodValue = store.subscriptionPeriod?.value ?? 1
        let periodLabel = PaywallPricingFormatter.periodLabel(for: store)
        let hasTrial = store.introductoryDiscount?.paymentMode == .freeTrial

        return PaywallProduct(
            id: package.identifier,
            title: PaywallPricingFormatter.planTitle(for: kind),
            priceText: price,
            periodLabel: periodLabel,
            periodUnit: periodUnit,
            periodValue: periodValue,
            billingNote: PaywallPricingFormatter.billingNote(for: kind),
            badge: kind == .annual ? L10n.paywallMostPopular : nil,
            savingsTag: kind == .annual ? L10n.paywallSave65 : nil,
            isHero: kind == .annual,
            hasFreeTrial: hasTrial,
            packageKind: kind,
            package: package
        )
    }
}

extension UserSubscriptionManager: PurchasesDelegate {
    nonisolated func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        Task { @MainActor in
            apply(customerInfo)
        }
    }
}
