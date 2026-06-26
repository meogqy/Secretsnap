import SwiftUI
import UIKit

// MARK: - Configuration

/// Tunable constants for Photos-style interactive dismiss.
struct SwipeDismissConfiguration {
    /// Fraction of screen height required to finish dismiss on slow release.
    var dismissDistanceRatio: CGFloat = 0.22
    /// Downward velocity (pt/s) that completes dismiss even below distance threshold.
    var dismissVelocityThreshold: CGFloat = 1_200
    /// Minimum scale applied to the presenting (background) controller during drag.
    var backgroundScaleMin: CGFloat = 0.92
    /// Minimum scale of the detail card while dragging.
    var detailScaleMin: CGFloat = 0.88
    /// Corner radius at full dismiss progress (detail + background, same frame).
    var dismissCornerRadius: CGFloat = 12
    /// Rubber-band damping for over-drag.
    var rubberBandFactor: CGFloat = 0.55
    /// Dimming alpha on the presentation container (modal path).
    var maxDimmingAlpha: CGFloat = 0.45
    /// Interactive drag curve — sqrt mimics Apple pull resistance (visual lags finger early).
    var interactiveProgressExponent: CGFloat = 0.5
    /// Spring matching SwiftUI `.spring(response: 0.4, dampingFraction: 0.8)`.
    var finishSpringResponse: TimeInterval = 0.4
    var finishSpringDamping: CGFloat = 0.8
    var cancelSpringResponse: TimeInterval = 0.4
    var cancelSpringDamping: CGFloat = 0.8
}

// MARK: - Progress curve

enum SwipeDismissProgressCurve {
    /// Maps linear drag completion to visual/interactive percent with Apple-like resistance.
    static func interactivePercent(fromLinear linear: CGFloat, exponent: CGFloat = 0.5) -> CGFloat {
        let clamped = min(max(linear, 0), 1)
        guard clamped > 0 else { return 0 }
        return pow(clamped, exponent)
    }

    /// Cubic-bezier ease-out alternative (slow start, accelerates) — optional tuning path.
    static func cubicBezierEaseOut(_ t: CGFloat) -> CGFloat {
        let clamped = min(max(t, 0), 1)
        // Approximate (0.32, 0, 0.2, 1) — common iOS ease-out control point.
        return clamped * (2 - clamped)
    }
}

// MARK: - Spring helper

private extension SwipeDismissConfiguration {
    func finishAnimator(animations: @escaping () -> Void) -> UIViewPropertyAnimator {
        UIViewPropertyAnimator(duration: finishSpringResponse, dampingRatio: finishSpringDamping, animations: animations)
    }

    func cancelAnimator(animations: @escaping () -> Void) -> UIViewPropertyAnimator {
        UIViewPropertyAnimator(duration: cancelSpringResponse, dampingRatio: cancelSpringDamping, animations: animations)
    }
}

// MARK: - Interactive transition (modal path)

final class SwipeDismissInteractiveTransition: UIPercentDrivenInteractiveTransition {
    private(set) var interactionInProgress = false

    func startInteraction() {
        interactionInProgress = true
    }

    func endInteraction(shouldFinish: Bool) {
        interactionInProgress = false
        if shouldFinish {
            finish()
        } else {
            cancel()
        }
    }
}

// MARK: - Animator (modal path)

final class SwipeDismissAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    enum Direction { case present, dismiss }

    let direction: Direction
    private let config: SwipeDismissConfiguration

    init(direction: Direction, configuration: SwipeDismissConfiguration = SwipeDismissConfiguration()) {
        self.direction = direction
        self.config = configuration
    }

    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        0.38
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        switch direction {
        case .present:
            animatePresent(using: transitionContext)
        case .dismiss:
            animateDismiss(using: transitionContext)
        }
    }

    private func animatePresent(using context: UIViewControllerContextTransitioning) {
        guard
            let toView = context.view(forKey: .to),
            let toVC = context.viewController(forKey: .to)
        else {
            context.completeTransition(false)
            return
        }

        let container = context.containerView
        let finalFrame = context.finalFrame(for: toVC)
        container.addSubview(toView)
        toView.frame = finalFrame
        toView.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
        toView.alpha = 0.92

        let animator = config.finishAnimator {
            toView.transform = .identity
            toView.alpha = 1
        }
        animator.addCompletion { position in
            context.completeTransition(position == .end)
        }
        animator.startAnimation()
    }

    private func animateDismiss(using context: UIViewControllerContextTransitioning) {
        guard let fromView = context.view(forKey: .from) else {
            context.completeTransition(false)
            return
        }

        let corner = config.dismissCornerRadius
        let animator = config.finishAnimator {
            fromView.transform = CGAffineTransform(translationX: 0, y: fromView.bounds.height * 0.35)
                .scaledBy(x: self.config.detailScaleMin, y: self.config.detailScaleMin)
            fromView.alpha = 0.85
            fromView.layer.cornerRadius = corner
            fromView.clipsToBounds = true
        }
        animator.addCompletion { position in
            let finished = position == .end && !context.transitionWasCancelled
            if finished {
                fromView.removeFromSuperview()
            } else {
                fromView.transform = .identity
                fromView.alpha = 1
                fromView.layer.cornerRadius = 0
                fromView.clipsToBounds = false
            }
            context.completeTransition(finished)
        }
        animator.startAnimation()
    }
}

