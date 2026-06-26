import SwiftUI
@preconcurrency import SwiftData

// MARK: - Centralized dialog copy

enum AppDialogCopy {
    static var cannotUndo: String { L10n.cannotUndo }

    static func deleteAlbumMessage(_ name: String) -> String {
        L10n.deleteAlbumConfirmMessage(name)
    }

    static func deleteDuplicatesMessage(_ count: Int) -> String {
        L10n.deleteDuplicatesConfirmMessage(count) + "\n" + cannotUndo
    }

    static var resetVaultItems: [(icon: String, text: String)] {
        [
            ("photo.on.rectangle.angled", L10n.resetVaultItemMedia),
            ("rectangle.stack", L10n.resetVaultItemAlbums),
            ("key.fill", L10n.resetVaultItemSecurity),
            ("internaldrive", L10n.resetVaultItemBackups),
            ("gearshape", L10n.resetVaultItemPreferences),
        ]
    }

    static var resetVaultFooter: String { L10n.resetVaultFooter }
    static var resetVaultPasswordHint: String { L10n.resetVaultPasswordHint }
}

// MARK: - Reset vault (two-step: warning → password)

private struct ResetVaultListRow: Identifiable {
    let icon: String
    let text: String
    let localeID: String

    var id: String { "\(localeID)|\(icon)|\(text)" }
}

struct ResetVaultSheet: View {
    @Binding var isPresented: Bool
    let onReset: () async throws -> Void

    @Environment(\.locale) private var locale
    @State private var step: Step = .warning
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isWorking = false

    private enum Step {
        case warning
        case password
    }

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case .warning:
                    warningContent
                case .password:
                    passwordContent
                }
            }
            .navigationTitle(L10n.resetVault)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { close() }
                        .accessibilityIdentifier("settings.sheet.resetVault.cancel")
                }
                if step == .password {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(L10n.resetVaultClear, role: .destructive) {
                            Task { await submitReset() }
                        }
                        .disabled(password.isEmpty || isWorking)
                    }
                }
            }
            .interactiveDismissDisabled(isWorking)
        }
        .accessibilityIdentifier("settings.sheet.resetVault")
        .presentationDetents(step == .warning ? [.large] : [.medium])
        .presentationDragIndicator(.visible)
        .refreshOnLocaleChange()
    }

    private var resetVaultListRows: [ResetVaultListRow] {
        AppDialogCopy.resetVaultItems.map {
            ResetVaultListRow(icon: $0.icon, text: $0.text, localeID: locale.identifier)
        }
    }

    private var warningContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.orange)
                    .padding(.top, 8)

                VStack(spacing: 6) {
                    Text(L10n.cannotUndo)
                        .font(.title3.weight(.semibold))
                    Text(L10n.resetVaultWillDelete)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(resetVaultListRows) { item in
                        Label(item.text, systemImage: item.icon)
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(AppDialogCopy.resetVaultFooter)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button {
                    step = .password
                    errorMessage = nil
                } label: {
                    Text(L10n.resetVaultUnderstand)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
            .padding(20)
        }
    }

    private var passwordContent: some View {
        Form {
            Section {
                SecureField(L10n.password, text: $password)
                    .textContentType(.password)
                    .disabled(isWorking)
            } footer: {
                Text(AppDialogCopy.resetVaultPasswordHint)
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
        }
    }

    private func submitReset() async {
        guard !password.isEmpty else { return }
        isWorking = true
        errorMessage = nil
        let attempt = password
        do {
            let (_, scope) = try await VaultService.shared.unlock(request: .password(attempt))
            guard scope == .primary else {
                errorMessage = L10n.unlockWrongPassword
                password = ""
                isWorking = false
                return
            }
            try await onReset()
            password = ""
            isPresented = false
        } catch {
            errorMessage = L10n.unlockWrongPassword
            password = ""
        }
        isWorking = false
    }

    private func close() {
        password = ""
        errorMessage = nil
        step = .warning
        isPresented = false
    }
}

// MARK: - Password entry sheet (backup / restore)

struct PasswordEntrySheet: View {
    let title: String
    let message: String
    let confirmTitle: String
    @Binding var password: String
    var accessibilityRoot: String = "settings.sheet.passwordEntry"
    let onConfirm: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(L10n.password, text: $password)
                        .textContentType(.password)
                } footer: {
                    Text(message)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier(accessibilityRoot)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) {
                        password = ""
                        dismiss()
                    }
                    .accessibilityIdentifier("\(accessibilityRoot).cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(confirmTitle) {
                        onConfirm()
                    }
                    .disabled(password.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Shared alert modifiers (VaultDialogKit — no system .alert)

extension View {
    /// Permanent delete from vault.
    func vaultDeleteConfirmAlert(
        isPresented: Binding<Bool>,
        count: Int,
        onDelete: @escaping () -> Void
    ) -> some View {
        vaultDecisionAlert(
            isPresented: isPresented,
            title: L10n.deleteFromVaultTitle,
            message: L10n.deleteFromVaultMessage(count) + "\n\n" + L10n.cannotUndo,
            confirmTitle: L10n.delete,
            isDestructive: true,
            onConfirm: onDelete
        )
    }

    /// Delete album (contents stay in library).
    func deleteAlbumAlert(
        isPresented: Binding<Bool>,
        albumName: String,
        onDelete: @escaping () -> Void
    ) -> some View {
        vaultDecisionAlert(
            isPresented: isPresented,
            title: L10n.delete,
            message: AppDialogCopy.deleteAlbumMessage(albumName),
            confirmTitle: L10n.delete,
            isDestructive: true,
            onConfirm: onDelete
        )
    }
}
