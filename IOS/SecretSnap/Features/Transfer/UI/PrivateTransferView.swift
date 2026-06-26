import SwiftData
import SwiftUI

enum PrivateTransferEntryMode {
    case manual
    case senderOnAppear
    case receiverOnAppear
}

struct PrivateTransferView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var service = PrivateTransferService.shared
    @Query(sort: \PhotoItem.importedAt, order: .reverse) private var allPhotos: [PhotoItem]

    var entryMode: PrivateTransferEntryMode = .manual

    @State private var showVaultPicker = false
    @State private var pickerSelection: Set<String> = []
    @State private var didAutoStart = false

    var body: some View {
        List {
            Section(L10n.privateTransferActions) {
                Button(L10n.privateTransferSelectVault) {
                    pickerSelection = Set(service.state.selectedPhotoIDs)
                    showVaultPicker = true
                }
                .accessibilityIdentifier("transfer.selectVault")

                Button(L10n.privateTransferReceive) {
                    service.beginReceiver()
                }
                .accessibilityIdentifier("transfer.receive")

                Button(L10n.privateTransferSend) {
                    guard !service.state.selectedPhotoIDs.isEmpty else {
                        showVaultPicker = true
                        return
                    }
                    service.beginSender()
                }
                .disabled(service.state.selectedPhotoIDs.isEmpty && service.state.role != .sender)
                .accessibilityIdentifier("transfer.send")

                Button(L10n.privateTransferStop, role: .destructive) {
                    service.stop()
                }
                .accessibilityIdentifier("transfer.stop")
            }

            if !service.state.selectedPhotoIDs.isEmpty {
                Section(L10n.privateTransferSelectVault) {
                    Text(L10n.privateTransferSelectedCount(service.state.selectedPhotoIDs.count))
                        .accessibilityIdentifier("transfer.selectedSummary")
                }
            }

            Section(L10n.privateTransferStatus) {
                Text(L10n.privateTransferModeNative)
                    .font(.caption)
                    .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                Text(service.state.statusMessage.isEmpty ? L10n.privateTransferIdle : service.state.statusMessage)
                    .foregroundStyle(VaultPalette.textPrimary(for: colorScheme))
                if service.state.status == .discovering {
                    ProgressView()
                }
                if service.state.progress > 0 {
                    ProgressView(value: service.state.progress)
                }
                if let error = service.state.lastError {
                    Text(error).foregroundStyle(.red)
                }
            }

            if service.state.status == .awaitingPeerSelection, !service.state.discoveredPeers.isEmpty {
                Section(L10n.privateTransferSelectPeer) {
                    ForEach(service.state.discoveredPeers) { peer in
                        Button(peer.displayName) {
                            service.connectToPeer(peer)
                        }
                    }
                }
            }

            Section {
                helpFooter
            }
            .listSectionSeparator(.hidden, edges: .top)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(VaultPalette.backgroundPrimary(for: colorScheme))
        .vaultMainTabBarScrollInset()
        .accessibilityIdentifier("transfer.screen")
        .navigationTitle(L10n.privateTransferTitle)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            service.bind(modelContext: modelContext)
            autoStartIfNeeded()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, isTransferActive {
                service.markBackgrounded()
            } else if phase == .active {
                service.markForegrounded()
            }
        }
        .sheet(isPresented: $showVaultPicker) {
            VaultSelectionView(
                photos: allPhotos,
                selection: $pickerSelection
            ) {
                let selected = allPhotos.filter { pickerSelection.contains($0.uuid) }
                service.setPendingPhotos(selected)
                showVaultPicker = false
            }
        }
        .vaultDecisionAlert(
            isPresented: Binding(
                get: { service.pendingInvitation != nil },
                set: { _ in }
            ),
            title: L10n.privateTransferTitle,
            message: invitationMessage,
            confirmTitle: L10n.continue,
            isDestructive: false,
            onCancel: { service.rejectInvitation() },
            onConfirm: { service.acceptInvitation() }
        )
    }

    private var helpFooter: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.privateTransferSummary)
                .font(.footnote)
                .foregroundStyle(VaultPalette.textSecondary(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text(L10n.privateTransferHowToTitle)
                .font(.caption.weight(.semibold))
                .foregroundStyle(VaultPalette.textTertiary(for: colorScheme))
                .textCase(.uppercase)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(howToSteps, id: \.self) { step in
                    Text(step)
                        .font(.caption)
                        .foregroundStyle(VaultPalette.textTertiary(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(helpFooterAccessibilityLabel)
    }

    private var howToSteps: [String] {
        if showsReceiveInstructions {
            [
                L10n.privateTransferReceiveStep1,
                L10n.privateTransferReceiveStep2,
                L10n.privateTransferReceiveStep3,
            ]
        } else {
            [
                L10n.privateTransferSendStep1,
                L10n.privateTransferSendStep2,
                L10n.privateTransferSendStep3,
            ]
        }
    }

    private var showsReceiveInstructions: Bool {
        service.state.role == .receiver || entryMode == .receiverOnAppear
    }

    private var helpFooterAccessibilityLabel: String {
        ([L10n.privateTransferSummary, L10n.privateTransferHowToTitle] + howToSteps)
            .joined(separator: ". ")
    }

    private var invitationMessage: String {
        guard let peer = service.pendingInvitation else { return "" }
        return "\(peer.displayName)\n\(L10n.privateTransferConnecting)"
    }

    private func autoStartIfNeeded() {
        guard !UITestLaunchSupport.disableTransferAutoStart else { return }
        guard !didAutoStart else { return }
        switch entryMode {
        case .senderOnAppear:
            guard !service.state.selectedPhotoIDs.isEmpty else { return }
            didAutoStart = true
            service.beginSender()
        case .receiverOnAppear:
            didAutoStart = true
            service.beginReceiver()
        case .manual:
            break
        }
    }

    private var isTransferActive: Bool {
        switch service.state.status {
        case .discovering, .connecting, .connected, .sending, .receiving:
            return true
        default:
            return false
        }
    }
}

// MARK: - Shared launch helpers (Gallery, Albums, Viewer)

@MainActor
enum PrivateTransferLaunch {
    /// Nearby transfer requires an unlocked primary vault session.
    static var canSendFromVault: Bool {
        SessionRepository.shared.session != nil && !SessionRepository.shared.isDecoySession
    }

    @discardableResult
    static func prepareSend(photos: [PhotoItem]) -> Bool {
        guard canSendFromVault, !photos.isEmpty else { return false }
        HapticFeedback.lightImpact()
        PrivateTransferService.shared.setPendingPhotos(photos)
        return true
    }
}

extension View {
    func privateTransferSenderSheet(
        isPresented: Binding<Bool>,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: {
            PrivateTransferService.shared.stop()
            onDismiss?()
        }) {
            NavigationStack {
                PrivateTransferView(
                    entryMode: UITestLaunchSupport.disableTransferAutoStart ? .manual : .senderOnAppear
                )
            }
        }
    }
}
