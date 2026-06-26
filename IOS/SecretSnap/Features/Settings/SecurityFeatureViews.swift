import SwiftUI
import AVFoundation

// MARK: - Emergency lock settings

struct EmergencyLockSettingsView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var config = AppConfig.shared

    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                        .font(.system(size: 56))
                        .foregroundStyle(VaultPalette.primary)
                        .symbolRenderingMode(.hierarchical)
                        .padding(.top, 8)
                    Text(L10n.emergencyLockFlipTitle)
                        .font(.headline)
                    Text(L10n.emergencyLockDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .listRowBackground(Color.clear)
            }

            Section {
                if DeviceCapabilities.isDeviceMotionAvailable {
                    Toggle(L10n.emergencyLockEnable, isOn: emergencyLockBinding)
                } else {
                    HStack {
                        Text(L10n.emergencyLockEnable)
                        Spacer()
                        Text(L10n.off)
                            .foregroundStyle(.secondary)
                    }
                }
            } footer: {
                Text(
                    DeviceCapabilities.isDeviceMotionAvailable
                        ? L10n.emergencyLockFooter
                        : L10n.emergencyLockUnavailable
                )
            }
        }
        .navigationTitle(L10n.emergencyLock)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("settings.security.emergency")
    }

    private var emergencyLockBinding: Binding<Bool> {
        Binding(
            get: { config.securityEmergencyLockEnabled },
            set: { newValue in
                if newValue, PremiumFeatureGate.intercept(.emergencyLock, coordinator: coordinator) {
                    return
                }
                // Disabling emergency lock weakens the vault's physical
                // protection — communicate that with a warning tap.
                HapticFeedback.notification(.warning)
                config.securityEmergencyLockEnabled = newValue
            }
        )
    }
}

// MARK: - Intrusion alert settings

