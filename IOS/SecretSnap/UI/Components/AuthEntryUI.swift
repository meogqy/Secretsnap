import SwiftUI

// MARK: - Decorative background (blurred photo-grid motif)

struct AuthBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            LinearGradient(
                colors: backgroundGradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            GeometryReader { geo in
                let columns = 3
                let rows = 4
                let cellW = geo.size.width / CGFloat(columns + 1)
                let cellH = geo.size.height / CGFloat(rows + 2)

                ZStack {
                    ForEach(0..<(columns * rows), id: \.self) { index in
                        let col = index % columns
                        let row = index / columns
                        let x = cellW * 0.6 + CGFloat(col) * cellW * 1.05
                        let y = cellH * 0.5 + CGFloat(row) * cellH * 1.02
                        let tint = tileColor(index: index)

                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(tint)
                            .frame(width: cellW * 0.92, height: cellH * 0.88)
                            .position(x: x, y: y)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .blur(radius: 26)
                .opacity(colorScheme == .dark ? 0.35 : 0.55)
            }
            .ignoresSafeArea()
        }
    }

    private var backgroundGradientColors: [Color] {
        let accent = VaultPalette.primary.opacity(colorScheme == .dark ? 0.10 : 0.14)
        return [
            Color(.systemBackground),
            Color(.secondarySystemBackground).opacity(colorScheme == .dark ? 0.85 : 0.55),
            accent
        ]
    }

    private func tileColor(index: Int) -> Color {
        let palette: [Color] = [
            VaultPalette.primary.opacity(colorScheme == .dark ? 0.22 : 0.40),
            VaultPalette.primaryDeep.opacity(colorScheme == .dark ? 0.18 : 0.32),
            VaultPalette.primary.opacity(colorScheme == .dark ? 0.14 : 0.24),
            Color(.secondarySystemFill),
            Color(.tertiarySystemFill)
        ]
        return palette[index % palette.count]
    }
}

struct AuthGlassCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    @ScaledMetric(relativeTo: .body) private var cardPadding: CGFloat = AuthFormMetrics.cardPadding
    @ScaledMetric(relativeTo: .body) private var cardMaxWidth: CGFloat = 440

    var body: some View {
        content()
            .padding(cardPadding)
            .frame(maxWidth: cardMaxWidth)
            .background {
                RoundedRectangle(cornerRadius: AuthFormMetrics.cardCornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay {
                        RoundedRectangle(cornerRadius: AuthFormMetrics.cardCornerRadius, style: .continuous)
                            .strokeBorder(Color(.separator), lineWidth: 1)
                    }
                    .shadow(color: Color(.label).opacity(0.08), radius: 16, y: 8)
            }
    }
}

enum AuthFormMetrics {
    /// Auth card rhythm — generous vertical breathing room.
    static let cardPadding: CGFloat = 32
    static let cardCornerRadius: CGFloat = 28
    static let scrollHorizontalPadding: CGFloat = 20
    static let scrollVerticalPadding: CGFloat = 32

    static let heroBlockHeight: CGFloat = 128
    static let heroImageSize: CGFloat = 96
    static let heroGlowSize: CGFloat = 118
    static let badgeSize: CGFloat = 36

    static let iconToTitleSpacing: CGFloat = 16
    static let titleToSubtitleSpacing: CGFloat = 6
    static let headerToFormSpacing: CGFloat = 32
    static let formActionSpacing: CGFloat = 22
    static let footerTopSpacing: CGFloat = 20

    static let fieldCornerRadius: CGFloat = 16
    static let fieldHorizontalPadding: CGFloat = 18
    static let fieldVerticalPadding: CGFloat = 18
    static let primaryButtonMinHeight: CGFloat = 54

    /// Backward-compatible alias for setup/unlock form stacks.
    static let sectionSpacing: CGFloat = formActionSpacing
}

struct AuthHeroHeader: View {
    var subtitle: String

    @ScaledMetric(relativeTo: .body) private var heroBlockHeight: CGFloat = AuthFormMetrics.heroBlockHeight
    @ScaledMetric(relativeTo: .body) private var heroImageSize: CGFloat = AuthFormMetrics.heroImageSize
    @ScaledMetric(relativeTo: .body) private var heroGlowSize: CGFloat = AuthFormMetrics.heroGlowSize
    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = AuthFormMetrics.badgeSize

