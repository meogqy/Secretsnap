import Foundation
import SwiftUI
import UIKit

// MARK: - Locale refresh center

/// Publishes a refresh token when the system locale changes so SwiftUI bodies
/// re-evaluate dynamic `L10n` strings (static var accessors alone do not
/// invalidate views).
@MainActor
final class LocaleRefreshCenter: ObservableObject {
    static let shared = LocaleRefreshCenter()

    @Published private(set) var refreshToken = UUID()
    @Published private(set) var localeIdentifier = Locale.current.identifier

    private var observers: [NSObjectProtocol] = []

    private init() {
        observers.append(
            NotificationCenter.default.addObserver(
                forName: NSLocale.currentLocaleDidChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.bump()
                }
            }
        )
        observers.append(
            NotificationCenter.default.addObserver(
                forName: UIApplication.didBecomeActiveNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.syncWithSystemLocaleIfNeeded()
                }
            }
        )
    }

    deinit {
        MainActor.assumeIsolated {
            for token in observers {
                NotificationCenter.default.removeObserver(token)
            }
        }
    }

    /// Forces dependent views to rebuild.
    func bump() {
        localeIdentifier = Locale.current.identifier
        refreshToken = UUID()
        AssetTaskViewModel.shared.refreshLocalizedCopy()
        HomeScreenQuickActions.configure()
    }

    /// Catches language switches performed while the app was backgrounded.
    func syncWithSystemLocaleIfNeeded() {
        let current = Locale.current.identifier
        guard current != localeIdentifier else { return }
        bump()
    }

    func identityKey(for locale: Locale) -> String {
        "\(locale.identifier)|\(refreshToken.uuidString)"
    }
}

// MARK: - SwiftUI environment

@MainActor
private struct LocaleRefreshCenterKey: @preconcurrency EnvironmentKey {
    static let defaultValue = LocaleRefreshCenter.shared
}

extension EnvironmentValues {
    var localeRefreshCenter: LocaleRefreshCenter {
        get { self[LocaleRefreshCenterKey.self] }
        set { self[LocaleRefreshCenterKey.self] = newValue }
    }
}

// MARK: - View modifier

struct LocaleRefreshModifier: ViewModifier {
    @Environment(\.locale) private var locale
    @Environment(\.localeRefreshCenter) private var localeRefreshCenter

    func body(content: Content) -> some View {
        // Invalidate localized bodies without replacing view identity (preserves @State).
        let refreshKey = localeRefreshCenter.identityKey(for: locale)
        content.background {
            Color.clear
                .frame(width: 0, height: 0)
                .id(refreshKey)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Rebuild this subtree when `Environment(\.locale)` or the system locale changes.
    func refreshOnLocaleChange() -> some View {
        modifier(LocaleRefreshModifier())
    }
}

// MARK: - UIKit bridge

/// Observes `NSLocale.currentLocaleDidChangeNotification` for UIKit surfaces that
/// cache localized strings outside SwiftUI (e.g. custom `UIView` labels).
@MainActor
final class UIKitLocaleRefreshObserver {
    private var token: NSObjectProtocol?
    private let onRefresh: () -> Void

    init(onRefresh: @escaping () -> Void) {
        self.onRefresh = onRefresh
        token = NotificationCenter.default.addObserver(
            forName: NSLocale.currentLocaleDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.onRefresh()
            }
        }
    }

    deinit {
        MainActor.assumeIsolated {
            if let token {
                NotificationCenter.default.removeObserver(token)
            }
        }
    }

    /// Attach to a view that should redraw when locale changes.
    static func attach(to view: UIView, refresh: @escaping () -> Void) -> UIKitLocaleRefreshObserver {
        let observer = UIKitLocaleRefreshObserver {
            refresh()
            view.setNeedsDisplay()
            view.setNeedsLayout()
            view.layoutIfNeeded()
        }
        objc_setAssociatedObject(
            view,
            &AssociatedKeys.localeRefreshObserver,
            observer,
            .OBJC_ASSOCIATION_RETAIN_NONATOMIC
        )
        return observer
    }
}

@MainActor
private enum AssociatedKeys {
    static var localeRefreshObserver: UInt8 = 0
}

/// Convenience for `UIViewControllerRepresentable` hosts.
extension UIView {
    func observeLocaleChanges(refresh: @escaping () -> Void) {
        _ = UIKitLocaleRefreshObserver.attach(to: self, refresh: refresh)
    }
}

extension UIViewController {
    func observeLocaleChanges(refresh: @escaping () -> Void) {
        _ = UIKitLocaleRefreshObserver.attach(to: view, refresh: refresh)
    }
}
