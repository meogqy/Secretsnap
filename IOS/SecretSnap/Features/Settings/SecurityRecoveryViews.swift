import SwiftUI

// MARK: - Settings: configure recovery

struct SecurityRecoverySetupView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var recovery = RecoverySetupModel.shared

    var body: some View {
        Form {
            Section {
                Picker(L10n.recoveryQuestion, selection: $recovery.preset) {
                    ForEach(SecurityQuestionPreset.allCases) { preset in
                        Text(preset.label).tag(preset)
                    }
                }
                if recovery.preset == .custom {
                    TextField(L10n.recoveryCustomQuestionPlaceholder, text: $recovery.customQuestion)
                }
            }

            Section(L10n.recoveryAnswer) {
                SecureField(L10n.recoveryAnswerPlaceholder, text: $recovery.answer)
                SecureField(L10n.recoveryConfirmAnswer, text: $recovery.confirmAnswer)
            }

            Section {
                TextField(L10n.recoveryRescueEmailPlaceholder, text: $recovery.rescueEmail)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } header: {
                Text(L10n.recoveryRescueEmailOptional)
            } footer: {
                Text(L10n.recoveryRescueEmailHint)
            }

            if let error = recovery.errorMessage {
                Section {
                    Text(error).foregroundStyle(VaultPalette.destructive).font(.footnote)
                }
            }

            Section {
                if recovery.isConfigured {
                    Button(L10n.recoveryUpdate, action: { Task { await recovery.save() } })
                        .disabled(!recovery.canSubmit || recovery.isWorking)
                    Button(L10n.recoveryRemove, role: .destructive) {
                        recovery.showRemoveConfirm = true
                    }
                } else {
                    Button(L10n.recoverySave, action: { Task { await recovery.save() } })
                        .disabled(!recovery.canSubmit || recovery.isWorking)
                }
            }

            Section {
                Label(L10n.recoverySecurityWarning, systemImage: "exclamationmark.shield.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(L10n.recoveryTitle)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("settings.security.recovery")
        .onAppear { recovery.loadExistingQuestion() }
        .vaultDecisionAlert(
            isPresented: $recovery.showRemoveConfirm,
            title: L10n.recoveryRemove,
            message: L10n.recoveryRemoveConfirm,
            confirmTitle: L10n.delete,
            isDestructive: true,
            onConfirm: {
                PasswordRecoveryService.shared.removeRecovery()
                recovery.resetForm()
                dismiss()
            }
        )
        .vaultInfoAlert(
            isPresented: $recovery.showSuccess,
            title: L10n.recoverySaveSuccess,
            message: "",
            onDismiss: { dismiss() }
        )
    }
}

@MainActor
final class RecoverySetupModel: ObservableObject {
    static let shared = RecoverySetupModel()

    @Published var preset: SecurityQuestionPreset = .firstPet
    @Published var customQuestion = ""
    @Published var answer = ""
    @Published var confirmAnswer = ""
    @Published var rescueEmail = ""
    @Published var errorMessage: String?
    @Published var isWorking = false
    @Published var showRemoveConfirm = false
    @Published var showSuccess = false

    var isConfigured: Bool { PasswordRecoveryService.shared.isConfigured }

    var canSubmit: Bool {
        !answer.isEmpty && answer == confirmAnswer && (preset != .custom || !customQuestion.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    func loadExistingQuestion() {
        if let q = PasswordRecoveryService.shared.configuredQuestion {
            customQuestion = q
        }
    }

    func resetForm() {
        answer = ""
        confirmAnswer = ""
        rescueEmail = ""
        errorMessage = nil
    }

    func save() async {
        guard let vmk = SessionRepository.shared.session?.vmk else {
            errorMessage = L10n.sessionRequired
            return
        }
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            try PasswordRecoveryService.shared.configure(
                preset: preset,
                customQuestion: customQuestion,
                answer: answer,
                rescueEmail: rescueEmail,
                vmk: vmk
            )
            resetForm()
            showSuccess = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Unlock: forgot password flow

struct PasswordRecoveryFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var coordinator: AppCoordinator

    @State private var step: Step = .answer
    @State private var answer = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    @State private var isWorking = false
    @State private var recoveredVMK: Data?

    private enum Step {
        case answer
        case newPassword
    }

    private var isConfigured: Bool { PasswordRecoveryService.shared.isConfigured }
    private var lockoutSeconds: Int { PasswordRecoveryService.shared.lockoutRemainingSeconds() }

    @ViewBuilder
    private var recoveryStepContent: some View {
        if !isConfigured {
            notConfiguredView
        } else if lockoutSeconds > 0 {
            lockoutView
        } else if step == .answer {
            answerStep
        } else {
            newPasswordStep
        }
    }

    var body: some View {
        NavigationStack {
            recoveryStepContent
            .navigationTitle(L10n.recoveryForgotPassword)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                        .accessibilityIdentifier("unlock.recoveryFlow.cancel")
                }
            }
        }
        .accessibilityIdentifier("unlock.recoveryFlow")
    }

    private var notConfiguredView: some View {
        ContentUnavailableView {
            Label(L10n.recoveryNotConfiguredTitle, systemImage: "questionmark.key.fill")
        } description: {
            Text(L10n.recoveryNotConfiguredMessage)
        } actions: {
            Text(L10n.recoverySecurityWarning)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    private var lockoutView: some View {
        ContentUnavailableView {
            Label(L10n.recoveryTemporarilyLocked, systemImage: "lock.fill")
        } description: {
            Text(L10n.recoveryLockout((lockoutSeconds + 59) / 60))
        }
    }

    private var answerStep: some View {
        Form {
            Section {
                Text(PasswordRecoveryService.shared.configuredQuestion ?? "")
                    .font(.headline)
            } header: {
                Text(L10n.recoveryQuestion)
            }

            Section {
                SecureField(L10n.recoveryAnswerPlaceholder, text: $answer)
            }

            if PasswordRecoveryService.shared.hasRescueEmail {
                Section {
                    Text(L10n.recoveryRescueEmailConfigured)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if let errorMessage {
                Section {
                    Text(errorMessage).foregroundStyle(VaultPalette.destructive).font(.footnote)
                }
            }

            Section {
                Button(L10n.continue) { verifyAnswer() }
                    .disabled(answer.isEmpty || isWorking)
            }

            Section {
                Text(L10n.recoverySecurityWarning)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var newPasswordStep: some View {
        Form {
            Section(L10n.recoverySetNewPassword) {
                SecureField(L10n.setupEnterPassword, text: $newPassword)
                SecureField(L10n.setupConfirmPassword, text: $confirmPassword)
                PasswordStrengthBar(strength: .init(passwordCount: newPassword.count))
            }

            if let errorMessage {
                Section {
                    Text(errorMessage).foregroundStyle(VaultPalette.destructive).font(.footnote)
                }
            }

            Section {
                Button(L10n.recoveryResetPassword) {
                    Task { await resetPassword() }
                }
                .disabled(newPassword.isEmpty || newPassword != confirmPassword || isWorking)
            }
        }
    }

    private func verifyAnswer() {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            let vmk = try PasswordRecoveryService.shared.recoverVMK(answer: answer)
            recoveredVMK = vmk
            step = .newPassword
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func resetPassword() async {
        guard let vmk = recoveredVMK else { return }
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            try await coordinator.resetPasswordAfterRecovery(vmk: vmk, newPassword: newPassword)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
