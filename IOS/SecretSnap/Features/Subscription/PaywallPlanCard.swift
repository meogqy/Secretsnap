import SwiftUI

enum PaywallCardStyle {
    case hero
    case standard
}

// MARK: - Price typography (`$2.99/周` — single slash)

struct PaywallPriceLabel: View {
    let priceText: String
    let periodLabel: String?
    var priceFont: Font = .headline
    var periodFont: Font = .subheadline

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(priceText)
                .font(priceFont)
            if let periodLabel, !periodLabel.isEmpty {
                Text("/\(periodLabel)")
                    .font(periodFont)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityLabel(PaywallPricingFormatter.priceWithPeriod(price: priceText, periodLabel: periodLabel))
    }
}

struct PaywallPlanCard: View {
    let product: PaywallProduct
    let subtitle: String?
    let isSelected: Bool
    let style: PaywallCardStyle
    let isInteractionEnabled: Bool
    let isPurchasing: Bool
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var accentColor: Color { VaultPalette.accentPrimary(for: colorScheme) }

    init(
        product: PaywallProduct,
        subtitle: String?,
        isSelected: Bool,
        style: PaywallCardStyle,
        isInteractionEnabled: Bool = true,
        isPurchasing: Bool = false,
        onTap: @escaping () -> Void
    ) {
        self.product = product
        self.subtitle = subtitle
        self.isSelected = isSelected
        self.style = style
        self.isInteractionEnabled = isInteractionEnabled
        self.isPurchasing = isPurchasing
        self.onTap = onTap
    }

    var body: some View {
        Button(action: onTap) {
            cardContent
        }
        .buttonStyle(.plain)
        .disabled(!isInteractionEnabled || isPurchasing)
    }

    @ViewBuilder
    private var cardContent: some View {
        switch style {
        case .hero:
            heroCard
        case .standard:
            standardCard
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if let badge = product.badge {
                    Text(badge)
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(VaultPalette.primary)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                Spacer()
                if let savings = product.savingsTag {
                    Text(savings)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(accentColor)
                }
            }

            Text(product.title)
                .font(.title3.bold())

            if let subtitle {
                Text(subtitle)
                    .font(.headline)
                    .foregroundStyle(accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                PaywallPriceLabel(
                    priceText: product.priceText,
                    periodLabel: product.periodLabel,
                    priceFont: .system(size: 32, weight: .bold, design: .rounded),
                    periodFont: .subheadline
                )
                if let billingNote = product.billingNote {
                    Text(billingNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: PaywallLayout.heroCardMinHeight, alignment: .leading)
        .padding(20)
        .background(cardBackground(cornerRadius: 20, borderWidth: isSelected ? 3 : 2, elevated: true))
    }

    private var standardCard: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(product.title)
                    .font(.headline)
                if let billingNote = product.billingNote {
                    Text(billingNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 8)
            PaywallPriceLabel(
                priceText: product.priceText,
                periodLabel: product.periodLabel,
                priceFont: .headline,
                periodFont: .caption
            )
            .multilineTextAlignment(.trailing)
        }
        .frame(maxWidth: .infinity, minHeight: PaywallLayout.standardCardMinHeight, alignment: .leading)
        .padding(16)
        .background(cardBackground(cornerRadius: 14, borderWidth: isSelected ? 2 : 0, elevated: false))
    }

    @ViewBuilder
    private func cardBackground(cornerRadius: CGFloat, borderWidth: CGFloat, elevated: Bool) -> some View {
        if elevated {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(accentColor, lineWidth: borderWidth)
                }
                .shadow(
                    color: accentColor.opacity(colorScheme == .dark ? 0.08 : 0.2),
                    radius: colorScheme == .dark ? 8 : 16,
                    y: colorScheme == .dark ? 4 : 8
                )
        } else {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay {
                    if borderWidth > 0 {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(accentColor, lineWidth: borderWidth)
                    }
                }
        }
    }
}

// MARK: - Skeleton placeholders

struct PaywallPlanCardSkeleton: View {
    let style: PaywallCardStyle
    @State private var shimmerPhase = false

    var body: some View {
        Group {
            switch style {
            case .hero:
                heroSkeleton
            case .standard:
                standardSkeleton
            }
        }
        .opacity(shimmerPhase ? 0.55 : 1)
        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: shimmerPhase)
        .onAppear { shimmerPhase = true }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var heroSkeleton: some View {
        VStack(alignment: .leading, spacing: 12) {
            skeletonBar(width: 96, height: 22)
            skeletonBar(width: 180, height: 24)
            skeletonBar(width: 140, height: 18)
            skeletonBar(width: 120, height: 34)
        }
        .frame(maxWidth: .infinity, minHeight: PaywallLayout.heroCardMinHeight, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }

    private var standardSkeleton: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                skeletonBar(width: 120, height: 16)
                skeletonBar(width: 88, height: 12)
            }
            Spacer()
            skeletonBar(width: 72, height: 16)
        }
        .frame(maxWidth: .infinity, minHeight: PaywallLayout.standardCardMinHeight, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }

    private func skeletonBar(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2, style: .continuous)
            .fill(Color.primary.opacity(0.08))
            .frame(width: width, height: height)
    }
}

struct PaywallPlansPlaceholder: View {
    var body: some View {
        VStack(spacing: PaywallLayout.cardSpacing) {
            PaywallPlanCardSkeleton(style: .hero)
            ForEach(0..<PaywallLayout.placeholderSupportingCount, id: \.self) { _ in
                PaywallPlanCardSkeleton(style: .standard)
            }
        }
        .frame(minHeight: PaywallLayout.plansBlockMinHeight, alignment: .top)
    }
}
