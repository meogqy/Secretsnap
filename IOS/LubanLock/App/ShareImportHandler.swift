import SwiftUI

struct ShareImportHandler: ViewModifier {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var showImportDialog = false
    @State private var pendingCount = 0

    func body(content: Content) -> some View {
        content
            .onAppear { checkPendingShares() }
            .onChange(of: coordinator.route) { _, route in
                if route == .main { checkPendingShares() }
            }
            .alert("导入共享文件", isPresented: $showImportDialog) {
                Button("导入 \(pendingCount) 个文件") {
                    Task { await importPendingShares() }
                }
                Button(L10n.cancel, role: .cancel) { clearPendingShares() }
            } message: {
                Text("确定要导入 \(pendingCount) 个文件吗？")
            }
    }

    private func checkPendingShares() {
        guard coordinator.route == .main, SessionRepository.shared.isUnlocked else { return }
        let defaults = UserDefaults(suiteName: AppConfig.appGroupID)
        guard defaults?.bool(forKey: "hasPendingShareImports") == true else { return }
        let urls = defaults?.stringArray(forKey: "pendingShareImports") ?? []
        pendingCount = urls.count
        if pendingCount > 0 { showImportDialog = true }
    }

    private func importPendingShares() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        let defaults = UserDefaults(suiteName: AppConfig.appGroupID)
        let urlStrings = defaults?.stringArray(forKey: "pendingShareImports") ?? []
        let repo = PhotoRepository()
        for urlString in urlStrings {
            let url = URL(string: urlString) ?? URL(fileURLWithPath: urlString)
            _ = try? await repo.importPhoto(
                from: url,
                source: .share,
                modelContext: modelContext,
                vmk: vmk,
                deleteOriginal: false
            )
        }
        clearPendingShares()
    }

    private func clearPendingShares() {
        let defaults = UserDefaults(suiteName: AppConfig.appGroupID)
        defaults?.removeObject(forKey: "pendingShareImports")
        defaults?.set(false, forKey: "hasPendingShareImports")
    }
}

extension View {
    func handleShareImports() -> some View {
        modifier(ShareImportHandler())
    }
}

struct ScreenshotProtectionModifier: ViewModifier {
    @ObservedObject private var config = AppConfig.shared

    func body(content: Content) -> some View {
        content
            .privacySensitive(!config.securityAllowScreenshots)
    }
}

extension View {
    func screenshotProtection() -> some View {
        modifier(ScreenshotProtectionModifier())
    }
}
