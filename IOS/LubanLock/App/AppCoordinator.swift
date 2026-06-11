import SwiftUI
import SwiftData

enum AppRoute: Hashable {
    case onboarding
    case setup
    case unlock
    case main
}

enum MainTab: Hashable {
    case gallery
    case albums
    case settings
}

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var route: AppRoute = .unlock
    @Published var selectedTab: MainTab = .gallery
    @Published var showBiometricPrompt = false

    private let config = AppConfig.shared
    private let vault = VaultService.shared
    private let session = SessionRepository.shared

    init() {
        resolveInitialRoute()
    }

    func resolveInitialRoute() {
        if config.systemFirstStart {
            route = .onboarding
        } else if vault.canUnlock() {
            route = .unlock
        } else {
            route = .setup
        }
        selectedTab = config.galleryStartPage == .albums ? .albums : .gallery
    }

    func finishOnboarding() {
        config.systemFirstStart = false
        route = .setup
    }

    func finishSetup(password: String) async throws {
        try await vault.create(request: .password(password))
        let unlocked = try await vault.unlock(request: .password(password))
        session.setSession(unlocked)
        config.justFinishedSetup = true
        route = .main
    }

    func unlock(password: String) async throws {
        let unlocked = try await vault.unlock(request: .password(password))
        session.setSession(unlocked)
        route = .main
    }

    func unlockWithBiometric() async throws {
        let unlocked = try await vault.unlock(request: .biometric)
        session.setSession(unlocked)
        route = .main
    }

    func lock() {
        session.lock()
        route = .unlock
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .background:
            config.markBackground()
        case .active:
            if session.isUnlocked && config.shouldLockOnForeground() {
                lock()
            }
        default:
            break
        }
    }

    func resetApp(modelContext: ModelContext) throws {
        session.lock()
        vault.resetAll()
        VaultFileStorage.shared.deleteAll()
        try modelContext.delete(model: PhotoItem.self)
        try modelContext.delete(model: AlbumItem.self)
        try modelContext.delete(model: AlbumPhotoRef.self)
        try modelContext.save()
        config.resetAll()
        route = .setup
    }
}
