import SwiftUI
import UIKit
@preconcurrency import SwiftData

@main
struct SecretSnapApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var coordinator = AppCoordinator()
    @ObservedObject private var localeRefresh = LocaleRefreshCenter.shared
    @ObservedObject private var config = AppConfig.shared
    @Environment(\.scenePhase) private var scenePhase

    init() {
        ConsoleNoiseFilter.installIfNeeded()
        LocalizationDebugMode.bootstrap()
        // iOS follows the system language only; clear any legacy in-app override.
        AppConfig.shared.appLanguage = ""
        UITestLaunchSupport.applySubscriptionOverrideFromLaunchEnvironment()
        UserSubscriptionManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(coordinator)
                .environment(\.localeRefreshCenter, localeRefresh)
                .environment(\.layoutDirection, LocalizationManager.layoutDirection)
                .preferredColorScheme(AppTheme.colorScheme(for: config.systemDesign))
                .onAppear {
                    ScreenshotProtectionCoordinator.shared.handleScenePhase(scenePhase)
                }
                .onChange(of: scenePhase) { _, phase in
                    coordinator.handleScenePhase(phase)
                    ScreenshotProtectionCoordinator.shared.handleScenePhase(phase)
                    if phase == .active {
                        localeRefresh.syncWithSystemLocaleIfNeeded()
                    }
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @ObservedObject private var session = SessionRepository.shared
    @ObservedObject private var quickActions = HomeScreenQuickActionRouter.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var showWhatsNew = false
    @State private var showQuickActionDataLossAlert = false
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
                VaultRootShell()
            }
        }
        .modelContainer(VaultDataStore.shared.activeContainer)
        .id(session.vaultScope)
        // Spring for route transitions matches the cross-fade the user gets
        // when authenticating into the vault — `easeInOut` felt mechanical
        // on cold start, especially for the heavy unlock → main handoff.
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: coordinator.route)
        .screenshotProtection(secureContent: coordinator.route == .main)
        .screenCapturePrivacyBanner()
        #if DEBUG
        .localizationDebugOverlay()
        #endif
        .refreshOnLocaleChange()
        .onAppear {
            ScreenshotProtectionCoordinator.shared.setSensitiveContentProtected(coordinator.route == .main)
            updateEmergencyLockMonitoring(for: coordinator.route)
            updateLeakAttemptMonitoring(for: coordinator.route)
            IntrusionAlertService.shared.performLaunchMaintenance()
            if let pending = quickActions.pending {
                handleHomeScreenQuickAction(pending)
            }
        }
        .onChange(of: coordinator.route) { oldRoute, route in
            ScreenshotProtectionCoordinator.shared.setSensitiveContentProtected(route == .main)
            updateEmergencyLockMonitoring(for: route)
            updateLeakAttemptMonitoring(for: route)
            if route == .main {
                checkWhatsNew()
            }
            // Distinct entry moments call for distinct tactile feedback:
            // onboarding/setup first-run is celebratory (.success),
            // unlock is a "session opened" tap (.selectionChanged),
            // any route change after first launch is a soft transition cue.
            if oldRoute != route {
                switch route {
                case .main:
                    HapticFeedback.selectionChanged()
                case .unlock:
                    HapticFeedback.mediumImpact()
                case .setup, .onboarding:
                    HapticFeedback.selectionChanged()
                }
            }
        }
        .vaultSheet(isPresented: $showWhatsNew, detents: [.large]) {
            NewFeaturesSheet(
                features: WhatsNew.currentFeatures,
                onDismiss: { WhatsNew.markAsShown() }
            )
        }
        .onChange(of: config.securityEmergencyLockEnabled) { _, _ in
            updateEmergencyLockMonitoring(for: coordinator.route)
        }
        .onChange(of: quickActions.pending) { _, pending in
            guard let pending else { return }
            handleHomeScreenQuickAction(pending)
        }
        .alert(L10n.quickActionDataLossWarningTitle, isPresented: $showQuickActionDataLossAlert) {
            Button(L10n.ok, role: .cancel) {}
        } message: {
            Text(L10n.quickActionDataLossWarningSubtitle)
        }
    }

    private func handleHomeScreenQuickAction(_ action: HomeScreenQuickActionRouter.PendingAction) {
        defer { quickActions.clearPending() }

        switch action {
        case .shareApp:
            HomeScreenQuickActions.presentShareAppStore()
        case .dataLossWarning:
            showQuickActionDataLossAlert = true
        }
    }

    private func checkWhatsNew() {
        guard WhatsNew.shouldPresent else { return }
        Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            if coordinator.route == .main {
                showWhatsNew = true
            }
        }
    }

    private func updateEmergencyLockMonitoring(for route: AppRoute) {
        if route == .main,
           !session.isDecoySession,
           config.securityEmergencyLockEnabled {
            EmergencyLockMonitor.shared.start {
                // Distinct warning haptic for involuntary lock events so the
                // user gets an unmistakable "this just happened" cue.
                HapticFeedback.notification(.warning)
                coordinator.lock()
            }
        } else {
            EmergencyLockMonitor.shared.stop()
        }
    }

    private func updateLeakAttemptMonitoring(for route: AppRoute) {
        if route == .main {
            LeakAttemptLockMonitor.shared.start { kind in
                HapticFeedback.notification(.warning)
                coordinator.lockDueToLeakAttempt(kind)
            }
        } else {
            LeakAttemptLockMonitor.shared.stop()
        }
    }
}