// MARK: - Presentation controller (modal path)

final class SwipeDismissPresentationController: UIPresentationController {
    private let config: SwipeDismissConfiguration
    private let dimmingView = UIView()
    private var presentationAnimator: UIViewPropertyAnimator?

    init(
        presentedViewController: UIViewController,
        presenting presentingViewController: UIViewController?,
        configuration: SwipeDismissConfiguration = SwipeDismissConfiguration()
    ) {
        self.config = configuration
        super.init(presentedViewController: presentedViewController, presenting: presentingViewController)
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(config.maxDimmingAlpha)
        dimmingView.alpha = 0
    }

    override func presentationTransitionWillBegin() {
        guard let containerView else { return }
        dimmingView.frame = containerView.bounds
        dimmingView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        containerView.insertSubview(dimmingView, at: 0)

        presentedViewController.transitionCoordinator?.animate(alongsideTransition: { _ in
            self.dimmingView.alpha = 1
            self.applyParallax(progress: 0)
        })
    }

    override func dismissalTransitionWillBegin() {
        presentedViewController.transitionCoordinator?.animate(alongsideTransition: { _ in
            self.dimmingView.alpha = 0
            self.applyParallax(progress: 1)
        })
    }

    override func containerViewDidLayoutSubviews() {
        super.containerViewDidLayoutSubviews()
        presentedView?.frame = frameOfPresentedViewInContainerView
        dimmingView.frame = containerView?.bounds ?? .zero
    }

    func updateInteractiveProgress(_ linearProgress: CGFloat) {
        let percent = SwipeDismissProgressCurve.interactivePercent(
            fromLinear: linearProgress,
            exponent: config.interactiveProgressExponent
        )
        setDimmingAlpha(max(0, 1 - percent))
        applyDismissVisuals(progress: percent, detailView: presentedView, backgroundView: presentingViewController.view)
    }

    func setDimmingAlpha(_ alpha: CGFloat) {
        dimmingView.alpha = alpha
    }

    /// Background scale + corner radius update in one pass (same frame).
    private func applyDismissVisuals(progress: CGFloat, detailView: UIView?, backgroundView: UIView?) {
        let corner = config.dismissCornerRadius * progress
        let bgScale = config.backgroundScaleMin + (1 - config.backgroundScaleMin) * (1 - progress)

        if let backgroundView {
            backgroundView.transform = CGAffineTransform(scaleX: bgScale, y: bgScale)
            backgroundView.layer.cornerRadius = corner
            backgroundView.clipsToBounds = corner > 0.001
        }

        if let detailView {
            let detailScale = config.detailScaleMin + (1 - config.detailScaleMin) * (1 - progress)
            detailView.transform = CGAffineTransform(scaleX: detailScale, y: detailScale)
            detailView.layer.cornerRadius = corner
            detailView.clipsToBounds = corner > 0.001
        }
    }

    private func applyParallax(progress: CGFloat) {
        applyDismissVisuals(
            progress: progress,
            detailView: presentedView,
            backgroundView: presentingViewController.view
        )
    }

    override func dismissalTransitionDidEnd(_ completed: Bool) {
        guard completed else { return }
        if let presentingView = presentingViewController.view {
            presentingView.transform = .identity
            presentingView.layer.cornerRadius = 0
            presentingView.clipsToBounds = false
        }
        presentedView?.transform = .identity
        presentedView?.layer.cornerRadius = 0
        presentedView?.clipsToBounds = false
    }
}

// MARK: - Transition delegate (modal path)

final class SwipeDismissTransitionDelegate: NSObject, UIViewControllerTransitioningDelegate {
    let interactionController = SwipeDismissInteractiveTransition()
    private let config: SwipeDismissConfiguration

