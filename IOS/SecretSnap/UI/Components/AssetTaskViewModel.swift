import SwiftUI
import UIKit

@MainActor
final class AssetTaskViewModel: ObservableObject {
    static let shared = AssetTaskViewModel()

    enum TaskMode: Equatable {
        case deleting
    }

    enum TaskStatus: Equatable {
        case idle
        case processing(progress: Float)
        case success
        case failed(String)
    }

    @Published private(set) var mode: TaskMode = .deleting
    @Published private(set) var status: TaskStatus = .idle
    @Published private(set) var currentItem: Int = 0
    @Published private(set) var totalItems: Int = 0
    @Published private(set) var detailStatus: String = ""
    @Published var isCardVisible = false
    @Published var isMinimized = false
    @Published private(set) var successTitle = ""
    @Published private(set) var successMessage = ""
    @Published private(set) var allowsCancel = false

    private var onCancelHandler: (() -> Void)?
    private var onSuccessConfirmHandler: (() -> Void)?

    var isActive: Bool {
        switch status {
        case .idle: return false
        default: return true
        }
    }

    var progressValue: Float {
        switch status {
        case .processing(let progress): return progress
        case .success: return 1
        default: return 0
        }
    }

    var showsFloatingPill: Bool {
        isMinimized && isProcessing
    }

    private var isProcessing: Bool {
        if case .processing = status { return true }
        return false
    }

    func startTask(
        mode: TaskMode,
        total: Int,
        allowsCancel: Bool = false,
        onCancel: (() -> Void)? = nil
    ) {
        self.mode = mode
        status = .processing(progress: 0)
        currentItem = 0
        totalItems = max(1, total)
        detailStatus = L10n.assetTaskPreparing
        successTitle = ""
        successMessage = ""
        isCardVisible = true
        isMinimized = false
        self.allowsCancel = allowsCancel
        onCancelHandler = onCancel
        onSuccessConfirmHandler = nil
    }

    func updateProgress(current: Int, total: Int? = nil, detail: String? = nil) {
        if let total { totalItems = max(1, total) }
        currentItem = min(current, totalItems)
        let progress = Float(currentItem) / Float(max(1, totalItems))
        status = .processing(progress: min(1, progress))
        if let detail {
            detailStatus = detail
        } else {
            detailStatus = L10n.assetTaskProgress(current: currentItem, total: totalItems)
        }
    }

    func completeSuccess(
        title: String,
        message: String,
        onConfirm: (() -> Void)? = nil
    ) {
        status = .success
        successTitle = title
        successMessage = message
        isCardVisible = true
        isMinimized = false
        onSuccessConfirmHandler = onConfirm
        HapticFeedback.notification(.success)
    }

    func fail(_ message: String) {
        status = .failed(message)
        isCardVisible = true
        isMinimized = false
        HapticFeedback.notification(.error)
    }

    func minimizeCard() {
        guard isProcessing else { return }
        isCardVisible = false
        isMinimized = true
    }

    func expandCard() {
        isCardVisible = true
        isMinimized = false
    }

    func confirmSuccess() {
        let handler = onSuccessConfirmHandler
        reset()
        guard let handler else { return }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 380_000_000)
            handler()
        }
    }

    func cancelTask() {
        onCancelHandler?()
    }

    func reset() {
        status = .idle
        isCardVisible = false
        isMinimized = false
        allowsCancel = false
        onCancelHandler = nil
        onSuccessConfirmHandler = nil
    }

    /// Re-resolve overlay copy after a locale change (titles/subtitles read L10n lazily).
    func refreshLocalizedCopy() {
        objectWillChange.send()
    }

    func title(for mode: TaskMode) -> String {
        L10n.assetTaskDeleteTitle
    }

    func subtitle(for mode: TaskMode) -> String {
        L10n.assetTaskDeleteSubtitle
    }

    func minimizedLabel(for mode: TaskMode) -> String {
        L10n.assetTaskMinimizedDelete
    }
}
