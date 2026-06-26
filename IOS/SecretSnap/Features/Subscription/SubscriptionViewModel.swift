import Foundation
import Combine
import SwiftUI

/// Paywall-facing view model: cache-first offerings, skeleton state, and purchase actions.
@MainActor
final class SubscriptionViewModel: ObservableObject {
    @Published private(set) var plans: [PaywallProduct] = []
    @Published private(set) var showSkeleton = false
    @Published private(set) var isRefreshing = false
    @Published private(set) var canPurchase = false
    @Published private(set) var isPurchasing = false
    @Published private(set) var offeringsLoadExhausted = false
    @Published private(set) var selectedProductID: String?

    private let manager: UserSubscriptionManager
    private var cancellables = Set<AnyCancellable>()

    var lastError: String? {
        get { manager.lastError }
        set { manager.lastError = newValue }
    }

    init(manager: UserSubscriptionManager? = nil) {
        self.manager = manager ?? UserSubscriptionManager.shared
        bind()
    }

    private func bind() {
        Publishers.CombineLatest4(
            manager.$products,
            manager.$cachedProducts,
            manager.$isFetchingOfferings,
            manager.$offeringsLoadExhausted
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] products, cached, isFetching, exhausted in
            guard let self else { return }
            let visible = products.isEmpty ? cached : products
            self.plans = visible
            let hasVisiblePlans = !visible.isEmpty
            self.showSkeleton = !hasVisiblePlans && isFetching
            self.isRefreshing = isFetching && hasVisiblePlans
            self.canPurchase = !products.isEmpty
            self.offeringsLoadExhausted = exhausted
            self.syncDefaultSelectionIfNeeded()
        }
        .store(in: &cancellables)

        manager.$isLoading
            .receive(on: DispatchQueue.main)
            .assign(to: &$isPurchasing)
    }

    func loadOfferingsIfNeeded() async {
        await manager.refreshStatus(force: false)
    }

    func loadOfferings(force: Bool = false) async {
        await manager.refreshStatus(force: force)
    }

    var offeringsLoadFailed: Bool {
        offeringsLoadExhausted && plans.isEmpty && !showSkeleton
    }

    var selectedProduct: PaywallProduct? {
        if let selectedProductID,
           let match = plans.first(where: { $0.id == selectedProductID }) {
            return match
        }
        return plans.first(where: \.isHero) ?? plans.first
    }

    var subscribeButtonTitle: String {
        guard let product = selectedProduct else { return L10n.confirm }
        if product.hasFreeTrial {
            return L10n.paywallTry7DaysFree
        }
        return "\(product.title) · \(product.priceWithPeriod)"
    }

    func selectProduct(_ product: PaywallProduct) {
        withAnimation(AppSpring.selection) {
            selectedProductID = product.id
        }
        HapticFeedback.lightImpact()
    }

    private func syncDefaultSelectionIfNeeded() {
        if let selectedProductID,
           plans.contains(where: { $0.id == selectedProductID }) {
            return
        }
        selectedProductID = plans.first(where: \.isHero)?.id ?? plans.first?.id
    }

    var plansPresentationToken: String {
        if showSkeleton { return "skeleton" }
        if offeringsLoadFailed { return "error" }
        return "\(selectedProductID ?? "none")-\(plans.map(\.id).joined(separator: "-"))"
    }

    func purchase(_ product: PaywallProduct) async -> Bool {
        await manager.purchase(product)
    }

    func restorePurchases() async -> Bool {
        await manager.restorePurchases()
    }
}

/// Alias for the subscription paywall surface.
typealias SubscriptionView = OnboardingPaywallView