    var body: some View {
        VStack(spacing: AuthFormMetrics.iconToTitleSpacing) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [VaultPalette.primary.opacity(0.28), .clear],
                            center: .center,
                            startRadius: 4,
                            endRadius: heroGlowSize * 0.5
                        )
                    )
                    .frame(width: heroGlowSize, height: heroGlowSize)

                Image("UnlockSealHero")
                    .resizable()
                    .scaledToFit()
                    .frame(width: heroImageSize, height: heroImageSize)
                    .shadow(color: VaultPalette.primaryDeep.opacity(0.2), radius: 8, y: 4)

                Image("BrandMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: badgeSize, height: badgeSize)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .offset(x: 8, y: 8)
                    .shadow(radius: 3, y: 1)
            }
            .frame(width: heroImageSize, height: heroImageSize)
            .frame(maxWidth: .infinity)
            .frame(height: heroBlockHeight, alignment: .top)

            VStack(spacing: AuthFormMetrics.titleToSubtitleSpacing) {
                AppNameView(useSemanticForeground: true)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)

                Text(subtitle)
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(.secondaryLabel))
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// Luban Lock card layout: centered header block, then form controls with explicit vertical rhythm.
struct AuthFormCardLayout<Header: View, Form: View, Footer: View>: View {
    @ViewBuilder var header: () -> Header
    @ViewBuilder var form: () -> Form
    @ViewBuilder var footer: () -> Footer

    var body: some View {
        VStack(spacing: 0) {
            header()

            VStack(alignment: .leading, spacing: AuthFormMetrics.formActionSpacing) {
                form()
            }
            .padding(.top, AuthFormMetrics.headerToFormSpacing)

            footer()
                .padding(.top, AuthFormMetrics.footerTopSpacing)
        }
    }
}

/// Primary action styling scoped to auth screens — taller tap target and softer vertical rhythm.
struct AuthPrimaryButtonStyle: ButtonStyle {
    @ScaledMetric(relativeTo: .headline) private var vPad: CGFloat = 16
    @ScaledMetric(relativeTo: .headline) private var hPad: CGFloat = 20
    @Environment(\.isEnabled) private var isEnabled

    private let pressSpring: Animation = .spring(response: 0.22, dampingFraction: 0.72)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .frame(maxWidth: .infinity, minHeight: AuthFormMetrics.primaryButtonMinHeight)
            .padding(.horizontal, hPad)
            .padding(.vertical, vPad)
            .background(VaultPalette.primaryDeep)
            .foregroundStyle(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: AuthFormMetrics.fieldCornerRadius, style: .continuous))
            .opacity(buttonOpacity(isPressed: configuration.isPressed, isEnabled: isEnabled))
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(pressSpring, value: configuration.isPressed)
            .contentShape(Rectangle())
    }

    private func buttonOpacity(isPressed: Bool, isEnabled: Bool) -> Double {
        if !isEnabled { return 0.45 }
        return isPressed ? 0.88 : 1
    }
}

/// Vertically centers auth card content when the screen is taller than the form.
struct AuthCenteredScrollContainer<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content()
                    .padding(.horizontal, AuthFormMetrics.scrollHorizontalPadding)
                    .padding(.vertical, AuthFormMetrics.scrollVerticalPadding)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: proxy.size.height, alignment: .center)
            }
        }
    }
}

// MARK: - Password field with leading lock icon and show/hide toggle

struct IconPasswordField: View {
    let placeholder: String
    @Binding var text: String
    var accessibilityID: String?
    @State private var isRevealed = false
    @FocusState private var isFocused: Bool

    @ScaledMetric(relativeTo: .body) private var hPadding: CGFloat = AuthFormMetrics.fieldHorizontalPadding
    @ScaledMetric(relativeTo: .body) private var vPadding: CGFloat = AuthFormMetrics.fieldVerticalPadding

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .font(.body)
                .foregroundStyle(isFocused ? VaultPalette.primaryDeep : Color(.secondaryLabel))
                .accessibilityHidden(true)

            Group {
                if isRevealed {
                    TextField("", text: $text, prompt: passwordPrompt)
                        .textContentType(.password)
                        .foregroundStyle(Color(.label))
                        .focused($isFocused)
                } else {
                    SecureField("", text: $text, prompt: passwordPrompt)
                        .textContentType(.password)
                        .foregroundStyle(Color(.label))
                        .focused($isFocused)
                }
            }
            .accessibilityIdentifier(accessibilityID ?? placeholder)
            .animation(.spring(response: 0.28, dampingFraction: 0.85), value: isRevealed)
            .frame(minHeight: 28)

