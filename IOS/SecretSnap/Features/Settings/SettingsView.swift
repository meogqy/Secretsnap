import SwiftUI
@preconcurrency import SwiftData
import LocalAuthentication

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var config = AppConfig.shared
    @ObservedObject private var subscription = UserSubscriptionManager.shared
    @ObservedObject private var session = SessionRepository.shared
    @State private var showChangePassword = false
    @State private var showResetVault = false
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
    /// URL of the just-completed backup; non-nil only while the
    /// Backup-complete sheet is visible. Used to populate Open in Files and Share actions.
    @State private var lastBackupURL: URL?
    /// Restore flow: which zip are we about to restore from? Either a
    /// user-picked URL (Files app) or a pre-listed `BackupFileEntry`
    /// from the in-app Backups folder.
    @State private var showRestoreSheet = false
    @StateObject private var backupRestoreVM = BackupRestoreViewModel()
    @State private var pendingRestoreEntry: BackupFileEntry?
    @State private var pendingRestoreSource: BackupStorageKind = .local
    @State private var showBackupDestination = false
    @State private var showRestorePurchaseResult = false
    @State private var restorePurchaseMessage = ""
    @State private var showDecoySettings = false
    @State private var showRecoverySettings = false
    @State private var isBiometricAuthenticating = false

    private let settingsGridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    /// Settings grid tiles use left-aligned labels so long translations
    /// wrap naturally inside VaultElevatedCard cells.
    @ViewBuilder
    private func settingsSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(VaultPalette.sectionHeader(for: colorScheme))
                .textCase(.uppercase)
            content()
        }
    }

    private func settingsInlineButton(
        _ title: String,
        id: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(title, action: action)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(VaultPalette.accentPrimary(for: colorScheme))
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier(id)
    }

    private func settingsPickerCard<Content: View>(
        title: String,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        VaultElevatedCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
                content()
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func settingsActionTile(
        title: String,
        systemImage: String,
        detail: String? = nil,
        tint: Color? = nil,
        id: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            settingsTileLabel(
                title: title,
                systemImage: systemImage,
                detail: detail,
                tint: tint ?? VaultPalette.accentPrimary(for: colorScheme)
            )
        }
        .buttonStyle(SettingsTileButtonStyle())
        .accessibilityIdentifier(id)
    }

    private func settingsNavTile<Destination: View>(
        title: String,
        systemImage: String,
        id: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            settingsTileLabel(title: title, systemImage: systemImage)
        }
        .buttonStyle(SettingsTileButtonStyle())
        .simultaneousGesture(TapGesture().onEnded { HapticFeedback.lightImpact() })
        .accessibilityIdentifier(id)
    }

    private func settingsNavTile<Destination: View, Trailing: View>(
        title: String,
        systemImage: String,
        id: String,
        @ViewBuilder destination: () -> Destination,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            settingsTileLabel(title: title, systemImage: systemImage, trailing: trailing)
        }
        .buttonStyle(SettingsTileButtonStyle())
        .simultaneousGesture(TapGesture().onEnded { HapticFeedback.lightImpact() })
        .accessibilityIdentifier(id)
    }

    private func settingsLinkTile(title: String, systemImage: String, url: URL) -> some View {
        Link(destination: url) {
            settingsTileLabel(title: title, systemImage: systemImage)
        }
    }

    private func settingsTileLabel(
        title: String,
        systemImage: String,
        detail: String? = nil,
        tint: Color? = nil
    ) -> some View {
        let resolvedTint = tint ?? VaultPalette.accentPrimary(for: colorScheme)
        return VaultElevatedCard {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: systemImage)
                    .font(.title3)
                    .foregroundStyle(resolvedTint)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(resolvedTint == VaultPalette.destructive ? resolvedTint : VaultPalette.textPrimary(for: colorScheme))
                    .multilineTextAlignment(.leading)
                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                        .lineLimit(2)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
        }
    }

    private func settingsTileLabel<Trailing: View>(
        title: String,
        systemImage: String,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) -> some View {
        VaultElevatedCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    Image(systemName: systemImage)
                        .font(.title3)
                        .foregroundStyle(VaultPalette.accentPrimary(for: colorScheme))
                    Spacer(minLength: 8)
                    trailing()
                }
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
                    .multilineTextAlignment(.leading)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    settingsSection(title: L10n.settingsSubscription) {
                        VaultElevatedCard {
                            VStack(alignment: .leading, spacing: 0) {
                                HStack {
                                    Text(L10n.settingsSubscription)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
                                    Spacer(minLength: 8)
                                    Text(subscription.subscriptionStatusLabel)
                                        .font(.subheadline)
                                        .foregroundStyle(
                                            subscription.isPremium
                                                ? VaultPalette.accentPrimary(for: colorScheme)
                                                : VaultPalette.textSecondary(for: colorScheme)
                                        )
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                }
                                .padding(16)
                                .accessibilityIdentifier("settings.subscription.status")

                                Divider().overlay(VaultPalette.borderSubtle(for: colorScheme))

                                Group {
                                    if subscription.isPremium {
                                        settingsInlineButton(L10n.settingsManageSubscription, id: "settings.row.manageSubscription") {
                                            openAppleSubscriptionManagement()
                                        }
                                    } else {
                                        settingsInlineButton(L10n.settingsUpgradePlan, id: "settings.row.upgradePlan") {
                                            coordinator.showPaywall = true
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)

                                Divider().overlay(VaultPalette.borderSubtle(for: colorScheme))

                                settingsInlineButton(L10n.paywallRestore, id: "settings.row.restorePurchases") {
                                    Task { await restoreSubscriptionPurchases() }
                                }
                                .disabled(subscription.isLoading)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)

                                if !subscription.isPremium {
                                    Divider().overlay(VaultPalette.borderSubtle(for: colorScheme))

                                    Text(L10n.settingsSubscriptionSummary)
                                        .font(.footnote)
                                        .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                                        .padding(16)
                                }
                            }
                        }
                    }
                    .accessibilityIdentifier("settings.section.subscription")

                    settingsSection(title: L10n.categoryApp) {
                        LazyVGrid(columns: settingsGridColumns, spacing: 12) {
                            settingsPickerCard(title: L10n.appearance) {
                                Picker(L10n.appearance, selection: $config.systemDesign) {
                                    ForEach(AppThemeMode.allCases) { mode in
                                        Text(mode.label).tag(mode)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .tint(VaultPalette.accentPrimary(for: colorScheme))
                            }
                            settingsPickerCard(title: L10n.startPage) {
                                Picker(L10n.startPage, selection: $config.galleryStartPage) {
                                    ForEach(StartPage.allCases) { page in
                                        Text(page.label).tag(page)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .tint(VaultPalette.accentPrimary(for: colorScheme))
                            }
                        }
                    }

                    if !session.isDecoySession {
                        settingsSection(title: L10n.categorySecurity) {
                            LazyVGrid(columns: settingsGridColumns, spacing: 12) {
                                settingsActionTile(
                                    title: L10n.changePassword,
                                    systemImage: "key.fill",
                                    id: "settings.row.changePassword"
                                ) {
                                    HapticFeedback.lightImpact()
                                    showChangePassword = true
                                }
                                settingsActionTile(
                                    title: L10n.recoveryTitle,
                                    systemImage: "lifepreserver.fill",
                                    detail: PasswordRecoveryService.shared.isConfigured
                                        ? L10n.decoyPasswordConfigured
                                        : L10n.decoyPasswordNotConfigured,
                                    id: "settings.row.recovery"
                                ) {
                                    HapticFeedback.lightImpact()
                                    showRecoverySettings = true
                                }
                                settingsActionTile(
                                    title: L10n.decoyPassword,
                                    systemImage: "theatermasks.fill",
                                    detail: VaultService.shared.isDecoyConfigured
                                        ? L10n.decoyPasswordConfigured
                                        : L10n.decoyPasswordNotConfigured,
                                    id: "settings.row.decoy"
                                ) {
                                    guard !PremiumFeatureGate.intercept(.decoyPassword, coordinator: coordinator) else { return }
                                    HapticFeedback.lightImpact()
                                    showDecoySettings = true
                                }
                                settingsNavTile(
                                    title: L10n.intrusionAlert,
                                    systemImage: "eye.trianglebadge.exclamationmark.fill",
                                    id: "settings.row.intrusion"
                                ) {
                                    IntrusionAlertSettingsView()
                                } trailing: {
                                    SettingsFeatureStatus(isOn: config.securityIntrusionAlertEnabled)
                                }
                                settingsNavTile(
                                    title: L10n.emergencyLock,
                                    systemImage: "bolt.shield.fill",
                                    id: "settings.row.emergency"
                                ) {
                                    EmergencyLockSettingsView()
                                } trailing: {
                                    SettingsFeatureStatus(isOn: config.securityEmergencyLockEnabled)
                                }
                            }

                            VaultElevatedCard {
                                VStack(alignment: .leading, spacing: 14) {
                                    if BiometricVaultProtectionHandler().isAvailable {
                                        Toggle(DeviceCapabilities.biometricSettingTitle, isOn: $config.biometricAuthenticationEnabled)
                                            .tint(VaultPalette.primary)
                                            .disabled(isBiometricAuthenticating)
                                            .onChange(of: config.biometricAuthenticationEnabled) { _, enabled in
                                                if enabled {
                                                    HapticFeedback.mediumImpact()
                                                } else {
                                                    HapticFeedback.notification(.warning)
                                                }
                                                Task { await toggleBiometric(enabled) }
                                            }
                                    } else {
                                        Text(L10n.biometricNotAvailable)
                                            .font(.footnote)
                                            .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                                    }

                                    Divider().overlay(VaultPalette.borderSubtle(for: colorScheme))

                                    HStack {
                                        Text(L10n.autoLock)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
                                        Spacer()
                                        Picker(L10n.autoLock, selection: $config.securityLockTimeout) {
                                            ForEach(LockTimeout.allCases) { timeout in
                                                Text(timeout.label).tag(timeout)
                                            }
                                        }
                                        .labelsHidden()
                                        .pickerStyle(.menu)
                                        .tint(VaultPalette.accentPrimary(for: colorScheme))
                                    }
                                }
                                .padding(16)
                            }
                        }

                        settingsSection(title: L10n.categoryAdvanced) {
                            LazyVGrid(columns: settingsGridColumns, spacing: 12) {
                                settingsNavTile(
                                    title: L10n.privateTransferReceive,
                                    systemImage: "dot.radiowaves.left.and.right",
                                    id: "settings.row.privateTransferReceive"
                                ) {
                                    PrivateTransferView(
                                        entryMode: UITestLaunchSupport.disableTransferAutoStart
                                            ? .manual : .receiverOnAppear
                                    )
                                }
                                settingsActionTile(
                                    title: L10n.backup,
                                    systemImage: "externaldrive.fill.badge.plus",
                                    id: "settings.row.backup"
                                ) {
                                    guard !PremiumFeatureGate.intercept(.backupRestore, coordinator: coordinator) else { return }
                                    HapticFeedback.lightImpact()
                                    showBackupPassword = true
                                }
                                settingsActionTile(
                                    title: L10n.restoreBackup,
                                    systemImage: "arrow.triangle.2.circlepath",
                                    id: "settings.row.restore"
                                ) {
                                    guard !PremiumFeatureGate.intercept(.backupRestore, coordinator: coordinator) else { return }
                                    HapticFeedback.lightImpact()
                                    backupRestoreVM.reload()
                                    showRestoreSheet = true
                                }
                                settingsActionTile(
                                    title: L10n.resetVault,
                                    systemImage: "trash.fill",
                                    tint: VaultPalette.destructive,
                                    id: "settings.row.resetVault"
                                ) {
                                    HapticFeedback.notification(.warning)
                                    showResetVault = true
                                }
                            }

                            Text(L10n.categoryAdvancedSummary)
                                .font(.footnote)
                                .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                        }
                    }

                    settingsSection(title: L10n.videoSection) {
                        VaultElevatedCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Toggle(L10n.videoMute, isOn: $config.imageViewerMuteVideoPlayer)
                                    .tint(VaultPalette.primary)
                                Toggle(L10n.videoLoop, isOn: $config.imageViewerLoopVideos)
                                    .tint(VaultPalette.primary)

                                Divider().overlay(VaultPalette.borderSubtle(for: colorScheme))

                                HStack {
                                    Text(L10n.playbackSpeed)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
                                    Spacer()
                                    Picker(L10n.playbackSpeed, selection: $config.imageViewerPlaybackSpeed) {
                                        Text("0.25x").tag(Float(0.25))
                                        Text("0.5x").tag(Float(0.5))
                                        Text("1x").tag(Float(1.0))
                                        Text("1.5x").tag(Float(1.5))
                                        Text("2x").tag(Float(2.0))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.menu)
                                    .tint(VaultPalette.accentPrimary(for: colorScheme))
                                }

                                Text(L10n.videoVolumeHint)
                                    .font(.footnote)
                                    .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                            }
                            .padding(16)
                        }
                    }

                    settingsSection(title: L10n.categoryOther) {
                        LazyVGrid(columns: settingsGridColumns, spacing: 12) {
                            settingsLinkTile(
                                title: L10n.feedback,
                                systemImage: "envelope.fill",
                                url: URL(string: "mailto:contact@secretsnap.app")!
                            )
                            settingsNavTile(
                                title: L10n.about,
                                systemImage: "info.circle.fill",
                                id: "settings.row.about"
                            ) {
                                AboutView()
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .vaultMainTabBarScrollInset()
            .background(VaultPalette.surfaceBackground(for: colorScheme))
            .navigationTitle(L10n.settings)
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier("settings.root")
            .refreshOnLocaleChange()
            .vaultSheet(isPresented: $showChangePassword, detents: [.large]) {
                ChangePasswordView()
            }
            .vaultSheet(isPresented: $showDecoySettings, detents: [.large]) {
                NavigationStack {
                    DecoyPasswordSettingsView()
                }
            }
            .vaultSheet(isPresented: $showRecoverySettings, detents: [.large]) {
                NavigationStack {
                    SecurityRecoverySetupView()
                }
            }
            .vaultSheet(isPresented: $showBackupPassword, detents: [.medium]) {
                PasswordEntrySheet(
                    title: L10n.backupPasswordTitle,
                    message: L10n.backupPasswordMessage,
                    confirmTitle: L10n.continue,
                    password: $backupPassword,
                    accessibilityRoot: "settings.sheet.backupPassword",
                    onConfirm: {
                        showBackupPassword = false
                        showBackupDestination = true
                    }
                )
            }
            .vaultSheet(isPresented: $showBackupDestination, detents: [.medium, .large]) {
                BackupDestinationSheet(
                    onSelect: { destination in
                        showBackupDestination = false
                        createBackup(destination: destination)
                    },
                    onCancel: { showBackupDestination = false }
                )
            }
            .vaultModalOverlay(isPresented: $showBackupProgress, backdrop: .processingDim) {
                BackupProgressSheet(
                    progress: backupProgress,
                    lastURL: lastBackupURL,
                    onRestoreThisBackup: { url in
                        showBackupProgress = false
                        backupProgress = 0
                        let canonical = BackupService.shared.canonicalBackupURL(forFileName: url.lastPathComponent)
                        pendingRestoreEntry = BackupFileEntry(
                            url: canonical,
                            modifiedAt: Date(),
                            size: BackupService.shared.backupEntrySize(at: canonical),
                            storage: .local
                        )
                        pendingRestoreSource = .local
                        restoreURL = nil
                        showRestorePassword = true
                    },
                    onClose: {
                        showBackupProgress = false
                        backupProgress = 0
                    }
                )
            }
            .vaultInfoAlert(
                isPresented: $showBackupResult,
                title: L10n.backup,
                message: backupResultMessage
            )
            .vaultSheet(isPresented: $showResetVault, detents: [.large]) {
                ResetVaultSheet(isPresented: $showResetVault) {
                    try coordinator.resetApp(modelContext: modelContext)
                }
            }
            .fileImporter(
                isPresented: $showRestorePicker,
                allowedContentTypes: [.zip],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        do {
                            pendingRestoreEntry = nil
                            restoreURL = try BackupService.shared.importExternalBackup(from: url)
                            showRestorePassword = true
                        } catch {
                            restoreResultMessage = L10n.restoreFailed(error.localizedDescription)
                            showRestoreResult = true
                        }
                    }
                case .failure:
                    break
                }
            }
            .vaultSheet(isPresented: $showRestoreSheet, detents: [.large]) {
                BackupRestorePickerSheet(
                    viewModel: backupRestoreVM,
                    onPickInApp: { preparedURL, source in
                        showRestoreSheet = false
                        pendingRestoreEntry = nil
                        pendingRestoreSource = source
                        restoreURL = preparedURL
                        showRestorePassword = true
                    },
                    onPickFromFiles: {
                        showRestoreSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            showRestorePicker = true
                        }
                    },
                    onClose: { showRestoreSheet = false }
                )
            }
            .vaultSheet(isPresented: $showRestorePassword, detents: [.medium]) {
                PasswordEntrySheet(
                    title: L10n.restorePasswordTitle,
                    message: L10n.restorePasswordMessage,
                    confirmTitle: L10n.continue,
                    password: $restorePassword,
                    accessibilityRoot: "settings.sheet.restorePassword",
                    onConfirm: {
                        showRestorePassword = false
                        startRestore()
                    }
                )
            }
            .vaultModalOverlay(isPresented: $showRestoreProgress, backdrop: .processingDim) {
                VaultDialogKit.processingOverlay(
                    title: L10n.restoreProgressTitle,
                    subtitle: L10n.assetTaskPreparing,
                    progress: restoreProgress,
                    detail: restoreProgress >= 1 ? L10n.finished : L10n.preparing,
                    allowsCancel: false
                )
            }
            .vaultInfoAlert(
                isPresented: $showRestoreResult,
                title: L10n.restoreBackup,
                message: restoreResultMessage
            )
            .vaultInfoAlert(
                isPresented: $showRestorePurchaseResult,
                title: L10n.paywallRestore,
                message: restorePurchaseMessage
            )
            .vaultInfoAlert(
                isPresented: Binding(
                    get: { subscription.lastError != nil },
                    set: { if !$0 { subscription.lastError = nil } }
                ),
                title: L10n.error,
                message: subscription.lastError ?? ""
            )
            .task {
                await subscription.refreshStatus()
            }
            .onAppear {
                if UITestLaunchSupport.showRestorePasswordSheet {
                    showRestorePassword = true
                }
            }
        }
    }

    private func openAppleSubscriptionManagement() {
        guard let url = URL(string: "https://apps.apple.com/account/subscriptions") else { return }
        UIApplication.shared.open(url)
    }

    private func restoreSubscriptionPurchases() async {
        let restored = await subscription.restorePurchases()
        restorePurchaseMessage = restored
            ? L10n.settingsRestoreSuccess
            : L10n.settingsRestoreNotFound
        showRestorePurchaseResult = true
    }

    private func toggleBiometric(_ enabled: Bool) async {
        guard !isBiometricAuthenticating else { return }
        guard !BiometricVaultProtectionHandler().isPromptInFlight else { return }

        isBiometricAuthenticating = true
        defer { isBiometricAuthenticating = false }

        if enabled {
            guard let session = SessionRepository.shared.session else {
                config.biometricAuthenticationEnabled = false
                return
            }
            do {
                try await VaultService.shared.create(request: .biometric(session: session))
            } catch CryptoError.biometricAlreadyInFlight {
                config.biometricAuthenticationEnabled = false
            } catch {
                config.biometricAuthenticationEnabled = false
            }
        } else {
            VaultService.shared.reset(type: .biometric)
        }
    }

    private func createBackup(destination: BackupStorageKind) {
        showBackupProgress = true
        backupProgress = 0
        lastBackupURL = nil
        Task { @MainActor in
            do {
                let url = try await BackupService.shared.createBackup(
                    destination: destination,
                    modelContext: modelContext,
                    password: backupPassword,
                    onProgress: { value in
                        backupProgress = value
                    }
                )
                lastBackupURL = url
                backupProgress = 1
            } catch {
                backupProgress = 1
                backupResultMessage = L10n.backupFailed(error.localizedDescription)
                showBackupResult = true
            }
            backupPassword = ""
        }
    }

    private func startRestore() {
        showRestorePassword = false
        showRestoreProgress = true
        restoreProgress = 0
        let password = restorePassword
        restorePassword = ""

        Task { @MainActor in
            do {
                let url: URL
                if let entry = pendingRestoreEntry {
                    url = try await BackupService.shared.resolveRestoreURL(
                        for: entry,
                        source: pendingRestoreSource
                    )
                } else if let cached = restoreURL {
                    url = try BackupService.shared.resolveLocalBackupURLForRestore(cached)
                } else {
                    showRestoreProgress = false
                    return
                }
                pendingRestoreEntry = nil
                restoreURL = url

                let entries = try BackupService.shared.loadValidatedBackupEntries(
                    from: url,
                    password: password
                )
                try await BackupService.shared.restoreBackup(
                    from: url,
                    password: password,
                    modelContext: modelContext,
                    prefetchedEntries: entries,
                    onProgress: { value in
                        restoreProgress = value
                    }
                )
                restoreProgress = 1
                // Let the bar reach 100% before closing the blocking overlay.
                try? await Task.sleep(nanoseconds: 350_000_000)
                showRestoreProgress = false
                restoreResultMessage = L10n.restoreSuccess
                showRestoreResult = true
            } catch {
                showRestoreProgress = false
                restoreProgress = 0
                restoreResultMessage = L10n.restoreFailed(error.localizedDescription)
                showRestoreResult = true
            }
        }
    }
}