struct IntrusionAlertSettingsView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var config = AppConfig.shared
    @ObservedObject private var service = IntrusionAlertService.shared
    @State private var showCameraDeniedAlert = false
    @State private var isTestingCapture = false
    @State private var testMessage: String?
    @State private var testMessageIsError = false

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.intrusionAlertWhatTitle)
                        .font(.headline)
                    Text(L10n.intrusionAlertDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section {
                Toggle(L10n.intrusionAlertEnable, isOn: intrusionAlertBinding)
                    .onChange(of: config.securityIntrusionAlertEnabled) { _, enabled in
                        if enabled {
                            Task { await ensureCameraForIntrusion() }
                        }
                    }

                if config.securityIntrusionAlertEnabled {
                    Button(L10n.intrusionAlertTestCapture) {
                        Task { await runTestCapture() }
                    }
                    .disabled(isTestingCapture)

                    if let testMessage {
                        Text(testMessage)
                            .font(.footnote)
                            .foregroundStyle(testMessageIsError ? .red : .secondary)
                    }
                }
            } footer: {
                Text(
                    DeviceCapabilities.isFrontCameraAvailable
                        ? L10n.intrusionAlertFooter
                        : L10n.intrusionAlertNoFrontCamera
                )
            }

            if config.securityIntrusionAlertEnabled {
                Section {
                    NavigationLink {
                        IntrusionRecordListView()
                    } label: {
                        HStack {
                            Text(L10n.intrusionAlertHistory)
                            Spacer()
                            Text("\(service.records.count)")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(L10n.intrusionAlert)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("settings.security.intrusion")
        .vaultInfoAlert(
            isPresented: $showCameraDeniedAlert,
            title: L10n.intrusionAlertCameraRequiredTitle,
            message: L10n.intrusionAlertCameraRequiredMessage
        )
        .onAppear {
            service.reloadRecords()
            service.performLaunchMaintenance()
        }
    }

    private var intrusionAlertBinding: Binding<Bool> {
        Binding(
            get: { config.securityIntrusionAlertEnabled },
            set: { newValue in
                if newValue, PremiumFeatureGate.intercept(.intrusionCapture, coordinator: coordinator) {
                    return
                }
                // Same rationale as emergency lock — disabling security
                // protection warrants a warning haptic.
                HapticFeedback.notification(.warning)
                config.securityIntrusionAlertEnabled = newValue
            }
        )
    }

    private func ensureCameraForIntrusion() async {
        let granted = await service.requestCameraAccessIfNeeded()
        if !granted {
            config.securityIntrusionAlertEnabled = false
            showCameraDeniedAlert = true
        }
    }

    private func runTestCapture() async {
        isTestingCapture = true
        defer { isTestingCapture = false }
        testMessageIsError = false

        guard await service.requestCameraAccessIfNeeded() else {
            config.securityIntrusionAlertEnabled = false
            showCameraDeniedAlert = true
            return
        }

        let gotPhoto = await service.recordTestAttempt()
        service.reloadRecords()
        if gotPhoto {
            testMessage = L10n.intrusionAlertTestSuccess
        } else {
            testMessage = L10n.intrusionAlertTestFailed
            testMessageIsError = true
        }
    }
}

struct IntrusionRecordListView: View {
    @ObservedObject private var service = IntrusionAlertService.shared
    @State private var showClearAllConfirm = false

    var body: some View {
        Group {
            if service.records.isEmpty {
                ContentUnavailableView(
                    L10n.intrusionAlertEmptyTitle,
                    systemImage: "person.crop.circle.badge.checkmark",
                    description: Text(L10n.intrusionAlertEmptyMessage)
                )
            } else {
                List {
                    ForEach(service.records) { record in
                        NavigationLink {
                            IntrusionRecordDetailView(record: record)
                        } label: {
                            HStack(spacing: 12) {
                                IntrusionThumbnail(record: record)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(record.capturedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.subheadline)
                                    Text(record.hasPhoto ? L10n.intrusionAlertAttempt : L10n.intrusionAlertAttemptNoPhoto)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteRecords)
                }
            }
        }
        .navigationTitle(L10n.intrusionAlertHistory)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !service.records.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.intrusionAlertClearAll, role: .destructive) {
                        showClearAllConfirm = true
                    }
                }
            }
        }
        .vaultDecisionAlert(
            isPresented: $showClearAllConfirm,
            title: L10n.intrusionAlertClearAll,
            message: L10n.intrusionAlertClearAllConfirm,
            confirmTitle: L10n.intrusionAlertClearAll,
            isDestructive: true,
            onConfirm: { service.deleteAll() }
        )
        .onAppear {
            service.reloadRecords()
            service.performLaunchMaintenance()
        }
    }

    private func deleteRecords(at offsets: IndexSet) {
        service.delete(at: offsets)
    }
}

private struct IntrusionRecordDetailView: View {
    let record: IntrusionRecord
    @State private var image: UIImage?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else if record.hasPhoto {
                    ProgressView()
                        .frame(height: 240)
                } else {
                    ContentUnavailableView(
                        L10n.intrusionAlertPhotoUnavailable,
                        systemImage: "camera.fill",
                        description: Text(L10n.intrusionAlertPhotoUnavailableHint)
                    )
                    .frame(height: 240)
                }
                LabeledContent(L10n.intrusionAlertTime, value: record.capturedAt.formatted(date: .complete, time: .standard))
            }
            .padding()
        }
        .navigationTitle(L10n.intrusionAlertDetail)
        .navigationBarTitleDisplayMode(.inline)
        .task { loadImage() }
    }

    private func loadImage() {
        guard let url = record.imageURL,
              let data = try? Data(contentsOf: url) else { return }
        image = UIImage(data: data)
    }
}

private struct IntrusionThumbnail: View {
    let record: IntrusionRecord
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color(.secondarySystemGroupedBackground)
                    .overlay {
                        Image(systemName: record.hasPhoto ? "person.fill" : "exclamationmark.camera")
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .frame(width: 52, height: 52)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .task { loadImage() }
    }

    private func loadImage() {
        guard let url = record.imageURL,
              let data = try? Data(contentsOf: url) else { return }
        image = UIImage(data: data)
    }
}

// MARK: - Decoy password settings

