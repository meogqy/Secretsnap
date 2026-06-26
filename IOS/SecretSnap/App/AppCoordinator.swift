import SwiftUI
@preconcurrency import SwiftData

enum AppRoute: Hashable {
    case onboarding
    case setup
    case unlock
    case main
}

enum VaultSection: Hashable {
    case library
    case collections
    case preferences
}

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var route: AppRoute = .unlock
    @Published var selectedSection: VaultSection = .library
    @Published var showBiometricPrompt = false
    /// Hide the root section picker while viewing full-screen media detail.
    @Published var hideTabBar = false
    @Published var showPaywall = false
    @Published private(set) var leakAttemptAlert: LeakAttemptKind?

    private let config = AppConfig.shared
    private let vault = VaultService.shared
    private let session = SessionRepository.shared

    init() {
        UITestLaunchSupport.prepareForTesting()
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
        selectedSection = config.galleryStartPage == .albums ? .collections : .library
    }

    func finishOnboarding() {
        config.systemFirstStart = false
        route = .setup
    }

    func finishSetup(password: String) async throws {
        try await vault.create(request: .password(password))
        let (unlocked, scope) = try await vault.unlock(request: .password(password))
        VaultDataStore.shared.setActiveScope(scope)
        session.setSession(unlocked, scope: scope)
        config.justFinishedSetup = true
        // Success notification haptic — first-time vault creation is the
        // single most important "yes, this worked" moment in the app flow.
        HapticFeedback.notification(.success)
        route = .main
        UITestLaunchSupport.seedFromDataAfterUnlockIfNeeded()
    }

    func unlock(password: String) async throws {
        do {
            let (unlocked, scope) = try await vault.unlock(request: .password(password))
            VaultDataStore.shared.setActiveScope(scope)
            session.setSession(unlocked, scope: scope)
            if scope == .primary {
                PasswordVaultProtectionHandler.migrateVerifierIfNeeded(vmk: unlocked.vmk)
            }
            UnlockAttemptTracker.shared.recordSuccess()
            HapticFeedback.notification(.success)
            route = .main
            UITestLaunchSupport.seedFromDataAfterUnlockIfNeeded()
            if scope == .decoy, !UserSubscriptionManager.shared.isPremium {
                showPaywall = true
            }
        } catch {
            UnlockAttemptTracker.shared.recordFailure()
            IntrusionAlertService.shared.recordIntrusionAttemptIfEnabled()
            throw error
        }
    }

    func unlockWithBiometric() async throws {
        let (unlocked, scope) = try await vault.unlock(request: .biometric)
        VaultDataStore.shared.setActiveScope(scope)
        session.setSession(unlocked, scope: scope)
        UnlockAttemptTracker.shared.recordSuccess()
        route = .main
    }

    func resetPasswordAfterRecovery(vmk: Data, newPassword: String) async throws {
        try vault.resetPrimaryPassword(vmk: vmk, newPassword: newPassword)
        let (unlocked, scope) = try await vault.unlock(request: .password(newPassword))
        VaultDataStore.shared.setActiveScope(scope)
        session.setSession(unlocked, scope: scope)
        PasswordVaultProtectionHandler.migrateVerifierIfNeeded(vmk: unlocked.vmk)
        UnlockAttemptTracker.shared.recordSuccess()
        route = .main
    }

    func lock() {
        session.lock()
        VaultDataStore.shared.setActiveScope(.primary)
        route = .unlock
    }

    func lockDueToLeakAttempt(_ kind: LeakAttemptKind) {
        guard route == .main else { return }
        leakAttemptAlert = kind
        lock()
    }

    func clearLeakAttemptAlert() {
        leakAttemptAlert = nil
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
        UnlockAttemptTracker.shared.reset()
        VaultFileStorage.shared.deleteAll(scope: .primary)
        VaultFileStorage.shared.deleteAll(scope: .decoy)
        IntrusionAlertService.shared.deleteAll()
        try? VaultDataStore.shared.wipeDecoyDatabase()
        try modelContext.delete(model: PhotoItem.self)
        try modelContext.delete(model: AlbumItem.self)
        try modelContext.delete(model: AlbumPhotoRef.self)
        try modelContext.save()
        VaultDataStore.shared.setActiveScope(.primary)
        config.resetAll()
        route = .setup
    }
}
