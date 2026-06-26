import SwiftUI
import UIKit

// MARK: - Unified modal style

struct VaultSheetMetrics {
    static let standard = VaultSheetMetrics()

    let background: Material = .regularMaterial
    let cornerRadius: CGFloat = 20
    let shadowColor = Color.black.opacity(0.1)
    let shadowRadius: CGFloat = 20
    let shadowX: CGFloat = 0
    let shadowY: CGFloat = 10
    let borderOpacity: CGFloat = 0.18
    let cardPadding: CGFloat = 24
    let maxCardWidth: CGFloat = 360
    let sectionSpacing: CGFloat = 20
    let buttonSpacing: CGFloat = 12
    let buttonCornerRadius: CGFloat = 12
    let buttonMinHeight: CGFloat = 50
    /// Processing-state dim only — never use elsewhere.
    let processingDimOpacity: CGFloat = 0.3

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    func applyCard(to content: some View, material: Material? = nil) -> some View {
        content
            .padding(cardPadding)
            .frame(maxWidth: maxCardWidth)
            .background((material ?? background), in: cardShape)
            .overlay {
                cardShape.strokeBorder(VaultPalette.cardBorder, lineWidth: 1)
            }
            .shadow(color: shadowColor, radius: shadowRadius, x: shadowX, y: shadowY)
    }
}

// MARK: - Modal button styles

struct ModalButtonStyle: ButtonStyle {
    enum Role {
        case primary
        case secondary
        case destructive
    }

    let role: Role
    @ScaledMetric(relativeTo: .headline) private var minHeight: CGFloat = 50

    /// Spring matches `PrimaryButtonStyle` for visual consistency across
    /// all primary CTAs in the app (modal confirm, full-width buttons, etc).
    private let pressSpring: Animation = .spring(response: 0.22, dampingFraction: 0.72)

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(
            cornerRadius: VaultSheetMetrics.standard.buttonCornerRadius,
            style: .continuous
        )

        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .foregroundStyle(foregroundColor)
            .background(backgroundColor, in: shape)
            .overlay {
                if role == .secondary {
                    shape.strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                }
            }
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(pressSpring, value: configuration.isPressed)
            .contentShape(Rectangle())
    }

    private var backgroundColor: Color {
        switch role {
        case .primary: return VaultPalette.primaryDeep
        case .secondary: return Color(.secondarySystemBackground)
        case .destructive: return Color.red.opacity(0.92)
        }
    }

    private var foregroundColor: Color {
        switch role {
        case .primary, .destructive: return .white
        case .secondary: return .primary
        }
    }
}

// MARK: - Processing dim mask (0.3 — factory-owned, never inline)

/// Sibling backdrop layer for `.processing` tasks. Do not embed inside cards.
struct VaultOverlayDimmer: View {
    var onTap: (() -> Void)? = nil

    var body: some View {
        Color.black.opacity(VaultSheetMetrics.standard.processingDimOpacity)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture { onTap?() }
    }
}

// MARK: - Overlay container (mask + card are siblings)

enum VaultOverlayBackdrop {
    case processingDim
    case blur
}

struct VaultOverlayContainer<Card: View>: View {
    let backdrop: VaultOverlayBackdrop
    var onBackdropTap: (() -> Void)? = nil
    @ViewBuilder let card: () -> Card

    var body: some View {
        ZStack {
            backdropLayer
                .zIndex(0)

            VStack {
                Spacer(minLength: 0)
                card()
                    .padding(.horizontal, 28)
                Spacer(minLength: 0)
            }
            .zIndex(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
    }

    @ViewBuilder
    private var backdropLayer: some View {
        switch backdrop {
        case .processingDim:
            VaultOverlayDimmer(onTap: onBackdropTap)
        case .blur:
            SnapBackdropBlur()
                .ignoresSafeArea()
                .allowsHitTesting(onBackdropTap != nil)
                .onTapGesture { onBackdropTap?() }
        }
    }
}

/// SwiftUI-native dynamic blur used by modal overlay backdrops.
///
/// Uses `.ultraThinMaterial` so the system controls the exact blur radius and
/// translucency per color scheme / Dynamic Island / vibrancy context. The
/// previous `UIBlurEffect(style: .systemThinMaterial) + alpha = 0.92` hack
/// flattened the system-managed Material into a single dim plate, breaking
/// the iOS 18 live-blur effect.
struct SnapBackdropBlur: View {
    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
    }
}

// MARK: - Factory

enum VaultDialogKit {
    @ViewBuilder
    private static func modalTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .multilineTextAlignment(.center)
    }

