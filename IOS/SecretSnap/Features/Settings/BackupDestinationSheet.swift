import SwiftUI

struct BackupDestinationSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    let onSelect: (BackupStorageKind) -> Void
    let onCancel: () -> Void

    private var iCloudAvailable: Bool {
        BackupService.shared.strategy(for: .iCloud).isAvailable
    }

    var body: some View {
        NavigationStack {
            List {
                destinationRow(
                    kind: .local,
                    title: L10n.backupToLocal,
                    subtitle: L10n.backupToLocalSummary,
                    systemImage: "internaldrive.fill",
                    enabled: true
                )

                destinationRow(
                    kind: .iCloud,
                    title: L10n.backupToICloud,
                    subtitle: iCloudAvailable
                        ? L10n.backupToICloudSummary
                        : L10n.iCloudBackupUnavailable,
                    systemImage: "icloud.fill",
                    enabled: iCloudAvailable
                )
            }
            .navigationTitle(L10n.backupChooseDestination)
            .navigationBarTitleDisplayMode(.inline)
            .accessibilityIdentifier("settings.sheet.backupDestination")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.cancel, action: onCancel)
                }
            }
        }
    }

    private func destinationRow(
        kind: BackupStorageKind,
        title: String,
        subtitle: String,
        systemImage: String,
        enabled: Bool
    ) -> some View {
        Button {
            guard enabled else { return }
            HapticFeedback.lightImpact()
            onSelect(kind)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(
                        enabled
                            ? VaultPalette.accentPrimary(for: colorScheme)
                            : VaultPalette.textSecondary(for: colorScheme)
                    )
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                        .multilineTextAlignment(.leading)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 4)
        }
        .disabled(!enabled)
        .accessibilityIdentifier("settings.row.backupDestination.\(kind.rawValue)")
    }
}
