import SwiftUI
import UIKit

// MARK: - Secure text canvas (UIKit core)

/// Configures UIKit's secure text-entry canvas used for screenshot blocking.
///
/// **Rendering mechanism:** Views hosted inside a secure `UITextField` subview are
/// composited as sensitive pixels. When WindowServer captures a screenshot or screen-
/// recording frame, those pixels are replaced with empty/black content **before** any
/// `userDidTakeScreenshotNotification` fires.
enum SecureTextCanvasInstaller {
    static func configure(_ field: UITextField) {
        field.isSecureTextEntry = true
        field.isUserInteractionEnabled = false
        field.inputView = UIView()
        field.inputAccessoryView = UIView()
        field.autocorrectionType = .no
        field.spellCheckingType = .no
        field.borderStyle = .none
        field.backgroundColor = .clear
        field.textColor = .clear
        field.tintColor = .clear
        field.text = " "
    }

    static func secureCanvas(in field: UITextField) -> UIView? {
        field.layoutIfNeeded()
        return field.subviews.first
    }

    static func prime(_ field: UITextField, in container: UIView) {
        container.layoutIfNeeded()
        _ = field.becomeFirstResponder()
        field.resignFirstResponder()
        container.endEditing(true)
    }
}

// MARK: - ScreenshotProtectionView (UIKit)

/// Hosts a single UIKit view inside the system secure text canvas.
///
/// **Display caveat (iOS 17+):** On many real devices, hosting scroll views, SwiftUI
/// roots, or full-screen viewers inside the secure canvas renders black on screen.
/// Use only for small, tested leaf surfaces — not gallery / viewer hierarchies.
final class ScreenshotProtectionView: UIView {
    private let secureField = UITextField()
    private weak var secureCanvas: UIView?
    private weak var protectedContentView: UIView?
    private var pendingSecureRetry = false
    private var didPrimeSecureField = false
    private var contentConstraints: [NSLayoutConstraint] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        installSecureField()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        installSecureField()
    }

    private func installSecureField() {
        backgroundColor = .clear
        SecureTextCanvasInstaller.configure(secureField)
        secureField.translatesAutoresizingMaskIntoConstraints = false
        addSubview(secureField)
        NSLayoutConstraint.activate([
            secureField.leadingAnchor.constraint(equalTo: leadingAnchor),
            secureField.trailingAnchor.constraint(equalTo: trailingAnchor),
            secureField.topAnchor.constraint(equalTo: topAnchor),
            secureField.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        primeSecureFieldIfNeeded()
        installProtectedContentIfNeeded()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        installProtectedContentIfNeeded()
    }

    func setProtectedContentView(_ view: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        protectedContentView = view
        installProtectedContentIfNeeded()
    }

    private func primeSecureFieldIfNeeded() {
        guard !didPrimeSecureField else { return }
        didPrimeSecureField = true
        SecureTextCanvasInstaller.prime(secureField, in: self)
    }

    private func installProtectedContentIfNeeded() {
        guard let content = protectedContentView else { return }
        if content.superview === secureCanvas { return }

        if let canvas = SecureTextCanvasInstaller.secureCanvas(in: secureField) {
            attach(content, to: canvas)
            return
        }

        layoutIfNeeded()
        scheduleSecureRetry()
    }

    private func scheduleSecureRetry() {
        guard !pendingSecureRetry else { return }
        pendingSecureRetry = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            pendingSecureRetry = false
            primeSecureFieldIfNeeded()
            installProtectedContentIfNeeded()
        }
    }

    private func attach(_ content: UIView, to canvas: UIView) {
        guard content.superview !== canvas else { return }

        if content.superview != nil {
            NSLayoutConstraint.deactivate(contentConstraints)
            content.removeFromSuperview()
        }

        secureCanvas = canvas
        canvas.isUserInteractionEnabled = true
        canvas.addSubview(content)
        contentConstraints = [
            content.leadingAnchor.constraint(equalTo: canvas.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: canvas.trailingAnchor),
            content.topAnchor.constraint(equalTo: canvas.topAnchor),
            content.bottomAnchor.constraint(equalTo: canvas.bottomAnchor),
        ]
        NSLayoutConstraint.activate(contentConstraints)
    }
}

// MARK: - UIViewController host (UIKit)

final class ScreenshotProtectionViewController: UIViewController {
    private let protectionView = ScreenshotProtectionView()

    override func loadView() {
        view = protectionView
    }

    func setProtectedContentView(_ contentView: UIView) {
        protectionView.setProtectedContentView(contentView)
    }
}

// MARK: - SwiftUI bridge

/// Wraps any SwiftUI content in a secure UIKit host. Use on sensitive leaf surfaces
/// (e.g. decrypted media viewers), not on the app root tree.
struct ScreenshotProtectionHost<Content: View>: UIViewControllerRepresentable {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    func makeUIViewController(context: Context) -> ScreenshotProtectionHostingController<Content> {
        ScreenshotProtectionHostingController(rootView: content)
    }