// MARK: - Home screen quick actions

enum HomeScreenQuickActionKind: String {
    case shareApp = "com.secretsnap.app.quickAction.shareApp"
    case dataLossWarning = "com.secretsnap.app.quickAction.dataLossWarning"
}

@MainActor
final class HomeScreenQuickActionRouter: ObservableObject {
    enum PendingAction: Equatable {
        case shareApp
        case dataLossWarning
    }

    static let shared = HomeScreenQuickActionRouter()

    @Published private(set) var pending: PendingAction?

    func enqueue(_ action: PendingAction) {
        pending = action
    }

    func clearPending() {
        pending = nil
    }
}

enum HomeScreenQuickActions {
    /// Home-screen quick actions must be registered at runtime with **resolved**
    /// localized strings. Info.plist `UIApplicationShortcutItemTitle` keys are
    /// looked up in `InfoPlist.strings`, not `Localizable.xcstrings`, so catalog
    /// keys would appear verbatim on the menu.

    static func configure(for application: UIApplication = .shared) {
        application.shortcutItems = makeShortcutItems()
    }

    static func makeShortcutItems() -> [UIApplicationShortcutItem] {
        [
            UIApplicationShortcutItem(
                type: HomeScreenQuickActionKind.shareApp.rawValue,
                localizedTitle: L10n.quickActionShareAppTitle,
                localizedSubtitle: nil,
                icon: UIApplicationShortcutIcon(systemImageName: "square.and.arrow.up"),
                userInfo: nil
            ),
            UIApplicationShortcutItem(
                type: HomeScreenQuickActionKind.dataLossWarning.rawValue,
                localizedTitle: L10n.quickActionDataLossWarningTitle,
                localizedSubtitle: L10n.quickActionDataLossWarningSubtitle,
                icon: UIApplicationShortcutIcon(systemImageName: "exclamationmark.triangle.fill"),
                userInfo: nil
            ),
        ]
    }

    @discardableResult
    static func handle(_ shortcutItem: UIApplicationShortcutItem) -> Bool {
        guard let kind = HomeScreenQuickActionKind(rawValue: shortcutItem.type) else { return false }
        let action: HomeScreenQuickActionRouter.PendingAction = switch kind {
        case .shareApp: .shareApp
        case .dataLossWarning: .dataLossWarning
        }
        dispatchToMain {
            HomeScreenQuickActionRouter.shared.enqueue(action)
        }
        return true
    }

    private static func dispatchToMain(_ work: @escaping @MainActor () -> Void) {
        if Thread.isMainThread {
            MainActor.assumeIsolated { work() }
        } else {
            DispatchQueue.main.async { work() }
        }
    }

    static func presentShareAppStore() {
        let url = RegionConfig.appStoreURL
        let message = L10n.quickActionShareAppMessage(url.absoluteString)
        let activityVC = UIActivityViewController(
            activityItems: [message, url],
            applicationActivities: nil
        )
        if let popover = activityVC.popoverPresentationController,
           let anchor = topMostViewController()?.view {
            popover.sourceView = anchor
            popover.sourceRect = CGRect(
                x: anchor.bounds.midX,
                y: anchor.bounds.midY,
                width: 0,
                height: 0
            )
            popover.permittedArrowDirections = []
        }
        topMostViewController()?.present(activityVC, animated: true)
    }

    private static func topMostViewController() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController
                ?? scene.windows.first?.rootViewController
        else { return nil }

        var top = root
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        HomeScreenQuickActions.configure(for: application)

        if let shortcutItem = launchOptions?[.shortcutItem] as? UIApplicationShortcutItem {
            _ = HomeScreenQuickActions.handle(shortcutItem)
        }

        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        HomeScreenQuickActions.configure(for: application)
    }

    func application(
        _ application: UIApplication,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        completionHandler: @escaping (Bool) -> Void
    ) {
        completionHandler(HomeScreenQuickActions.handle(shortcutItem))
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        if let shortcutItem = options.shortcutItem {
            _ = HomeScreenQuickActions.handle(shortcutItem)
        }

        let configuration = UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
        configuration.delegateClass = SecretSnapSceneDelegate.self
        return configuration
    }
}

final class SecretSnapSceneDelegate: UIResponder, UIWindowSceneDelegate {
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        if let shortcutItem = connectionOptions.shortcutItem {
            _ = HomeScreenQuickActions.handle(shortcutItem)
        }
    }

    func windowScene(
        _ windowScene: UIWindowScene,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        completionHandler: @escaping (Bool) -> Void
    ) {
        completionHandler(HomeScreenQuickActions.handle(shortcutItem))
    }
}
