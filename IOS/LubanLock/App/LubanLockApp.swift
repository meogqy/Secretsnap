import SwiftUI
import SwiftData

@main
struct LubanLockApp: App {
    @StateObject private var coordinator = AppCoordinator()
    @ObservedObject private var config = AppConfig.shared
    @Environment(\.scenePhase) private var scenePhase

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([PhotoItem.self, AlbumItem.self, AlbumPhotoRef.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(coordinator)
                .modelContainer(sharedModelContainer)
                .preferredColorScheme(AppTheme.colorScheme(for: config.systemDesign))
                .onChange(of: scenePhase) { _, phase in
                    coordinator.handleScenePhase(phase)
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @Environment(\.modelContext) private var modelContext
    @State private var showShareImportDialog = false
    @State private var pendingShareCount = 0
    @State private var showWhatsNew = false
    @ObservedObject private var config = AppConfig.shared

    var body: some View {
        Group {
            switch coordinator.route {
            case .onboarding:
                OnboardingView()
            case .setup:
                SetupView()
            case .unlock:
                UnlockView()
            case .main:
                MainTabView()
            }
        }
        .animation(.easeInOut, value: coordinator.route)
        .screenshotProtection()
        .onAppear { checkPendingShares() }
        .onChange(of: coordinator.route) { _, route in
            if route == .main {
                checkPendingShares()
                checkWhatsNew()
            }
        }
        .alert("导入共享文件", isPresented: $showShareImportDialog) {
            Button("导入 \(pendingShareCount) 个文件") {
                Task { await importPendingShares() }
            }
            Button(L10n.cancel, role: .cancel) { clearPendingShares() }
        } message: {
            Text("确定要导入 \(pendingShareCount) 个文件吗？")
        }
        .sheet(isPresented: $showWhatsNew) {
            NewFeaturesSheet(
                version: WhatsNew.currentVersion,
                features: WhatsNew.currentFeatures,
                onDismiss: { config.lastShownFeatureVersion = WhatsNew.currentVersion }
            )
        }
    }

    private func checkWhatsNew() {
        guard !WhatsNew.currentVersion.isEmpty,
              config.lastShownFeatureVersion != WhatsNew.currentVersion else { return }
        // Defer slightly so the sheet doesn't compete with main-tab animation.
        Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            if coordinator.route == .main {
                showWhatsNew = true
            }
        }
    }

    private func checkPendingShares() {
        guard coordinator.route == .main, SessionRepository.shared.isUnlocked else { return }
        let defaults = UserDefaults(suiteName: AppConfig.appGroupID)
        guard defaults?.bool(forKey: "hasPendingShareImports") == true else { return }
        let urls = defaults?.stringArray(forKey: "pendingShareImports") ?? []
        pendingShareCount = urls.count
        if pendingShareCount > 0 { showShareImportDialog = true }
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