    func updateUIViewController(_ controller: ScreenshotProtectionHostingController<Content>, context: Context) {
        controller.rootView = content
    }
}

final class ScreenshotProtectionHostingController<Content: View>: UIViewController {
    var rootView: Content {
        didSet { hostingController.rootView = rootView }
    }

    private let protectionView = ScreenshotProtectionView()
    private let hostingController: UIHostingController<Content>

    init(rootView: Content) {
        self.rootView = rootView
        self.hostingController = UIHostingController(rootView: rootView)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        addChild(hostingController)
        hostingController.view.backgroundColor = .clear
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        protectionView.setProtectedContentView(hostingController.view)
        view = protectionView
        hostingController.didMove(toParent: self)
    }
}

// MARK: - Window-level privacy shield (app switcher / multitasking)

@MainActor
final class WindowPrivacyShield {
    static let shared = WindowPrivacyShield()

    private var overlayView: UIView?

    private init() {}

    func setVisible(_ visible: Bool) {
        if visible {
            guard let window = resolveKeyWindow() else { return }
            guard overlayView?.superview !== window else { return }

            overlayView?.removeFromSuperview()
            let overlay = UIView(frame: window.bounds)
            overlay.backgroundColor = .black
            overlay.isUserInteractionEnabled = false
            overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            overlay.accessibilityElementsHidden = true
            overlay.isAccessibilityElement = false
            window.addSubview(overlay)
            overlayView = overlay
        } else {
            overlayView?.removeFromSuperview()
            overlayView = nil
        }
    }

    private func resolveKeyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }
}

// MARK: - Scene coordinator (`applicationWillResignActive` equivalent)

@MainActor
final class ScreenshotProtectionCoordinator {
    static let shared = ScreenshotProtectionCoordinator()

    private(set) var protectsSensitiveContent = false
    private var scenePhase: ScenePhase = .active
    private var isScreenCaptured = UIScreen.main.isCaptured
    private var captureObserver: NSObjectProtocol?
    private var inactiveShieldTask: Task<Void, Never>?
    private var showInactiveShield = false

    private init() {
        captureObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.isScreenCaptured = UIScreen.main.isCaptured
                self?.refreshWindowShield()
            }
        }
    }

    func setSensitiveContentProtected(_ enabled: Bool) {
        protectsSensitiveContent = enabled
        ScreenCaptureProtector.shared.setSensitiveContentProtected(enabled)
        if !enabled {
            inactiveShieldTask?.cancel()
            showInactiveShield = false
        }
        refreshWindowShield()
    }

    /// Call from SwiftUI `scenePhase` or `SceneDelegate.sceneWillResignActive`.
    func handleScenePhase(_ phase: ScenePhase) {
        scenePhase = phase

        inactiveShieldTask?.cancel()
        if phase == .active {
            showInactiveShield = false
            refreshWindowShield()
            return
        }

        if phase == .inactive {
            // Debounce: keyboard dismissal also triggers `.inactive` briefly.
            inactiveShieldTask = Task {
                try? await Task.sleep(for: .milliseconds(320))
                guard !Task.isCancelled, scenePhase == .inactive else { return }
                showInactiveShield = true
                refreshWindowShield()
            }
            return
        }

        showInactiveShield = true
        refreshWindowShield()
    }

    private func refreshWindowShield() {
        guard protectsSensitiveContent else {
            WindowPrivacyShield.shared.setVisible(false)
            return
        }
        let shouldShield = isScreenCaptured
            || scenePhase == .background
            || showInactiveShield
        WindowPrivacyShield.shared.setVisible(shouldShield)
    }
}

// MARK: - SwiftUI modifier

struct ScreenshotProtectionModifier: ViewModifier {
    let secureContent: Bool

    @Environment(\.scenePhase) private var scenePhase
    @State private var isScreenCaptured = UIScreen.main.isCaptured

    private var shouldShowInTreeOverlay: Bool {
        guard secureContent else { return false }
        return isScreenCaptured || scenePhase == .background
    }

    func body(content: Content) -> some View {
        ZStack {
            content
                .privacySensitive(secureContent)

            if shouldShowInTreeOverlay {
                Color.black
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIScreen.capturedDidChangeNotification)) { _ in
            isScreenCaptured = UIScreen.main.isCaptured
        }
        .onAppear {
            isScreenCaptured = UIScreen.main.isCaptured
        }
    }
}

extension View {
    /// App-level recording / multitasking privacy. Pixel-level screenshot block is applied
    /// per leaf UIKit surface via `ScreenshotProtectionView` (see media viewer).
    func screenshotProtection(secureContent: Bool = true) -> some View {
        modifier(ScreenshotProtectionModifier(secureContent: secureContent))
    }
}

typealias AntiLeakShieldModifier = ScreenshotProtectionModifier
