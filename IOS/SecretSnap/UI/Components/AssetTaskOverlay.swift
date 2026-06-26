import SwiftUI

struct AssetTaskOverlay: View {
    @ObservedObject private var tasks = AssetTaskViewModel.shared

    var body: some View {
        overlayContent
            .refreshOnLocaleChange()
    }

    @ViewBuilder
    private var overlayContent: some View {
        ZStack(alignment: .bottom) {
            if tasks.isCardVisible, tasks.status != .idle {
                VaultOverlayContainer(
                    backdrop: overlayBackdrop,
                    onBackdropTap: backdropTapAction
                ) {
                    factoryCard
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .zIndex(1)
            }

            if tasks.showsFloatingPill {
                VaultDialogKit.minimizedProgressPill(
                    progress: Double(tasks.progressValue),
                    title: tasks.minimizedLabel(for: tasks.mode),
                    subtitle: L10n.assetTaskProgress(current: tasks.currentItem, total: tasks.totalItems),
                    onTap: tasks.expandCard
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 96)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(2)
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: tasks.isCardVisible)
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: tasks.showsFloatingPill)
        .allowsHitTesting(tasks.isActive)
    }

    private var overlayBackdrop: VaultOverlayBackdrop {
        switch tasks.status {
        case .processing:
            return .processingDim
        case .success, .failed:
            return .blur
        case .idle:
            return .blur
        }
    }

    private var backdropTapAction: (() -> Void)? {
        if case .processing = tasks.status {
            return tasks.minimizeCard
        }
        return nil
    }

    @ViewBuilder
    private var factoryCard: some View {
        switch tasks.status {
        case .idle:
            EmptyView()
        case .processing:
            VaultDialogKit.processingOverlay(
                title: tasks.title(for: tasks.mode),
                subtitle: tasks.subtitle(for: tasks.mode),
                progress: Double(tasks.progressValue),
                detail: tasks.detailStatus,
                allowsCancel: tasks.allowsCancel,
                onCancel: tasks.cancelTask,
                onMinimize: tasks.minimizeCard
            )
        case .success:
            VaultDialogKit.successCard(
                title: tasks.successTitle,
                message: tasks.successMessage,
                confirmTitle: L10n.confirm,
                onConfirm: tasks.confirmSuccess
            )
        case .failed(let message):
            VaultDialogKit.failedCard(
                title: L10n.assetTaskFailedTitle,
                message: message,
                confirmTitle: L10n.confirm,
                onConfirm: tasks.reset
            )
        }
    }
}