    @ViewBuilder
    private static func modalMessage(_ text: String) -> some View {
        if !text.isEmpty {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private static func modalActionRow(
        cancelTitle: String,
        confirmTitle: String,
        isDestructive: Bool = false,
        accessibilityRoot: String? = nil,
        onCancel: @escaping () -> Void,
        onConfirm: @escaping () -> Void
    ) -> some View {
        HStack(spacing: VaultSheetMetrics.standard.buttonSpacing) {
            if let accessibilityRoot {
                Button(cancelTitle, action: onCancel)
                    .buttonStyle(ModalButtonStyle(role: .secondary))
                    .accessibilityIdentifier("\(accessibilityRoot).cancel")
                Button(confirmTitle, action: onConfirm)
                    .buttonStyle(ModalButtonStyle(role: isDestructive ? .destructive : .primary))
                    .accessibilityIdentifier("\(accessibilityRoot).confirm")
            } else {
                Button(cancelTitle, action: onCancel)
                    .buttonStyle(ModalButtonStyle(role: .secondary))
                Button(confirmTitle, action: onConfirm)
                    .buttonStyle(ModalButtonStyle(role: isDestructive ? .destructive : .primary))
            }
        }
    }

    @ViewBuilder
    private static func modalPrimaryAction(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(ModalButtonStyle(role: .primary))
    }

    @ViewBuilder
    static func decisionAlert(
        title: String,
        message: String,
        cancelTitle: String,
        confirmTitle: String,
        isDestructive: Bool = false,
        accessibilityRoot: String? = nil,
        onCancel: @escaping () -> Void,
        onConfirm: @escaping () -> Void
    ) -> some View {
        let card = VStack(spacing: VaultSheetMetrics.standard.sectionSpacing) {
            modalTitle(title)
            modalMessage(message)
            modalActionRow(
                cancelTitle: cancelTitle,
                confirmTitle: confirmTitle,
                isDestructive: isDestructive,
                accessibilityRoot: accessibilityRoot,
                onCancel: onCancel,
                onConfirm: onConfirm
            )
        }
        if let accessibilityRoot {
            VaultSheetMetrics.standard.applyCard(to: card)
                .accessibilityIdentifier(accessibilityRoot)
        } else {
            VaultSheetMetrics.standard.applyCard(to: card)
        }
    }

    @ViewBuilder
    static func infoAlert(
        title: String,
        message: String,
        buttonTitle: String,
        onDismiss: @escaping () -> Void
    ) -> some View {
        VaultSheetMetrics.standard.applyCard(to:
            VStack(spacing: VaultSheetMetrics.standard.sectionSpacing) {
                modalTitle(title)
                modalMessage(message)
                modalPrimaryAction(buttonTitle, action: onDismiss)
            }
        )
    }

    @ViewBuilder
    static func textInputAlert(
        title: String,
        placeholder: String,
        text: Binding<String>,
        cancelTitle: String,
        confirmTitle: String,
        accessibilityRoot: String? = nil,
        onCancel: @escaping () -> Void,
        onConfirm: @escaping () -> Void
    ) -> some View {
        let card = VStack(spacing: VaultSheetMetrics.standard.sectionSpacing) {
            modalTitle(title)

            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .accessibilityIdentifier(accessibilityRoot.map { "\($0).name" } ?? placeholder)

            HStack(spacing: VaultSheetMetrics.standard.buttonSpacing) {
                Button(cancelTitle, action: onCancel)
                    .buttonStyle(ModalButtonStyle(role: .secondary))
                    .accessibilityIdentifier(accessibilityRoot.map { "\($0).cancel" } ?? cancelTitle)

                Button(confirmTitle, action: onConfirm)
                    .buttonStyle(ModalButtonStyle(role: .primary))
                    .disabled(text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier(accessibilityRoot.map { "\($0).confirm" } ?? confirmTitle)
            }
        }
        if let accessibilityRoot {
            VaultSheetMetrics.standard.applyCard(to: card)
                .accessibilityIdentifier(accessibilityRoot)
        } else {
            VaultSheetMetrics.standard.applyCard(to: card)
        }
    }

    @ViewBuilder
    static func successCard(
        title: String,
        message: String,
        confirmTitle: String,
        onConfirm: @escaping () -> Void
    ) -> some View {
        VaultSheetMetrics.standard.applyCard(to:
            VStack(spacing: VaultSheetMetrics.standard.sectionSpacing) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(VaultPalette.primaryDeep)
                    .symbolEffect(.bounce.up.byLayer, value: title)

                modalTitle(title)
                modalMessage(message)
                modalPrimaryAction(confirmTitle, action: onConfirm)
            }
        )
    }

    @ViewBuilder
    static func failedCard(
        title: String,
        message: String,
        confirmTitle: String,
        onConfirm: @escaping () -> Void
    ) -> some View {
        VaultSheetMetrics.standard.applyCard(to:
            VStack(spacing: VaultSheetMetrics.standard.sectionSpacing) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(VaultPalette.warning)

                modalTitle(title)
                modalMessage(message)
                modalPrimaryAction(confirmTitle, action: onConfirm)
            }
        )
    }

    @ViewBuilder
    static func processingOverlay(
        title: String,
        subtitle: String,
        progress: Double,
        detail: String,
        allowsCancel: Bool,
        onCancel: (() -> Void)? = nil,
        onMinimize: (() -> Void)? = nil
    ) -> some View {
        VaultSheetMetrics.standard.applyCard(to:
            VStack(spacing: VaultSheetMetrics.standard.sectionSpacing) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.headline.weight(.semibold))
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if let onMinimize {
                        Button(action: onMinimize) {
                            Image(systemName: "arrow.down.right.and.arrow.up.left")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(8)
                                .background(Color.primary.opacity(0.06), in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                VaultShimmerProgressBar(progress: CGFloat(progress))

                HStack {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    Spacer()
                    Text("\(Int(progress * 100))%")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(VaultPalette.primaryDeep)
                }

                if allowsCancel, let onCancel {
                    Button(L10n.cancel, role: .cancel, action: onCancel)
                        .buttonStyle(ModalButtonStyle(role: .secondary))
                }
            }
        )
    }

    @ViewBuilder
    static func minimizedProgressPill(
        progress: Double,
        title: String,
        subtitle: String,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                VaultShimmerProgressBar(progress: CGFloat(progress))
                    .frame(width: 72, height: 6)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption.weight(.semibold))
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                Text("\(Int(progress * 100))%")
                    .font(.caption.weight(.bold).monospacedDigit())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(VaultSheetMetrics.standard.background, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(VaultPalette.primary.opacity(0.35), lineWidth: 1)
            }
            .shadow(
                color: VaultSheetMetrics.standard.shadowColor,
                radius: 12,
                x: VaultSheetMetrics.standard.shadowX,
                y: 6
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Shimmer progress bar

struct VaultShimmerProgressBar: View {
    let progress: CGFloat
    @State private var shimmerOffset: CGFloat = -1

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let fillWidth = max(0, width * progress)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(0.08))

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [VaultPalette.primary.opacity(0.75), VaultPalette.primary, VaultPalette.primaryDeep],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: fillWidth)
                    .overlay {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(0.55), .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: fillWidth * 0.45)
                            .offset(x: shimmerOffset * fillWidth)
                            .blendMode(.screen)
                    }
                    .clipShape(Capsule())
            }
        }
        .frame(height: 8)
        .onAppear {
            withAnimation(.linear(duration: 1.35).repeatForever(autoreverses: false)) {
                shimmerOffset = 1.2
            }
        }
    }
}

