import SwiftUI
import SwiftData
import LocalAuthentication

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var config = AppConfig.shared
    @State private var showChangePassword = false
    @State private var showResetConfirm = false
    @State private var showResetPasswordConfirm = false
    @State private var resetPassword = ""
    @State private var showBackupProgress = false
    @State private var backupProgress: Double = 0
    @State private var showBackupResult = false
    @State private var backupResultMessage = ""
    @State private var showRestorePicker = false
    @State private var restoreURL: URL?
    @State private var showRestorePassword = false
    @State private var restorePassword = ""
    @State private var showRestoreProgress = false
    @State private var restoreProgress: Double = 0
    @State private var showRestoreResult = false
    @State private var restoreResultMessage = ""
    @State private var showBackupPassword = false
    @State private var backupPassword = ""

    var body: some View {
        NavigationStack {
            List {
                Section(L10n.categoryApp) {
                    Picker(L10n.appearance, selection: $config.systemDesign) {
                        ForEach(AppThemeMode.allCases) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }
                    Picker(L10n.startPage, selection: $config.galleryStartPage) {
                        ForEach(StartPage.allCases) { page in
                            Text(page.label).tag(page)
                        }
                    }
                }

                Section(L10n.categorySecurity) {
                    Toggle(L10n.allowScreenshots, isOn: $config.securityAllowScreenshots)
                    Button(L10n.changePassword) { showChangePassword = true }
                    if BiometricVaultProtectionHandler().isAvailable {
                        Toggle(L10n.biometricUnlockSetting, isOn: $config.biometricAuthenticationEnabled)
                            .onChange(of: config.biometricAuthenticationEnabled) { _, enabled in
                                Task { await toggleBiometric(enabled) }
                            }
                    } else {
                        Text(L10n.biometricNotAvailable)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Picker(L10n.autoLock, selection: $config.securityLockTimeout) {
                        ForEach(LockTimeout.allCases) { timeout in
                            Text(timeout.label).tag(timeout)
                        }
                    }
                    LabeledContent("拨号器启动码", value: L10n.dialCodeNotAvailable)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    LabeledContent("隐藏应用图标", value: L10n.hideAppNotAvailable)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button(L10n.backup) {
                        showBackupPassword = true
                    }
                    Button("恢复备份") {
                        showRestorePicker = true
                    }
                    Toggle(L10n.deleteImported, isOn: $config.deleteImportedFiles)
                    Toggle(L10n.deleteExported, isOn: $config.deleteExportedFiles)
                    Button(L10n.resetVault, role: .destructive) {
                        resetPassword = ""
                        showResetPasswordConfirm = true
                    }
                } header: {
                    Text(L10n.categoryAdvanced)
                } footer: {
                    Text(L10n.categoryAdvancedSummary)
                }

                Section(L10n.categoryOther) {
                    Link(L10n.feedback, destination: URL(string: "mailto:contact@luban.meogqy.com")!)
                    NavigationLink(L10n.about) {
                        AboutView()
                    }
                }
            }
            .navigationTitle(L10n.settings)
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showChangePassword) {
                ChangePasswordView()
            }
            .alert(L10n.resetVault, isPresented: $showResetConfirm) {
                Button(L10n.resetVault, role: .destructive) {
                    try? coordinator.resetApp(modelContext: modelContext)
                }
                Button(L10n.cancel, role: .cancel) {}
            } message: {
                Text(L10n.resetConfirm)
            }
            .alert("确认密码", isPresented: $showResetPasswordConfirm) {
                SecureField(L10n.password, text: $resetPassword)
                Button(L10n.continue) { confirmReset() }
                Button(L10n.cancel, role: .cancel) {}
            } message: {
                Text("请输入当前密码以确认重置保险库")
            }
            .alert("备份密码", isPresented: $showBackupPassword) {
                SecureField(L10n.password, text: $backupPassword)
                Button(L10n.continue) { createBackup() }
                Button(L10n.cancel, role: .cancel) {}
            }
            .sheet(isPresented: $showBackupProgress) {
                ProcessSheet(
                    title: L10n.backup,
                    progress: backupProgress,
                    status: backupProgress >= 1 ? L10n.finished : L10n.preparing,
                    isFinished: backupProgress >= 1,
                    onClose: { showBackupProgress = false }
                )
            }
            .alert(L10n.backup, isPresented: $showBackupResult) {
                Button(L10n.ok) { showBackupResult = false }
            } message: {
                Text(backupResultMessage)
            }
            .fileImporter(
                isPresented: $showRestorePicker,
                allowedContentTypes: [.zip],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        restoreURL = url
                        showRestorePassword = true
                    }
                case .failure:
                    break
                }
            }
            .alert("恢复备份密码", isPresented: $showRestorePassword) {
                SecureField(L10n.password, text: $restorePassword)
                Button(L10n.continue) { startRestore() }
                Button(L10n.cancel, role: .cancel) {}
            }
            .sheet(isPresented: $showRestoreProgress) {
                ProcessSheet(
                    title: "恢复备份",
                    progress: restoreProgress,
                    status: restoreProgress >= 1 ? L10n.finished : L10n.preparing,
                    isFinished: restoreProgress >= 1,
                    onClose: { showRestoreProgress = false }
                )
            }
            .alert("恢复备份", isPresented: $showRestoreResult) {
                Button(L10n.ok) { showRestoreResult = false }
            } message: {
                Text(restoreResultMessage)
            }
        }
    }

    private func toggleBiometric(_ enabled: Bool) async {
        if enabled {
            guard let session = SessionRepository.shared.session else {
                config.biometricAuthenticationEnabled = false
                return
            }
            do {
                try await VaultService.shared.create(request: .biometric(session: session))
            } catch {
                config.biometricAuthenticationEnabled = false
            }
        } else {
            VaultService.shared.reset(type: .biometric)
        }
    }

    private func createBackup() {
        showBackupProgress = true
        backupProgress = 0
        do {
            let url = try BackupService.shared.createBackup(
                modelContext: modelContext,
                password: backupPassword,
                onProgress: { backupProgress = $0 }
            )
            backupResultMessage = "已生成备份：\(url.lastPathComponent)"
            showBackupResult = true
            let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let root = scene.windows.first?.rootViewController {
                root.present(activityVC, animated: true)
            }
        } catch {
            backupResultMessage = "备份失败：\(error.localizedDescription)"
            showBackupResult = true
            backupProgress = 1
        }
        backupPassword = ""
    }

    private func startRestore() {
        guard let url = restoreURL else { return }
        showRestorePassword = false
        showRestoreProgress = true
        restoreProgress = 0
        let password = restorePassword
        restorePassword = ""

        Task {
            do {
                _ = try BackupService.shared.validateBackup(at: url, password: password)
                try await BackupService.shared.restoreBackup(
                    from: url,
                    password: password,
                    modelContext: modelContext,
                    onProgress: { restoreProgress = $0 }
                )
                restoreResultMessage = "恢复成功"
            } catch {
                restoreResultMessage = "恢复失败：\(error.localizedDescription)"
            }
            showRestoreResult = true
        }
    }

    private func confirmReset() {
        let password = resetPassword
        resetPassword = ""
        Task {
            do {
                _ = try await VaultService.shared.unlock(request: .password(password))
                try? coordinator.resetApp(modelContext: modelContext)
            } catch {
                resetPassword = ""
                showResetPasswordConfirm = false
            }
        }
    }
}

