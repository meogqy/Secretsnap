import Foundation
import Combine

@MainActor
final class BackupRestoreViewModel: ObservableObject {
    @Published var restoreSource: BackupStorageKind = .local {
        didSet {
            guard restoreSource != oldValue else { return }
            reload()
        }
    }

    @Published private(set) var entries: [BackupFileEntry] = []
    @Published private(set) var isPollingCloudStatus = false
    @Published private(set) var isPreparingRestore = false
    @Published private(set) var preparingRestoreFileName: String?

    private var pollTask: Task<Void, Never>?

    deinit {
        pollTask?.cancel()
    }

    var isCloudSourceAvailable: Bool {
        BackupService.shared.strategy(for: .iCloud).isAvailable
    }

    func reload() {
        stopPolling()
        if restoreSource == .iCloud, !isCloudSourceAvailable {
            entries = []
            return
        }
        entries = BackupService.shared.listBackups(source: restoreSource)
    }

    /// Ensures the backup is readable locally, triggering iCloud download when needed.
    func prepareRestore(_ entry: BackupFileEntry) async throws -> URL {
        isPreparingRestore = true
        preparingRestoreFileName = entry.fileName

        if restoreSource == .iCloud {
            startPolling()
        }

        defer {
            isPreparingRestore = false
            preparingRestoreFileName = nil
            stopPolling()
        }

        do {
            let url = try await BackupService.shared.resolveRestoreURL(for: entry, source: restoreSource)
            reload()
            return url
        } catch {
            reload()
            throw error
        }
    }

    func delete(_ entry: BackupFileEntry) async throws {
        try await BackupService.shared.deleteBackup(entry, source: restoreSource)
        reload()
    }

    private func startPolling() {
        isPollingCloudStatus = true
        pollTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                self?.refreshAvailability()
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
        }
    }

    private func stopPolling() {
        pollTask?.cancel()
        pollTask = nil
        isPollingCloudStatus = false
    }

    private func refreshAvailability() {
        guard restoreSource == .iCloud, isPollingCloudStatus else { return }
        entries = BackupService.shared.listBackups(source: .iCloud)
    }
}