private struct SettingsTileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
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
            ScrollView {
                VStack(spacing: 16) {
                    IconPasswordField(placeholder: L10n.currentPassword, text: $currentPassword)
                    IconPasswordField(placeholder: L10n.setupEnterPassword, text: $newPassword)
                    IconPasswordField(placeholder: L10n.setupConfirmPassword, text: $confirmPassword)

                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(VaultPalette.destructive)
                            .font(.footnote)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(20)
            }
            .navigationTitle(L10n.changePassword)
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier("settings.sheet.changePassword")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                        .accessibilityIdentifier("settings.sheet.changePassword.cancel")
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
            let (newSession, newScope) = try await VaultService.shared.unlock(request: .password(newPassword))
            SessionRepository.shared.setSession(newSession, scope: newScope)
            PasswordVaultProtectionHandler.migrateVerifierIfNeeded(vmk: newSession.vmk)
            dismiss()
        } catch {
            errorMessage = L10n.error
        }
    }
}

// MARK: - Backup progress sheet
//
// Inherits the visual language of `VaultDialogKit.successCard` and
// `VaultDialogKit.processingOverlay` (used by the rest of the app),
// and adds explicit Open in Files + Share actions when the backup
// succeeds. The earlier version used system `.borderedProminent` /
// `.bordered` buttons inside a default-chrome NavigationStack, which
// looked like a separate iOS action sheet pasted on top of the
// settings page — visually inconsistent with every other SecretSnap
// modal. Now the sheet uses the unified `VaultSheetMetrics` card,
// `ModalButtonStyle` buttons and the same dim/blur backdrop as the
// restore + processing overlays.
private struct BackupProgressSheet: View {
    let progress: Double
    let lastURL: URL?
    var onRestoreThisBackup: ((URL) -> Void)?
    let onClose: () -> Void