// MARK: - Presentation extensions

extension View {
    func vaultModalOverlay<Modal: View>(
        isPresented: Binding<Bool>,
        backdrop: VaultOverlayBackdrop = .blur,
        onBackdropTap: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Modal
    ) -> some View {
        overlay {
            if isPresented.wrappedValue {
                VaultOverlayContainer(backdrop: backdrop, onBackdropTap: onBackdropTap, card: content)
                    .refreshOnLocaleChange()
                    .zIndex(999)
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: isPresented.wrappedValue)
    }

    func vaultDecisionAlert(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        cancelTitle: String = L10n.cancel,
        confirmTitle: String,
        isDestructive: Bool = false,
        accessibilityRoot: String? = nil,
        onCancel: (() -> Void)? = nil,
        onConfirm: @escaping () -> Void
    ) -> some View {
        vaultModalOverlay(isPresented: isPresented, backdrop: .blur) {
            VaultDialogKit.decisionAlert(
                title: title,
                message: message,
                cancelTitle: cancelTitle,
                confirmTitle: confirmTitle,
                isDestructive: isDestructive,
                accessibilityRoot: accessibilityRoot,
                onCancel: {
                    isPresented.wrappedValue = false
                    onCancel?()
                },
                onConfirm: {
                    isPresented.wrappedValue = false
                    onConfirm()
                }
            )
        }
    }

    func vaultInfoAlert(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        buttonTitle: String = L10n.ok,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        vaultModalOverlay(isPresented: isPresented, backdrop: .blur) {
            VaultDialogKit.infoAlert(
                title: title,
                message: message,
                buttonTitle: buttonTitle,
                onDismiss: {
                    isPresented.wrappedValue = false
                    onDismiss?()
                }
            )
        }
    }

    func vaultTextInputAlert(
        isPresented: Binding<Bool>,
        title: String,
        placeholder: String,
        text: Binding<String>,
        cancelTitle: String = L10n.cancel,
        confirmTitle: String,
        accessibilityRoot: String? = nil,
        onConfirm: @escaping () -> Void,
        onCancel: (() -> Void)? = nil
    ) -> some View {
        vaultModalOverlay(isPresented: isPresented, backdrop: .blur) {
            VaultDialogKit.textInputAlert(
                title: title,
                placeholder: placeholder,
                text: text,
                cancelTitle: cancelTitle,
                confirmTitle: confirmTitle,
                accessibilityRoot: accessibilityRoot,
                onCancel: {
                    isPresented.wrappedValue = false
                    onCancel?()
                },
                onConfirm: {
                    isPresented.wrappedValue = false
                    onConfirm()
                }
            )
        }
    }

    func vaultSheet<Content: View>(
        isPresented: Binding<Bool>,
        onDismiss: (() -> Void)? = nil,
        detents: Set<PresentationDetent> = [.medium, .large],
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss) {
            content()
                .refreshOnLocaleChange()
                .presentationBackground(VaultSheetMetrics.standard.background)
                .presentationCornerRadius(VaultSheetMetrics.standard.cornerRadius)
                .presentationDragIndicator(.visible)
                .presentationDetents(detents)
        }
    }

    func vaultSheet<Item: Identifiable, Content: View>(
        item: Binding<Item?>,
        onDismiss: (() -> Void)? = nil,
        detents: Set<PresentationDetent> = [.medium, .large],
        @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        sheet(item: item, onDismiss: onDismiss) { value in
            content(value)
                .refreshOnLocaleChange()
                .presentationBackground(VaultSheetMetrics.standard.background)
                .presentationCornerRadius(VaultSheetMetrics.standard.cornerRadius)
                .presentationDragIndicator(.visible)
                .presentationDetents(detents)
        }
    }
}
