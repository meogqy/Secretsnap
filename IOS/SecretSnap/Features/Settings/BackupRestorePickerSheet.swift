import SwiftUI

struct BackupRestorePickerSheet: View {
    @ObservedObject var viewModel: BackupRestoreViewModel
    let onPickInApp: (URL, BackupStorageKind) -> Void
    let onPickFromFiles: () -> Void
    let onClose: () -> Void

    @State private var pendingDelete: BackupFileEntry?
    @State private var prepareError: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(L10n.restoreBackupSource, selection: $viewModel.restoreSource) {
                        Text(L10n.restoreSourceLocal).tag(BackupStorageKind.local)
                        Text(L10n.restoreSourceICloud).tag(BackupStorageKind.iCloud)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .accessibilityIdentifier("settings.restore.sourcePicker")
                }

                Section {
                    Button(action: onPickFromFiles) {
                        Label(L10n.pickZipFromFiles, systemImage: "folder.badge.plus")
                    }
                } footer: {
                    Text(L10n.restoreImportHint)
                        .font(.footnote)
                }

                Section(header: Text(L10n.appBackupsSection(viewModel.entries.count))) {
                    if viewModel.restoreSource == .iCloud, !viewModel.isCloudSourceAvailable {
                        Text(L10n.iCloudBackupUnavailable)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    } else if viewModel.entries.isEmpty {
                        Text(L10n.noAppBackups)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.entries) { entry in
                            BackupRestoreRow(
                                entry: entry,
                                showsDownloadProgress: viewModel.isPreparingRestore
                                    && viewModel.preparingRestoreFileName == entry.fileName,
                                action: { pickEntry(entry) }
                            )
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    HapticFeedback.notification(.warning)
                                    pendingDelete = entry
                                } label: {
                                    Label(L10n.delete, systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(L10n.chooseBackup)
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier("settings.sheet.restorePicker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.cancel, action: onClose)
                        .accessibilityIdentifier("settings.sheet.restorePicker.cancel")
                }
            }
            .onAppear {
                viewModel.reload()
            }
            .vaultDecisionAlert(
                isPresented: Binding(
                    get: { pendingDelete != nil },
                    set: { if !$0 { pendingDelete = nil } }
                ),
                title: L10n.deleteBackup,
                message: pendingDelete.map { L10n.deleteBackupConfirm($0.fileName) } ?? "",
                confirmTitle: L10n.delete,
                isDestructive: true,
                onConfirm: {
                    if let entry = pendingDelete {
                        Task {
                            try? await viewModel.delete(entry)
                        }
                    }
                    pendingDelete = nil
                }
            )
            .vaultInfoAlert(
                isPresented: Binding(
                    get: { prepareError != nil },
                    set: { if !$0 { prepareError = nil } }
                ),
                title: L10n.restoreBackup,
                message: prepareError ?? ""
            )
        }
        .vaultModalOverlay(
            isPresented: Binding(
                get: { viewModel.isPreparingRestore },
                set: { _ in }
            ),
            backdrop: .processingDim
        ) {
            VaultDialogKit.processingOverlay(
                title: L10n.backupDownloading,
                subtitle: viewModel.preparingRestoreFileName ?? "",
                progress: 0.35,
                detail: L10n.backupWaitingToDownload,
                allowsCancel: false
            )
        }
    }

    private func pickEntry(_ entry: BackupFileEntry) {
        guard entry.isSelectableForRestore else { return }
        HapticFeedback.lightImpact()
        Task {
            do {
                let url = try await viewModel.prepareRestore(entry)
                onPickInApp(url, viewModel.restoreSource)
            } catch {
                prepareError = error.localizedDescription
            }
        }
    }
}

private struct BackupRestoreRow: View {
    let entry: BackupFileEntry
    let showsDownloadProgress: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                leadingIcon

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(entry.fileName)
                            .font(.subheadline)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        storageBadge
                    }

                    HStack(spacing: 8) {
                        Text(entry.displayDate)
                        Text("·")
                        Text(entry.displaySize)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    availabilityView
                }

                Spacer()

                if entry.isSelectableForRestore {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(!entry.isSelectableForRestore || showsDownloadProgress)
    }

    @ViewBuilder
    private var leadingIcon: some View {
        if showsDownloadProgress || (entry.storage == .iCloud && entry.isActivelyDownloading) {
            ProgressView()
                .controlSize(.regular)
        } else {
            switch entry.availability {
            case .cloudOnly where entry.storage == .iCloud:
                Image(systemName: "icloud")
                    .font(.title3)
                    .foregroundStyle(.tint)
            case .downloading(_) where entry.storage == .iCloud:
                Image(systemName: "icloud.and.arrow.down")
                    .font(.title3)
                    .foregroundStyle(.tint)
            default:
                Image(systemName: "lock.doc.fill")
                    .font(.title3)
                    .foregroundStyle(.tint)
            }
        }
    }

    @ViewBuilder
    private var storageBadge: some View {
        Text(entry.storage == .local ? L10n.backupStorageLocal : L10n.backupStorageICloud)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.primary.opacity(0.06), in: Capsule())
            .foregroundStyle(.secondary)
    }

    @ViewBuilder
    private var availabilityView: some View {
        if showsDownloadProgress {
            Text(L10n.backupDownloading)
                .font(.caption)
                .foregroundStyle(.secondary)
        } else {
            switch entry.availability {
            case .cloudOnly where entry.storage == .iCloud:
                Text(L10n.backupWaitingToDownload)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            case .downloading(_) where entry.storage == .iCloud:
                Text(entry.isActivelyDownloading ? L10n.backupDownloading : L10n.backupWaitingToDownload)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            case .unavailable:
                Text(L10n.backupLocalFileMissing)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            case .ready:
                EmptyView()
            case .cloudOnly:
                EmptyView()
            case .downloading(_):
                EmptyView()
            }
        }
    }
}

private extension BackupFileEntry {
    var isSelectableForRestore: Bool {
        switch availability {
        case .ready:
            return true
        case .cloudOnly, .downloading(_):
            return storage == .iCloud
        case .unavailable:
            return false
        }
    }

    var isActivelyDownloading: Bool {
        guard storage == .iCloud else { return false }
        let values = try? url.resourceValues(forKeys: [.ubiquitousItemIsDownloadingKey])
        return values?.ubiquitousItemIsDownloading == true
    }
}