    init(configuration: SwipeDismissConfiguration = SwipeDismissConfiguration()) {
        self.config = configuration
    }

    func presentationController(
        forPresented presented: UIViewController,
        presenting: UIViewController?,
        source: UIViewController
    ) -> UIPresentationController? {
        SwipeDismissPresentationController(
            presentedViewController: presented,
            presenting: presenting,
            configuration: config
        )
    }

    func animationController(
        forPresented presented: UIViewController,
        presenting: UIViewController,
        source: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        SwipeDismissAnimator(direction: .present, configuration: config)
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        SwipeDismissAnimator(direction: .dismiss, configuration: config)
    }

    func interactionControllerForDismissal(using animator: UIViewControllerAnimatedTransitioning) -> UIViewControllerInteractiveTransitioning? {
        interactionController.interactionInProgress ? interactionController : nil
    }
}

// MARK: - Swipe dismiss manager

/// Attach to any detail `UIViewController` for Photos-style vertical swipe dismiss.
///
/// **Gesture competition with embedded scroll/zoom**
/// - `gestureRecognizerShouldBegin` requires downward-dominant velocity, `zoomScale ≈ 1`,
///   and scroll views at top edge (contentOffset ≤ 0).
/// - Does **not** recognize simultaneously with scroll pans — dismiss only wins when the
///   scroll view cannot consume the vertical drag (at rest, un-zoomed, top edge).
final class SwipeDismissManager: NSObject {
    enum Mode {
        /// Navigation push / SwiftUI `NavigationStack` — animates transforms locally then calls `onDismiss`.
        case embedded
        /// `modalPresentationStyle = .custom` — drives `UIPercentDrivenInteractiveTransition`.
        case modal(SwipeDismissTransitionDelegate)
    }

    private let panRecognizer = UIPanGestureRecognizer()
    private var configuration = SwipeDismissConfiguration()
    private var mode: Mode = .embedded
    private var onDismiss: (() -> Void)?
    private weak var hostViewController: UIViewController?
    private weak var presentationController: SwipeDismissPresentationController?

    private var activeAnimator: UIViewPropertyAnimator?
    private var isDragging = false
    private var isEnabled = true

    /// Optional scroll views to consult; if empty, hit-tests the view hierarchy at touch location.
    var trackedScrollViews: [WeakScrollView] = []

    override init() {
        super.init()
        panRecognizer.addTarget(self, action: #selector(handlePan(_:)))
        panRecognizer.delegate = self
        panRecognizer.maximumNumberOfTouches = 1
    }

    func configure(
        mode: Mode = .embedded,
        configuration: SwipeDismissConfiguration = SwipeDismissConfiguration(),
        isEnabled: Bool = true,
        onDismiss: @escaping () -> Void
    ) {
        self.mode = mode
        self.configuration = configuration
        self.isEnabled = isEnabled
        self.onDismiss = onDismiss
    }

    func attach(to viewController: UIViewController) {
        if hostViewController === viewController, panRecognizer.view != nil { return }
        detach()
        hostViewController = viewController
        viewController.view.addGestureRecognizer(panRecognizer)

        if case .modal = mode {
            viewController.modalPresentationStyle = .custom
        }
    }

    func detach() {
        panRecognizer.view?.removeGestureRecognizer(panRecognizer)
        hostViewController = nil
        presentationController = nil
        activeAnimator?.stopAnimation(true)
        activeAnimator = nil
        resetTransforms(animated: false)
    }

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        if !enabled {
            cancelDrag(animated: true)
        }
    }

    // MARK: Pan handling

    @objc private func handlePan(_ pan: UIPanGestureRecognizer) {
        guard isEnabled, let hostView = hostViewController?.view else { return }

        switch pan.state {
        case .began:
            isDragging = true
            activeAnimator?.stopAnimation(true)
            activeAnimator = nil
            if case .modal(let delegate) = mode {
                delegate.interactionController.startInteraction()
                hostViewController?.dismiss(animated: true)
            }
        case .changed:
            let translation = rubberBandTranslation(max(0, pan.translation(in: hostView).y))
            let linearProgress = linearProgress(for: translation, in: hostView)
            updateInteractiveTransition(linearProgress: linearProgress, translation: translation)
        case .ended, .cancelled:
            let velocity = pan.velocity(in: hostView).y
            let translation = max(0, pan.translation(in: hostView).y)
            let shouldFinish = shouldCompleteDismiss(translation: translation, velocity: velocity, in: hostView)
            if case .modal(let delegate) = mode {
                delegate.interactionController.endInteraction(shouldFinish: shouldFinish)
            } else {
                finishDrag(shouldDismiss: shouldFinish)
            }
            isDragging = false
        default:
            break
        }
    }

