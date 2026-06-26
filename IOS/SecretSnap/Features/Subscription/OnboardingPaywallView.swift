import SwiftUI

struct OnboardingPaywallView: View {
    let showsCloseButton: Bool
    let onDismiss: () -> Void

    @StateObject private var viewModel = SubscriptionViewModel()
    @State private var showCloseButton = false

    init(showsCloseButton: Bool = true, onDismiss: @escaping () -> Void) {
        self.showsCloseButton = showsCloseButton
        self.onDismiss = onDismiss
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            AuthBackgroundView()

            ScrollView {
                VStack(spacing: 20) {
                    header
                    PaywallBenefitsList()
                    plansSection
                    legalFooter
                }
                .padding(.horizontal, 20)
                .padding(.top, showsCloseButton ? 56 : 24)
                .padding(.bottom, 16)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if showsStickySubscribeBar {
                    stickySubscribeBar
                }
            }

            if showsCloseButton, showCloseButton {
                Button {
                    HapticFeedback.lightImpact()
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 32, height: 32)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
                .padding(.trailing, 16)
                .padding(.top, 12)
                .transition(.opacity)
                .accessibilityLabel(L10n.close)
                .accessibilityIdentifier("paywall.close")
            }
        }
        .task {
            if showsCloseButton {
                if UITestLaunchSupport.fastPaywall {
                    showCloseButton = true
                } else {
                    try? await Task.sleep(for: .seconds(2))
                    withAnimation(AppSpring.presentation) {
                        showCloseButton = true
                    }
                }
            }
            await viewModel.loadOfferingsIfNeeded()
        }
        .vaultInfoAlert(
            isPresented: Binding(
                get: { viewModel.canPurchase && viewModel.lastError != nil },
                set: { if !$0 { viewModel.lastError = nil } }
            ),
            title: L10n.error,
            message: viewModel.lastError ?? "",
            onDismiss: { viewModel.lastError = nil }
        )
    }

    @ViewBuilder
    private var plansSection: some View {
        Group {
            if viewModel.showSkeleton {
                PaywallPlansPlaceholder()
            } else if viewModel.offeringsLoadFailed {
                paywallOfferingsErrorView
            } else {
                plansContent
            }
        }
        .animation(AppSpring.presentation, value: viewModel.plansPresentationToken)
    }

    private var paywallOfferingsErrorView: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text(viewModel.lastError ?? L10n.subscriptionNotConfigured)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            Button(L10n.tryAgain) {
                HapticFeedback.lightImpact()
                Task { await viewModel.loadOfferings(force: true) }
            }
            .buttonStyle(.borderedProminent)
            .tint(VaultPalette.primaryDeep)
            .disabled(viewModel.isPurchasing)
        }
        .frame(maxWidth: .infinity, minHeight: PaywallLayout.plansBlockMinHeight, alignment: .center)
        .accessibilityIdentifier("paywall.offeringsError")
    }

    @ViewBuilder
    private var plansContent: some View {
        VStack(spacing: PaywallLayout.cardSpacing) {
            ForEach(viewModel.plans) { product in
                let isSelected = viewModel.selectedProduct?.id == product.id
                PaywallPlanCard(
                    product: product,
                    subtitle: isSelected && product.hasFreeTrial ? L10n.paywallTry7DaysFree : nil,
                    isSelected: isSelected,
                    style: isSelected ? .hero : .standard,
                    isInteractionEnabled: viewModel.canPurchase,
                    isPurchasing: viewModel.isPurchasing
                ) {
                    guard viewModel.canPurchase else { return }
                    viewModel.selectProduct(product)
                }
                .accessibilityIdentifier(isSelected ? "paywall.plan.selected" : "paywall.plan")
            }
        }
        .frame(minHeight: PaywallLayout.plansBlockMinHeight, alignment: .top)
        .sensoryFeedback(.selection, trigger: viewModel.selectedProductID)
        .overlay(alignment: .topTrailing) {
            if viewModel.isRefreshing {
                ProgressView()
                    .controlSize(.small)
                    .padding(8)
            }
        }
    }

    private var showsStickySubscribeBar: Bool {
        !viewModel.showSkeleton && !viewModel.offeringsLoadFailed
    }

    private var stickySubscribeBar: some View {
        subscribeButton
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea(edges: .bottom)
            }
    }

    private var subscribeButton: some View {
        Button {
            guard let product = viewModel.selectedProduct else { return }
            HapticFeedback.lightImpact()
            Task {
                if await viewModel.purchase(product) {
                    HapticFeedback.notification(.success)
                    onDismiss()
                } else if viewModel.lastError != nil {
                    HapticFeedback.notification(.error)
                }
            }
        } label: {
            Text(viewModel.subscribeButtonTitle)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 50)
        }
        .buttonStyle(.borderedProminent)
        .tint(VaultPalette.primaryDeep)
        .disabled(!viewModel.canPurchase || viewModel.isPurchasing || viewModel.selectedProduct == nil)
        .accessibilityIdentifier("paywall.subscribe")
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 44))
                .foregroundStyle(VaultPalette.primaryDeep)
            Text(L10n.paywallTitle)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Text(L10n.paywallSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.9)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var legalFooter: some View {
        VStack(spacing: 12) {
            Text(L10n.paywallLegalNotice)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.85)

            HStack(spacing: 16) {
                LegalWebLink(title: L10n.paywallTerms, page: .terms)
                    .frame(minHeight: 44)
                LegalWebLink(title: L10n.paywallPrivacy, page: .privacy)
                    .frame(minHeight: 44)
            }
            .font(.caption)

            Button(L10n.paywallRestore) {
                HapticFeedback.lightImpact()
                Task {
                    if await viewModel.restorePurchases() {
                        HapticFeedback.notification(.success)
                        onDismiss()
                    } else if viewModel.lastError != nil {
                        HapticFeedback.notification(.error)
                    }
                }
            }
            .font(.caption.weight(.semibold))
            .disabled(viewModel.isPurchasing)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .padding(.top, 8)
    }
}