            Button {
                isRevealed.toggle()
            } label: {
                Image(systemName: isRevealed ? "eye.slash.fill" : "eye.fill")
                    .font(.body)
                    .foregroundStyle(Color(.secondaryLabel))
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isRevealed ? L10n.accessibilityHidePassword : L10n.accessibilityShowPassword)
        }
        .padding(.horizontal, hPadding)
        .padding(.vertical, vPadding)
        .background(
            isFocused
                ? VaultPalette.primary.opacity(0.08)
                : Color(.tertiarySystemGroupedBackground)
        )
        .clipShape(RoundedRectangle(cornerRadius: AuthFormMetrics.fieldCornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AuthFormMetrics.fieldCornerRadius, style: .continuous)
                .strokeBorder(
                    isFocused ? VaultPalette.primaryDeep : Color(.separator),
                    lineWidth: isFocused ? 2 : 1
                )
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: isFocused)
    }

    private var passwordPrompt: Text {
        Text(placeholder)
            .foregroundStyle(Color(.secondaryLabel))
    }
}

// MARK: - Auth loading overlay

struct AuthLoadingOverlay: View {
    let message: String

    var body: some View {
        ZStack {
            Color.black.opacity(0.22)
                .ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView()
                    .controlSize(.large)
                Text(message)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color(.label))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 22)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

// MARK: - Password strength bar (setup)

struct PasswordStrengthBar: View {
    let strength: PasswordStrength

    enum PasswordStrength {
        case weak, moderate, strong

        init(passwordCount: Int) {
            switch passwordCount {
            case 0...5: self = .weak
            case 6...10: self = .moderate
            default: self = .strong
            }
        }

        var label: String {
            switch self {
            case .weak: return L10n.setupWeak
            case .moderate: return L10n.setupModerate
            case .strong: return L10n.setupStrong
            }
        }

        var filledSegments: Int {
            switch self {
            case .weak: return 1
            case .moderate: return 2
            case .strong: return 3
            }
        }

        var color: Color {
            switch self {
            case .weak: return VaultPalette.destructive
            case .moderate: return VaultPalette.warning
            case .strong: return VaultPalette.primary
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.setupPasswordStrength)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(strength.label)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(strength.color)
            }
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(index < strength.filledSegments ? strength.color : Color.primary.opacity(0.12))
                        .frame(height: 6)
                }
            }
        }
    }
}

// MARK: - Onboarding slide

struct OnboardingSlide: Identifiable {
    let id: Int
    let heroImageName: String
    let title: String
    var subtitle: String?
    let bullets: [String]
}

struct OnboardingSlideView: View {
    let slide: OnboardingSlide

    // Use GeometryReader-driven spacing so the hero image and the text block
    // keep a consistent visual ratio on SE (4.7") up to 17 Pro Max (6.9"),
    // and so a 4-line French bullet list still breathes instead of colliding
    // with the image above.
    private let heroMaxWidth: CGFloat = 300
    private let heroMaxHeight: CGFloat = 260
    private let heroTitleGap: CGFloat = 24
    private let titleBulletGap: CGFloat = 16
    private let horizontalInset: CGFloat = 24

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer(minLength: 16)

                Image(slide.heroImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(
                        // Cap hero size relative to the screen height so it
                        // scales down naturally on iPhone SE and doesn't
                        // dominate the Pro Max.
                        maxWidth: min(heroMaxWidth, geo.size.width - 48),
                        maxHeight: min(heroMaxHeight, geo.size.height * 0.36)
                    )
                    .shadow(color: VaultPalette.primaryDeep.opacity(0.1), radius: 12, y: 6)
                    .padding(.bottom, heroTitleGap)

                Text(slide.title)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, horizontalInset)
                    .padding(.bottom, titleBulletGap)

                VStack(alignment: .leading, spacing: 12) {
                    GuideList(subtitle: slide.subtitle, bullets: slide.bullets)
                }
                .padding(.horizontal, ArchiveUIStyle.Guide.horizontalInset)

                Spacer(minLength: 16)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .accessibilityIdentifier(String(format: "onboarding.slide.%02d", slide.id + 1))
    }
}

struct OnboardingPageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? VaultPalette.primaryDeep : Color.primary.opacity(0.15))
                    .frame(width: index == current ? 22 : 8, height: 8)
                    // Spring for the onboarding page indicator so the active
                    // dot glides rather than slides linearly.
                    .animation(.spring(response: 0.32, dampingFraction: 0.78), value: current)
            }
        }
    }
}