    private func finishDrag(shouldDismiss: Bool) {
        guard let hostView = hostViewController?.view else { return }

        if shouldDismiss {
            let animator = configuration.finishAnimator {
                self.applyDismissVisuals(progress: 1, translation: hostView.bounds.height * 0.4)
            }
            animator.addCompletion { [weak self] position in
                guard let self, position == .end else { return }
                self.resetTransforms(animated: false)
                self.onDismiss?()
            }
            activeAnimator = animator
            animator.startAnimation()
        } else {
            cancelDrag(animated: true)
        }
    }

    private func cancelDrag(animated: Bool) {
        guard animated else {
            resetTransforms(animated: false)
            return
        }
        let animator = configuration.cancelAnimator {
            self.resetTransforms(animated: false)
        }
        activeAnimator = animator
        animator.startAnimation()
    }

    // MARK: Interactive transition

    /// Maps finger travel to curved visual progress and drives detail + background in one frame.
    private func updateInteractiveTransition(linearProgress: CGFloat, translation: CGFloat) {
        let percent = SwipeDismissProgressCurve.interactivePercent(
            fromLinear: linearProgress,
            exponent: configuration.interactiveProgressExponent
        )
        applyDismissVisuals(progress: percent, translation: translation)

        if case .modal(let delegate) = mode {
            delegate.interactionController.update(percent)
            if let pc = hostViewController?.presentationController as? SwipeDismissPresentationController {
                presentationController = pc
                pc.setDimmingAlpha(max(0, 1 - percent))
            }
        }
    }

    // MARK: Transforms

    /// Detail translation + shared corner radius + background scale — always applied together.
    private func applyDismissVisuals(progress: CGFloat, translation: CGFloat) {
        guard let hostView = hostViewController?.view else { return }
        let corner = configuration.dismissCornerRadius * progress
        let detailScale = configuration.detailScaleMin + (1 - configuration.detailScaleMin) * (1 - progress)

        hostView.transform = CGAffineTransform(translationX: 0, y: translation)
            .scaledBy(x: detailScale, y: detailScale)
        hostView.alpha = 1 - 0.12 * progress
        hostView.layer.cornerRadius = corner
        hostView.clipsToBounds = corner > 0.001

        if let backgroundView = underlyingPresentingView {
            let bgScale = configuration.backgroundScaleMin + (1 - configuration.backgroundScaleMin) * (1 - progress)
            backgroundView.transform = CGAffineTransform(scaleX: bgScale, y: bgScale)
            backgroundView.layer.cornerRadius = corner
            backgroundView.clipsToBounds = corner > 0.001
        }
    }

    private var underlyingPresentingView: UIView? {
        if let presenting = hostViewController?.presentingViewController?.view {
            return presenting
        }
        guard
            let nav = hostViewController?.navigationController,
            let host = hostViewController,
            let index = nav.viewControllers.firstIndex(of: host),
            index > 0
        else { return nil }
        return nav.viewControllers[index - 1].view
    }

    private func resetTransforms(animated: Bool) {
        let views = [hostViewController?.view, underlyingPresentingView].compactMap { $0 }
        let reset = {
            views.forEach {
                $0.transform = .identity
                $0.alpha = 1
                $0.layer.cornerRadius = 0
                $0.clipsToBounds = false
            }
            self.presentationController?.setDimmingAlpha(0)
        }
        if animated {
            configuration.cancelAnimator {
                reset()
            }.startAnimation()
        } else {
            reset()
        }
    }

    private func rubberBandTranslation(_ translation: CGFloat) -> CGFloat {
        guard let height = hostViewController?.view.bounds.height, height > 0 else { return translation }
        let limit = height * configuration.dismissDistanceRatio * 1.8
        if translation <= limit { return translation }
        let excess = translation - limit
        return limit + excess * configuration.rubberBandFactor
    }

    private func linearProgress(for translation: CGFloat, in view: UIView) -> CGFloat {
        let height = max(view.bounds.height, 1)
        return min(1, translation / (height * configuration.dismissDistanceRatio))
    }

    private func shouldCompleteDismiss(translation: CGFloat, velocity: CGFloat, in view: UIView) -> Bool {
        if velocity > configuration.dismissVelocityThreshold { return true }
        return linearProgress(for: translation, in: view) >= 1
    }

    // MARK: Scroll / zoom gating