    private var isFinished: Bool { progress >= 1 }

    var body: some View {
        Group {
            if isFinished, let url = lastURL {
                finishedCard(for: url)
            } else {
                processingCard
            }
        }
        .padding()
    }

    private var processingCard: some View {
        VaultDialogKit.processingOverlay(
            title: L10n.backup,
            subtitle: L10n.assetTaskPreparing,
            progress: progress,
            detail: isFinished ? L10n.finished : L10n.preparing,
            allowsCancel: false
        )
    }

    private func finishedCard(for url: URL) -> some View {
        VaultSheetMetrics.standard.applyCard(to:
            VStack(spacing: VaultSheetMetrics.standard.sectionSpacing) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(VaultPalette.primaryDeep)
                    // Bounce seal on the URL change so re-render keeps the
                    // celebratory feel each time a different backup is shown.
                    .symbolEffect(.bounce.up.byLayer, value: url)

                Text(L10n.backupSaved)
                    .font(.headline)
                    .multilineTextAlignment(.center)

                Text(L10n.backupLocation(url.lastPathComponent))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: VaultSheetMetrics.standard.buttonSpacing) {
                    if let onRestoreThisBackup {
                        Button {
                            onRestoreThisBackup(url)
                        } label: {
                            Label(L10n.restoreBackup, systemImage: "arrow.triangle.2.circlepath")
                        }
                        .buttonStyle(ModalButtonStyle(role: .primary))
                        .accessibilityIdentifier("settings.sheet.backupProgress.restore")
                    }

                    Button {
                        presentShareSheet(for: url)
                    } label: {
                        Label(L10n.shareBackup, systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(ModalButtonStyle(role: onRestoreThisBackup == nil ? .primary : .secondary))
                    .accessibilityIdentifier("settings.sheet.backupProgress.share")

                    if BackupService.shared.isBackupExposedToFilesApp(url) {
                        Button {
                            openInFiles(url: url)
                        } label: {
                            Label(L10n.openInFiles, systemImage: "folder")
                        }
                        .buttonStyle(ModalButtonStyle(role: .secondary))
                        .accessibilityIdentifier("settings.sheet.backupProgress.openInFiles")
                    }

                    Button(L10n.close, role: .cancel, action: onClose)
                        .buttonStyle(ModalButtonStyle(role: .secondary))
                        .accessibilityIdentifier("settings.sheet.backupProgress.close")
                }
            }
        )
    }