struct DecoyPasswordSettingsView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var showSetSheet = false
    @State private var showChangeSheet = false
    @State private var showRemoveConfirm = false
    @State private var successMessage: String?
    @State private var errorMessage: String?

    private var isConfigured: Bool {
        VaultService.shared.isDecoyConfigured
    }

    private func requirePro(_ action: () -> Void) {
        guard !PremiumFeatureGate.intercept(.decoyPassword, coordinator: coordinator) else { return }
        action()
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    Image(systemName: "theatermasks.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(VaultPalette.primary)
                        .symbolRenderingMode(.hierarchical)
                        .padding(.top, 8)
                    Text(L10n.decoyPassword)
                        .font(.headline)
                    Text(L10n.decoyPasswordSummary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .listRowBackground(Color.clear)
            }

            Section {
                HStack {
                    Text(L10n.decoyPasswordStatus)
                    Spacer()
                    Text(isConfigured ? L10n.decoyPasswordConfigured : L10n.decoyPasswordNotConfigured)
                        .foregroundStyle(.secondary)
                }

                if isConfigured {
                    Button(L10n.decoyPasswordChange) { requirePro { showChangeSheet = true } }
                    Button(L10n.decoyPasswordRemove, role: .destructive) {
                        requirePro { showRemoveConfirm = true }
                    }
                } else {
                    Button(L10n.decoyPasswordSet) { requirePro { showSetSheet = true } }
                }
            } footer: {
                if isConfigured {
                    Text(L10n.decoyPasswordSetSuccess)
                }
            }
        }
        .navigationTitle(L10n.decoyPassword)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("settings.security.decoy")
        .vaultSheet(isPresented: $showSetSheet, detents: [.large]) {
            DecoyPasswordEntrySheet(mode: .set) { result in
                handleSetResult(result)
            }
        }
        .vaultSheet(isPresented: $showChangeSheet, detents: [.large]) {
            DecoyPasswordEntrySheet(mode: .change) { result in
                handleChangeResult(result)
            }
        }
        .vaultDecisionAlert(
            isPresented: $showRemoveConfirm,
            title: L10n.decoyPasswordRemove,
            message: L10n.decoyPasswordRemoveConfirm,
            confirmTitle: L10n.delete,
            isDestructive: true,
            onConfirm: { removeDecoyPassword() }
        )
        .vaultInfoAlert(
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            ),
            title: L10n.error,
            message: errorMessage ?? "",
            onDismiss: { errorMessage = nil }
        )
        .vaultInfoAlert(
            isPresented: Binding(
                get: { successMessage != nil },
                set: { if !$0 { successMessage = nil } }
            ),
            title: successMessage ?? L10n.decoyPasswordSetSuccess,
            message: "",
            onDismiss: { successMessage = nil }
        )
    }

    private func handleSetResult(_ result: Result<Void, Error>) {
        switch result {
        case .success:
            successMessage = L10n.decoyPasswordSetSuccess
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }

    private func handleChangeResult(_ result: Result<Void, Error>) {
        switch result {
        case .success:
            successMessage = L10n.decoyPasswordSetSuccess
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }

    private func removeDecoyPassword() {
        VaultService.shared.reset(type: .decoyPassword)
    }
}

private struct DecoyPasswordEntrySheet: View {
    enum Mode {
        case set
        case change
    }

    let mode: Mode
    let onComplete: (Result<Void, Error>) -> Void

    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.dismiss) private var dismiss
    @State private var currentPassword = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    @State private var isWorking = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if mode == .change {
                        IconPasswordField(placeholder: L10n.decoyPasswordCurrent, text: $currentPassword)
                    }
                    IconPasswordField(
                        placeholder: mode == .change ? L10n.decoyPasswordNew : L10n.decoyPasswordEnter,
                        text: $password
                    )
                    IconPasswordField(placeholder: L10n.decoyPasswordConfirm, text: $confirmPassword)

                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(VaultPalette.destructive)
                            .font(.footnote)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(20)
            }
            .navigationTitle(mode == .change ? L10n.decoyPasswordChange : L10n.decoyPasswordSet)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.save) { Task { await submit() } }
                        .disabled(!canSubmit || isWorking)
                }
            }
            .overlay {
                if isWorking {
                    AuthLoadingOverlay(message: L10n.loading)
                }
            }
        }
    }

    private var canSubmit: Bool {
        if mode == .change, currentPassword.isEmpty { return false }
        return !password.isEmpty && password == confirmPassword
    }

    private func submit() async {
        guard !PremiumFeatureGate.intercept(.decoyPassword, coordinator: coordinator) else { return }
        guard password == confirmPassword else {
            errorMessage = L10n.decoyPasswordMismatch
            return
        }
        isWorking = true
        defer { isWorking = false }
        do {
            switch mode {
            case .set:
                try await VaultService.shared.create(request: .decoyPassword(password))
            case .change:
                try await VaultService.shared.changeDecoyPassword(from: currentPassword, to: password)
            }
            onComplete(.success(()))
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