struct ChangePasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PasswordField(placeholder: "当前密码", text: $currentPassword)
                    PasswordField(placeholder: L10n.setupEnterPassword, text: $newPassword)
                    PasswordField(placeholder: L10n.setupConfirmPassword, text: $confirmPassword)
                }
                if let errorMessage {
                    Text(errorMessage).foregroundStyle(AppColors.complementary)
                }
            }
            .navigationTitle(L10n.changePassword)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.continue) { Task { await changePassword() } }
                        .disabled(newPassword != confirmPassword || newPassword.isEmpty)
                }
            }
        }
    }

    private func changePassword() async {
        do {
            _ = try await VaultService.shared.unlock(request: .password(currentPassword))
            VaultService.shared.reset(type: .password)
            try await VaultService.shared.create(request: .password(newPassword))
            let session = try await VaultService.shared.unlock(request: .password(newPassword))
            SessionRepository.shared.setSession(session)
            dismiss()
        } catch {
            errorMessage = L10n.error
        }
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    AppNameView()
                    Text(L10n.aboutTagline)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
            LabeledContent(L10n.version, value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
            Link("隐私政策", destination: URL(string: "https://luban.meogqy.com/privacy")!)
        }
        .navigationTitle(L10n.about)
        .navigationBarTitleDisplayMode(.inline)
    }
}
