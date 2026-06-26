import SwiftUI
import UIKit

private enum OnboardingStep {
    case slides
    case paywall
}

struct OnboardingView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var page = 0
    @State private var step: OnboardingStep = .slides

    private var slides: [OnboardingSlide] {
        [
            OnboardingSlide(
                id: 0,
                heroImageName: "intro_panel_1",
                title: L10n.onboardingSlide1Title,
                subtitle: L10n.onboardingSlide1Subtitle,
                bullets: [
                    L10n.onboardingSlide1Bullet1,
                    L10n.onboardingSlide1Bullet2,
                    L10n.onboardingSlide1Bullet3
                ]
            ),
            OnboardingSlide(
                id: 1,
                heroImageName: "intro_panel_2",
                title: L10n.onboardingSlide2Title,
                bullets: [
                    L10n.onboardingSlide2Bullet1,
                    L10n.onboardingSlide2Bullet2,
                    L10n.onboardingSlide2Bullet3
                ]
            ),
            OnboardingSlide(
                id: 2,
                heroImageName: "intro_panel_3",
                title: L10n.onboardingSlide3Title,
                subtitle: L10n.onboardingSlide3Subtitle,
                bullets: [
                    L10n.onboardingSlide3Bullet1,
                    L10n.onboardingSlide3Bullet2,
                    L10n.onboardingSlide3Bullet3
                ]
            ),
            OnboardingSlide(
                id: 3,
                heroImageName: "intro_panel_4",
                title: L10n.onboardingSlide4Title,
                bullets: [
                    L10n.onboardingSlide4Bullet1,
                    L10n.onboardingSlide4Bullet2,
                    L10n.onboardingSlide4Bullet3
                ]
            ),
            OnboardingSlide(
                id: 4,
                heroImageName: "intro_panel_5",
                title: L10n.onboardingSlide5Title,
                bullets: [
                    L10n.onboardingSlide5Bullet1,
                    L10n.onboardingSlide5Bullet2,
                    L10n.onboardingSlide5Bullet3
                ]
            )
        ]
    }

    var body: some View {
        switch step {
        case .slides:
            slidesView
        case .paywall:
            OnboardingPaywallView {
                coordinator.finishOnboarding()
            }
        }
    }

    private var slidesView: some View {
        ZStack {
            AuthBackgroundView()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(slides) { slide in
                        OnboardingSlideView(slide: slide)
                            .tag(slide.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack {
                    Button(L10n.onboardingSkip) {
                        step = .paywall
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("onboarding.skip")

                    Spacer()

                    OnboardingPageIndicator(count: slides.count, current: page)

                    Spacer()

                    Button {
                        if page < slides.count - 1 {
                            HapticFeedback.lightImpact()
                            // Spring slide for onboarding pages so the next card
                            // glides in rather than `withAnimation`'s ease curve.
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                page += 1
                            }
                        } else {
                            // Final "finish" tap is a major milestone — give it
                            // a medium impact so the user feels the weight of
                            // moving from intro into the paywall.
                            HapticFeedback.mediumImpact()
                            step = .paywall
                        }
                    } label: {
                        Text(page == slides.count - 1 ? L10n.onboardingFinish : L10n.onboardingNext)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VaultPalette.primaryDeep)
                    .accessibilityIdentifier(page == slides.count - 1 ? "onboarding.finish" : "onboarding.next")
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
}

struct SetupView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    private var strength: PasswordStrengthBar.PasswordStrength {
        PasswordStrengthBar.PasswordStrength(passwordCount: password.count)
    }

    var body: some View {
        ZStack {
            AuthBackgroundView()

            AuthCenteredScrollContainer {
                HStack(spacing: 0) {
                    Spacer(minLength: 0)
                    AuthGlassCard {
                        AuthFormCardLayout {
                            AuthHeroHeader(subtitle: L10n.setupTitle)
                        } form: {
                            IconPasswordField(placeholder: L10n.setupEnterPassword, text: $password, accessibilityID: "setup.password")
                            IconPasswordField(placeholder: L10n.setupConfirmPassword, text: $confirmPassword, accessibilityID: "setup.confirm")

                            PasswordStrengthBar(strength: strength)

                            if !confirmPassword.isEmpty && password != confirmPassword {
                                Text(L10n.setupMismatch)
                                    .font(.footnote)
                                    .foregroundStyle(VaultPalette.destructive)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.85)
                            }

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.footnote)
                                    .foregroundStyle(VaultPalette.destructive)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.85)
                            }

                            Button {
                                HapticFeedback.mediumImpact()
                                Task { await createVault() }
                            } label: {
                                Text(L10n.setupButton)
                            }
                            .buttonStyle(AuthPrimaryButtonStyle())
                            .disabled(password.isEmpty || password != confirmPassword || isLoading)
                            .accessibilityIdentifier("setup.create")
                        } footer: {
                            EmptyView()
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .overlay {
            if isLoading {
                AuthLoadingOverlay(message: L10n.loading)
            }
        }
    }

    private func createVault() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await coordinator.finishSetup(password: password)
            // Success notification is fired inside `finishSetup` so the haptic
            // is in lockstep with the route transition into the main app.
        } catch {
            HapticFeedback.notification(.error)
            errorMessage = L10n.error
        }
    }
}

struct UnlockView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var config = AppConfig.shared
    @ObservedObject private var unlockAttempts = UnlockAttemptTracker.shared
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var isAuthenticating = false
    @State private var showRecoveryFlow = false
    @State private var authGate = BiometricAuthenticationGate()
    @State private var now: Date = .init()

    private var biometricButtonEnabled: Bool {
        !isAuthenticating && !isLoading && !isBiometricCooldownActive
    }

    var body: some View {
        ZStack {
            AuthBackgroundView()

            AuthCenteredScrollContainer {
                HStack(spacing: 0) {
                    Spacer(minLength: 0)
                    AuthGlassCard {
                        AuthFormCardLayout {
                            AuthHeroHeader(subtitle: L10n.unlockTitle)
                        } form: {
                            IconPasswordField(
                                placeholder: L10n.unlockEnterPassword,
                                text: $password,
                                accessibilityID: "unlock.password"
                            )

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.footnote)
                                    .foregroundStyle(VaultPalette.destructive)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.85)
                                    .accessibilityIdentifier("unlock.error")
                            }

                            Button {
                                HapticFeedback.lightImpact()
                                Task { await unlockWithPassword() }
                            } label: {
                                Text(L10n.unlockButton)
                            }
                            .buttonStyle(AuthPrimaryButtonStyle())
                            .disabled(password.isEmpty || isLoading)
                            .accessibilityIdentifier("unlock.submit")
                        } footer: {
                            VStack(spacing: 8) {
                                if config.biometricAuthenticationEnabled && BiometricVaultProtectionHandler().isAvailable {
                                    Button {
                                        HapticFeedback.lightImpact()
                                        Task { await unlockWithBiometric() }
                                    } label: {
                                        Label(
                                            DeviceCapabilities.biometricUnlockTitle,
                                            systemImage: DeviceCapabilities.biometricSymbolName
                                        )
                                        .symbolEffect(.bounce, value: isAuthenticating)
                                    }
                                    .buttonStyle(.plain)
                                    .foregroundStyle(biometricButtonEnabled ? Color(.label) : Color(.secondaryLabel))
                                    .frame(minWidth: 44, minHeight: 44)
                                    .disabled(!biometricButtonEnabled)
                                }

                                if unlockAttempts.showForgotPassword {
                                    Button {
                                        HapticFeedback.lightImpact()
                                        showRecoveryFlow = true
                                    } label: {
                                        Text(L10n.recoveryForgotPassword)
                                    }
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color(.link))
                                    .frame(minWidth: 44, minHeight: 44)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.9)
                                    .accessibilityIdentifier("unlock.forgotPassword")
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .overlay {
            if isLoading || isAuthenticating {
                AuthLoadingOverlay(message: L10n.loading)
            }
        }
        .vaultSheet(isPresented: $showRecoveryFlow, detents: [.large]) {
            PasswordRecoveryFlowView()
                .environmentObject(coordinator)
        }
        .vaultInfoAlert(
            isPresented: Binding(
                get: { coordinator.leakAttemptAlert != nil },
                set: { if !$0 { coordinator.clearLeakAttemptAlert() } }
            ),
            title: leakAttemptNoticeTitle,
            message: leakAttemptNoticeMessage
        )
        .task(id: biometricAutoPromptTaskID) {
            await runAutoBiometricUnlockIfNeeded()
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { tick in
            now = tick
        }
    }

    /// Changes only when biometric availability toggles, so `.task` does not
    /// restart on unrelated view updates.
    private var biometricAutoPromptTaskID: String {
        "\(config.biometricAuthenticationEnabled)-\(BiometricVaultProtectionHandler().isAvailable)"
    }

    private var leakAttemptNoticeTitle: String {
        switch coordinator.leakAttemptAlert {
        case .screenshot: return L10n.leakAttemptScreenshotTitle
        case .screenRecording: return L10n.leakAttemptScreenRecordingTitle
        case nil: return ""
        }
    }

    private var leakAttemptNoticeMessage: String {
        switch coordinator.leakAttemptAlert {
        case .screenshot: return L10n.leakAttemptScreenshotMessage
        case .screenRecording: return L10n.leakAttemptScreenRecordingMessage
        case nil: return ""
        }
    }

    private func runAutoBiometricUnlockIfNeeded() async {
        guard authGate.claimAutoPrompt() else { return }
        guard config.biometricAuthenticationEnabled, BiometricVaultProtectionHandler().isAvailable else {
            authGate.resetAutoPrompt()
            return
        }
        guard !isBiometricCooldownActive else { return }
        try? await Task.sleep(nanoseconds: 800_000_000)
        guard !Task.isCancelled else { return }
        await unlockWithBiometric(autoTriggered: true)
    }

    private var isBiometricCooldownActive: Bool {
        let handler = BiometricVaultProtectionHandler()
        if handler.isPromptInFlight { return true }
        if let last = BiometricVaultProtectionHandler.lastPromptEndedSnapshot,
           now.timeIntervalSince(last) < 30 {
            return true
        }
        return false
    }

    private func unlockWithPassword() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await coordinator.unlock(password: password)
            HapticFeedback.notification(.success)
        } catch {
            errorMessage = L10n.unlockWrongPassword
            HapticFeedback.notification(.error)
        }
    }

    private func unlockWithBiometric(autoTriggered: Bool = false) async {
        if isAuthenticating || authGate.isAuthenticating {
            return
        }
        if isBiometricCooldownActive {
            if !autoTriggered {
                errorMessage = L10n.unlockRetrySoon
            }
            return
        }

        guard authGate.begin() else { return }
        isAuthenticating = true
        isLoading = true
        defer {
            authGate.end()
            isAuthenticating = false
            isLoading = false
        }

        do {
            try await coordinator.unlockWithBiometric()
        } catch CryptoError.biometricAlreadyInFlight {
            // Another pipeline already owns the system prompt — stay silent.
            return
        } catch {
            authGate.resetAutoPrompt()
            if !autoTriggered {
                errorMessage = L10n.error
            }
        }
    }
}

#Preview("Unlock — Light & Dark") {
    AuthColorSchemePreview {
        UnlockView()
            .environmentObject(AppCoordinator())
    }
}

// MARK: - Preview helper

/// Renders the same view in light and dark mode side-by-side for contrast checks.
private struct AuthColorSchemePreview<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack(spacing: 0) {
            content()
                .preferredColorScheme(.light)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topLeading) {
                    Text("Light")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color(.secondaryLabel))
                        .padding(8)
                }

            Divider()

            content()
                .preferredColorScheme(.dark)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topLeading) {
                    Text("Dark")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color(.secondaryLabel))
                        .padding(8)
                }
        }
    }
}

