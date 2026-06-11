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
                .handleShareImports()
                .screenshotProtection()
                .onChange(of: scenePhase) { _, phase in
                    coordinator.handleScenePhase(phase)
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var coordinator: AppCoordinator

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
    }
}