    private func scrollView(for pan: UIPanGestureRecognizer) -> UIScrollView? {
        guard let hostView = hostViewController?.view else { return nil }
        let point = pan.location(in: hostView)

        for wrapper in trackedScrollViews {
            if let scroll = wrapper.scrollView, scroll.bounds.contains(pan.location(in: scroll)) || scroll.frame.contains(point) {
                return scroll
            }
        }

        var candidate: UIView? = hostView.hitTest(point, with: nil)
        while let view = candidate {
            if let scroll = view as? UIScrollView { return scroll }
            candidate = view.superview
        }
        return nil
    }

    private func isScrollViewAtTop(_ scroll: UIScrollView) -> Bool {
        let topEdge = -scroll.adjustedContentInset.top
        return scroll.contentOffset.y <= topEdge + 0.5
    }

    private func isDownwardPan(_ pan: UIPanGestureRecognizer) -> Bool {
        let velocity = pan.velocity(in: pan.view)
        let translation = pan.translation(in: pan.view)
        let downwardVelocity = velocity.y > 0
        let downwardTranslation = translation.y > 0
        guard downwardVelocity || downwardTranslation else { return false }

        if abs(velocity.y) + abs(velocity.x) > 1 {
            return downwardVelocity && abs(velocity.y) >= abs(velocity.x)
        }
        return downwardTranslation && abs(translation.y) >= abs(translation.x)
    }

    private func canBeginDismiss(with pan: UIPanGestureRecognizer) -> Bool {
        guard isDownwardPan(pan) else { return false }

        guard let scroll = scrollView(for: pan) else {
            // No scroll surface under finger — allow pure downward dismiss.
            return true
        }

        let zoomed = scroll.zoomScale > scroll.minimumZoomScale + 0.02
        if zoomed { return false }

        // Only intercept when the scroll view is pinned to its top edge.
        return isScrollViewAtTop(scroll)
    }
}

// MARK: - UIGestureRecognizerDelegate

extension SwipeDismissManager: UIGestureRecognizerDelegate {
    /// Do not recognize simultaneously — dismiss wins only after `gestureRecognizerShouldBegin`
    /// confirms top-edge + downward intent; scroll keeps vertical pans while contentOffset.y > 0.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        false
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard isEnabled, !isDragging, let pan = gestureRecognizer as? UIPanGestureRecognizer else { return false }
        return canBeginDismiss(with: pan)
    }
}

// MARK: - Weak scroll wrapper

final class WeakScrollView {
    weak var scrollView: UIScrollView?
    init(_ scrollView: UIScrollView) { self.scrollView = scrollView }
}

// MARK: - SwiftUI bridge

/// Zero-size installer that attaches `SwipeDismissManager` to the hosting view controller.
struct SwipeDismissInstaller: UIViewControllerRepresentable {
    var isEnabled: Bool = true
    let onDismiss: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        controller.view.isHidden = true
        controller.view.isUserInteractionEnabled = false
        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        context.coordinator.onDismiss = onDismiss
        context.coordinator.isEnabled = isEnabled

        DispatchQueue.main.async {
            guard let host = uiViewController.parent else { return }
            context.coordinator.attachIfNeeded(to: host)
        }
    }

    final class Coordinator {
        var onDismiss: (() -> Void)?
        var isEnabled = true
        private var manager: SwipeDismissManager?

        func attachIfNeeded(to host: UIViewController) {
            let manager = manager ?? SwipeDismissManager()
            manager.configure(isEnabled: isEnabled, onDismiss: { [weak self] in self?.onDismiss?() })
            manager.setEnabled(isEnabled)
            manager.attach(to: host)
            self.manager = manager
        }
    }
}

extension View {
    /// Photos-style interactive swipe-to-dismiss for detail surfaces pushed on a navigation stack.
    func interactiveSwipeDismiss(isEnabled: Bool = true, onDismiss: @escaping () -> Void) -> some View {
        background {
            SwipeDismissInstaller(isEnabled: isEnabled, onDismiss: onDismiss)
                .frame(width: 0, height: 0)
        }
    }
}

/// Prepare a UIKit detail controller for modal custom presentation with swipe dismiss.
enum SwipeDismissModalSupport {
    static func configure(_ viewController: UIViewController, onDismiss: (() -> Void)? = nil) -> SwipeDismissTransitionDelegate {
        let delegate = SwipeDismissTransitionDelegate()
        viewController.modalPresentationStyle = .custom
        viewController.transitioningDelegate = delegate
        if let onDismiss {
            let manager = SwipeDismissManager()
            manager.configure(mode: .modal(delegate), onDismiss: onDismiss)
            manager.attach(to: viewController)
        }
        return delegate
    }
}
