import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var page = 0

    private let slides: [(title: String, description: String, systemImage: String)] = [
        (L10n.onboardingSlide1Title, L10n.onboardingSlide1Description, "lock.shield.fill"),
        (L10n.onboardingSlide2Title, L10n.onboardingSlide2Description, "key.fill"),
        (L10n.onboardingSlide3Title, L10n.onboardingSlide3Description, "photo.on.rectangle.angled")
    ]

    var body: some View {
        VStack {
            TabView(selection: $page) {
                ForEach(slides.indices, id: \.self) { index in
                    VStack(spacing: 24) {
                        Spacer()
                        Image(systemName: slides[index].systemImage)
                            .font(.system(size: 72))
                            .foregroundStyle(AppColors.brand)
                        Text(slides[index].title)
                            .font(.largeTitle.bold())
                        Text(slides[index].description)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 32)
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button(page == slides.count - 1 ? L10n.onboardingFinish : L10n.onboardingNext) {
                if page < slides.count - 1 {
                    withAnimation { page += 1 }
                } else {
                    coordinator.finishOnboarding()
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
    }
}

struct SetupView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    private var strength: String {
        switch password.count {
        case 0...5: return L10n.setupWeak
        case 6...10: return L10n.setupModerate
        default: return L10n.setupStrong
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                AppNameView()
                    .padding(.top, 40)

                Text(L10n.setupTitle)
                    .font(.title2.bold())

                PasswordField(placeholder: L10n.setupEnterPassword, text: $password)
                PasswordField(placeholder: L10n.setupConfirmPassword, text: $confirmPassword)

                HStack {
                    Text(L10n.setupPasswordStrength)
                    Text(strength)
                        .foregroundStyle(strengthColor)
                }
                .font(.subheadline)

                if !confirmPassword.isEmpty && password != confirmPassword {
                    Text(L10n.setupMismatch)
                        .font(.footnote)
                        .foregroundStyle(AppColors.complementary)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(AppColors.complementary)
                }

                Button(L10n.setupButton) {
                    Task { await createVault() }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(password.isEmpty || password != confirmPassword || isLoading)
            }
            .padding(24)
        }
    }

    private var strengthColor: Color {
        switch password.count {
        case 0...5: return AppColors.complementary
        case 6...10: return AppColors.warning
        default: return AppColors.brand
        }
    }

    private func createVault() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await coordinator.finishSetup(password: password)
        } catch {
            errorMessage = L10n.error
        }
    }
}

struct UnlockView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var config = AppConfig.shared
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            AppNameView()
            Text(L10n.unlockTitle)
                .font(.title2.bold())

            PasswordField(placeholder: L10n.unlockEnterPassword, text: $password)

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(AppColors.complementary)
            }

            Button(L10n.unlockButton) {
                Task { await unlockWithPassword() }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(password.isEmpty || isLoading)

            if config.biometricAuthenticationEnabled && BiometricVaultProtectionHandler().isAvailable {
                Button {
                    Task { await unlockWithBiometric() }
                } label: {
                    Label(L10n.biometricUnlock, systemImage: "faceid")
                }
                .padding(.top, 8)
            }

            Spacer()
        }
        .padding(24)
        .onAppear {
            if config.biometricAuthenticationEnabled && BiometricVaultProtectionHandler().isAvailable {
                Task {
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    await unlockWithBiometric()
                }
            }
        }
    }

    private func unlockWithPassword() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await coordinator.unlock(password: password)
        } catch {
            errorMessage = L10n.unlockWrongPassword
        }
    }

    private func unlockWithBiometric() async {
        do {
            try await coordinator.unlockWithBiometric()
        } catch {
            errorMessage = L10n.error
        }
    }
}