    private func presentShareSheet(for url: URL) {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            // Find the topmost presented controller so we don't present
            // a share sheet on top of the progress sheet (which iOS
            // will silently dismiss and looks like a flash to the user).
            var top: UIViewController = root
            while let presented = top.presentedViewController {
                top = presented
            }
            top.present(activityVC, animated: true)
        }
    }

    private func openInFiles(url: URL) {
        // Open the parent folder (Backups/) in the system Files app.
        // The trick: iOS exposes the `shareddocuments://` URL scheme
        // that asks the Files app to deep-link to a path inside the
        // caller's sandbox. Converting our `file:///var/mobile/...`
        // absolute URL by replacing the scheme works for any
        // sub-directory (Documents/, Documents/Backups/, etc.).
        //
        // Reference: https://developer.apple.com/forums/thread/765329
        // and wcoder's write-up. This must run from the foreground
        // (we are) and the path must be inside the app's own sandbox
        // (Backups/ is, so this is safe).
        let absolute = url.deletingLastPathComponent().absoluteString
        let shared = absolute.replacingOccurrences(of: "file://", with: "shareddocuments://")
        guard let sharedURL = URL(string: shared) else {
            // Fall back to a copy-to-clipboard hint so the user can
            // navigate to the folder manually if the scheme is ever
            // rejected.
            UIPasteboard.general.string = url.deletingLastPathComponent().path
            return
        }
        UIApplication.shared.open(sharedURL, options: [:]) { success in
            if !success {
                // Files app may refuse if the path no longer matches
                // an exposed location (e.g. iCloud Drive-only devices
                // with no local Documents). Fall back to the share
                // sheet so the user can still get to the file.
                DispatchQueue.main.async {
                    let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let root = scene.windows.first?.rootViewController {
                        var top: UIViewController = root
                        while let presented = top.presentedViewController {
                            top = presented
                        }
                        top.present(activityVC, animated: true)
                    }
                }
            }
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
            LegalWebLink(title: L10n.paywallTerms, page: .terms)
            LegalWebLink(title: L10n.paywallPrivacy, page: .privacy)
        }
        .navigationTitle(L10n.about)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("settings.about")
    }
}
