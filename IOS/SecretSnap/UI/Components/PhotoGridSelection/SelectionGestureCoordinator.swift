import CoreGraphics
import Foundation

// MARK: - Interaction context & phase

/// Controls intent-detection delay before committing to marquee selection.
enum SelectionInteractionContext: Equatable, Sendable {
    /// Full-screen picker or explicit multi-select toolbar — **0 ms** intent delay.
    case pickerOrActiveSelection
    /// Browse grid — **150 ms** intent window to disambiguate scroll vs select.
    case browse
}

enum SelectionInteractionPhase: Equatable {
    case idle
    case intentPending(
        startContentPoint: CGPoint,
        startLocationInScrollView: CGPoint,
        startedAt: CFAbsoluteTime,
        contentOffsetAtStart: CGFloat
    )
    case scrolling
    case selecting(MarqueeSession)

    /// True while a finger is down and the coordinator owns the gesture.
    var isGestureActive: Bool {
        switch self {
        case .idle: false
        case .intentPending, .scrolling, .selecting: true
        }
    }
}

/// Active drag-path selection session (content coordinates throughout).
struct MarqueeSession: Equatable {
    var startContentPoint: CGPoint
    var currentContentPoint: CGPoint
    var anchorSelects: Bool
    var selectionAtStart: Set<String>
    var lastSamplePoint: CGPoint?
}

// MARK: - Gesture I/O (UIKit-agnostic)

enum SelectionGestureEvent: Equatable {
    case began
    case moved
    case ended
    case cancelled
}

struct SelectionGestureSample: Equatable {
    let event: SelectionGestureEvent
    /// Touch location in **scroll view bounds** space (viewport, not content).
    let locationInScrollView: CGPoint
    let contentOffsetY: CGFloat
    let timestamp: CFAbsoluteTime
}

struct SelectionGestureOutcome: Equatable {
    let phase: SelectionInteractionPhase
    /// When `false`, the host must set `UIScrollView.isScrollEnabled = false`.
    let isScrollEnabled: Bool
    /// IDs flipped during this sample (empty if unchanged).
    let toggledIDs: Set<String>
    /// Edge auto-scroll hint (viewport Y of finger).
    let autoScrollFingerY: CGFloat?
    /// Cell under finger during intent-pending press-down (nil when scrolling/selecting/idle).
    let pressedID: String?
}

// MARK: - Thresholds

enum SelectionGestureThresholds {
    static let tapDistance: CGFloat = 12
    static let intentDistance: CGFloat = 10
    static let browseIntentDelay: TimeInterval = 0.15
    static let scrollOffsetHandoff: CGFloat = 4
    static let scrollFlickVelocity: CGFloat = 450
    static let scrollFlickAxisRatio: CGFloat = 1.35
}

// MARK: - Coordinator

/// Gesture intent state machine: idle → intentPending → selecting | scrolling.
///
/// - Does **not** reference SwiftUI views or `UIScrollView` directly.
/// - Mutates selection through `PhotoGridSelectionStoring`.
/// - Exposes `isScrollEnabled` so the host can lock scrolling during `.selecting`.
@MainActor
final class SelectionGestureCoordinator {
    private(set) var phase: SelectionInteractionPhase = .idle
    private(set) var isScrollEnabled: Bool = true

    let context: SelectionInteractionContext
    private weak var store: PhotoGridSelectionStoring?

    /// Ordered item IDs matching grid layout indices.
    var orderedIDs: [String] = []
    var gridWidth: CGFloat = 0
    var columnCount: Int = 3
    var spacing: CGFloat = 2

    /// When set, tap / anchor resolution uses `UICollectionView.indexPathForItem(at:)`
    /// instead of pure layout math — eliminates drift vs on-screen cell frames.
    var itemHitTester: ((CGPoint) -> String?)?

    private var lastSampleInScroll: CGPoint = .zero
    private var lastSampleTime: CFAbsoluteTime = 0
    private var lastCommittedSelection: Set<String> = []

    init(context: SelectionInteractionContext, store: PhotoGridSelectionStoring) {
        self.context = context
        self.store = store
    }

    var intentDelay: TimeInterval {
        switch context {
        case .pickerOrActiveSelection: 0
        case .browse: SelectionGestureThresholds.browseIntentDelay
        }
    }

    func reset() {
        phase = .idle
        isScrollEnabled = true
        lastCommittedSelection = store?.selectedIDs ?? []
    }

    /// Re-applies marquee hit-testing after edge auto-scroll moves `contentOffset`
    /// while the finger stays at a fixed viewport location.
    @discardableResult
    func handleAutoScrollTick(
        locationInScrollView: CGPoint,
        contentOffsetY: CGFloat
    ) -> SelectionGestureOutcome {
        guard case .selecting(var session) = phase, let store else {
            return SelectionGestureOutcome(
                phase: phase,
                isScrollEnabled: isScrollEnabled,
                toggledIDs: [],
                autoScrollFingerY: nil,
                pressedID: nil
            )
        }

        session.currentContentPoint = PhotoGridContentCoordinate.contentPoint(
            locationInScrollView: locationInScrollView,
            contentOffsetY: contentOffsetY
        )
        phase = .selecting(session)
        let toggled = applyMarquee(session: session, store: store)

        return SelectionGestureOutcome(
            phase: phase,
            isScrollEnabled: isScrollEnabled,
            toggledIDs: toggled,
            autoScrollFingerY: locationInScrollView.y,
            pressedID: nil
        )
    }

    /// Primary entry point for touch streams from UIKit bridge (Phase 2).
    @discardableResult
    func handleGesture(_ sample: SelectionGestureSample) -> SelectionGestureOutcome {
        guard let store else {
            return SelectionGestureOutcome(
                phase: phase,
                isScrollEnabled: true,
                toggledIDs: [],
                autoScrollFingerY: nil,
                pressedID: nil
            )
        }

        let contentPoint = PhotoGridContentCoordinate.contentPoint(
            locationInScrollView: sample.locationInScrollView,
            contentOffsetY: sample.contentOffsetY
        )

        var toggled: Set<String> = []

        switch sample.event {
        case .began:
            HapticFeedback.prepareLightImpact()
            beginTouch(at: contentPoint, sample: sample)

        case .moved:
            toggled = handleMoved(
                contentPoint: contentPoint,
                sample: sample,
                store: store
            )

        case .ended, .cancelled:
            toggled = handleEnded(
                contentPoint: contentPoint,
                sample: sample,
                store: store
            )
        }

        lastSampleInScroll = sample.locationInScrollView
        lastSampleTime = sample.timestamp

        let autoScrollY: CGFloat? = {
            if case .selecting = phase { return sample.locationInScrollView.y }
            return nil
        }()

        return SelectionGestureOutcome(
            phase: phase,
            isScrollEnabled: isScrollEnabled,
            toggledIDs: toggled,
            autoScrollFingerY: autoScrollY,
            pressedID: pressedItemID(at: contentPoint, locationInScrollView: sample.locationInScrollView)
        )
    }

    /// Press-down highlight — active only while disambiguating scroll vs select.
    private func pressedItemID(at contentPoint: CGPoint, locationInScrollView: CGPoint) -> String? {
        guard case .intentPending = phase else { return nil }
        return resolveItemID(contentPoint: contentPoint, locationInScrollView: locationInScrollView)
    }

    // MARK: - Touch lifecycle

    private func beginTouch(at contentPoint: CGPoint, sample: SelectionGestureSample) {
        phase = .intentPending(
            startContentPoint: contentPoint,
            startLocationInScrollView: sample.locationInScrollView,
            startedAt: sample.timestamp,
            contentOffsetAtStart: sample.contentOffsetY
        )
        isScrollEnabled = true
        lastSampleInScroll = sample.locationInScrollView
        lastSampleTime = sample.timestamp
        lastCommittedSelection = store?.selectedIDs ?? []
    }

    private func handleMoved(
        contentPoint: CGPoint,
        sample: SelectionGestureSample,
        store: PhotoGridSelectionStoring
    ) -> Set<String> {
        switch phase {
        case .idle:
            return []

        case .intentPending(let start, let startLocationInScroll, let startedAt, let offsetAtStart):
            let translation = CGSize(
                width: contentPoint.x - start.x,
                height: contentPoint.y - start.y
            )
            let distance = hypot(translation.width, translation.height)

            if abs(sample.contentOffsetY - offsetAtStart) > SelectionGestureThresholds.scrollOffsetHandoff,
               distance < SelectionGestureThresholds.intentDistance {
                phase = .scrolling
                isScrollEnabled = true
                return []
            }

            guard distance >= SelectionGestureThresholds.intentDistance else { return [] }

            let dt = max(0.001, sample.timestamp - lastSampleTime)
            let velocityY = (sample.locationInScrollView.y - lastSampleInScroll.y) / CGFloat(dt)

            if isScrollFlickIntent(translation: translation, velocityY: velocityY) {
                phase = .scrolling
                isScrollEnabled = true
                return []
            }

            let elapsed = sample.timestamp - startedAt
            guard elapsed >= intentDelay else { return [] }

            return beginSelecting(
                at: start,
                startLocationInScrollView: startLocationInScroll,
                current: contentPoint,
                store: store
            )

        case .scrolling:
            return []

        case .selecting(var session):
            session.currentContentPoint = contentPoint
            phase = .selecting(session)
            return applyMarquee(session: session, store: store)
        }
    }

    private func handleEnded(
        contentPoint: CGPoint,
        sample: SelectionGestureSample,
        store: PhotoGridSelectionStoring
    ) -> Set<String> {
        defer {
            phase = .idle
            isScrollEnabled = true
        }

        switch phase {
        case .intentPending(let start, let startLocationInScroll, _, _):
            let distance = hypot(contentPoint.x - start.x, contentPoint.y - start.y)
            guard distance < SelectionGestureThresholds.tapDistance else { return [] }
            guard let id = resolveItemID(
                contentPoint: start,
                locationInScrollView: startLocationInScroll
            ) else {
                return []
            }
            let next = toggledSet(lastCommittedSelection, id: id)
            let flipped = store.applyDelta(from: lastCommittedSelection, to: next)
            lastCommittedSelection = store.selectedIDs
            return flipped

        case .selecting(var session):
            session.currentContentPoint = contentPoint
            let flipped = applyMarquee(session: session, store: store)
            lastCommittedSelection = store.selectedIDs
            return flipped

        case .idle, .scrolling:
            return []
        }
    }

    // MARK: - Marquee

    private func beginSelecting(
        at start: CGPoint,
        startLocationInScrollView: CGPoint,
        current: CGPoint,
        store: PhotoGridSelectionStoring
    ) -> Set<String> {
        let snapshot = store.selectedIDs
        lastCommittedSelection = snapshot

        let anchorSelects: Bool
        if let id = resolveItemID(
            contentPoint: start,
            locationInScrollView: startLocationInScrollView
        ) {
            anchorSelects = !snapshot.contains(id)
        } else {
            anchorSelects = true
        }

        let session = MarqueeSession(
            startContentPoint: start,
            currentContentPoint: current,
            anchorSelects: anchorSelects,
            selectionAtStart: snapshot,
            lastSamplePoint: nil
        )

        phase = .selecting(session)
        isScrollEnabled = false

        return applyMarquee(session: session, store: store)
    }

    private func applyMarquee(
        session: MarqueeSession,
        store: PhotoGridSelectionStoring
    ) -> Set<String> {
        guard gridWidth > 0, !orderedIDs.isEmpty else { return [] }

        let metrics = PhotoGridLayoutMetrics.resolve(
            width: gridWidth,
            columnCount: columnCount,
            spacing: spacing
        )

        let spanFullRows = fingerPastHorizontalEdge(session: session)
        let rect = selectionRect(session: session, spanFullRows: spanFullRows)

        var indexSet = Set(metrics.indices(intersecting: rect, spanFullRows: spanFullRows))
        if let last = session.lastSamplePoint {
            indexSet.formUnion(metrics.indices(alongSegmentFrom: last, to: session.currentContentPoint))
        }

        var updatedSession = session
        updatedSession.lastSamplePoint = session.currentContentPoint
        phase = .selecting(updatedSession)

        let intersecting = Set(indexSet.compactMap { index -> String? in
            orderedIDs.indices.contains(index) ? orderedIDs[index] : nil
        })

        var next = session.selectionAtStart
        if session.anchorSelects {
            next.formUnion(intersecting)
        } else {
            next.subtract(intersecting)
        }

        guard next != lastCommittedSelection else { return [] }

        let flipped = store.applyDelta(from: lastCommittedSelection, to: next)
        lastCommittedSelection = next
        return flipped
    }

    // MARK: - Geometry helpers (content space)

    private func resolveItemID(contentPoint: CGPoint, locationInScrollView: CGPoint) -> String? {
        if let id = itemHitTester?(locationInScrollView) {
            return id
        }
        guard let index = hitTestIndex(at: contentPoint), orderedIDs.indices.contains(index) else {
            return nil
        }
        return orderedIDs[index]
    }

    private func hitTestIndex(at contentPoint: CGPoint) -> Int? {
        guard gridWidth > 0 else { return nil }
        let metrics = PhotoGridLayoutMetrics.resolve(
            width: gridWidth,
            columnCount: columnCount,
            spacing: spacing
        )
        guard let index = metrics.index(at: contentPoint), orderedIDs.indices.contains(index) else {
            return nil
        }
        return index
    }

    private func selectionRect(session: MarqueeSession, spanFullRows: Bool) -> CGRect {
        var minX = min(session.startContentPoint.x, session.currentContentPoint.x)
        var maxX = max(session.startContentPoint.x, session.currentContentPoint.x)
        let minY = min(session.startContentPoint.y, session.currentContentPoint.y)
        let maxY = max(session.startContentPoint.y, session.currentContentPoint.y)

        if spanFullRows, gridWidth > 0 {
            minX = 0
            maxX = gridWidth
        } else if gridWidth > 0 {
            minX = max(0, minX)
            maxX = min(gridWidth, maxX)
        }

        return CGRect(
            x: minX,
            y: minY,
            width: max(maxX - minX, 1),
            height: max(maxY - minY, 1)
        )
    }

    private func fingerPastHorizontalEdge(session: MarqueeSession) -> Bool {
        guard gridWidth > 0 else { return false }
        return session.startContentPoint.x < 0
            || session.currentContentPoint.x < 0
            || session.startContentPoint.x > gridWidth
            || session.currentContentPoint.x > gridWidth
    }

    private func isScrollFlickIntent(translation: CGSize, velocityY: CGFloat) -> Bool {
        let dx = abs(translation.width)
        let dy = abs(translation.height)
        guard dy >= SelectionGestureThresholds.intentDistance else { return false }
        guard dy > dx * SelectionGestureThresholds.scrollFlickAxisRatio else { return false }
        return abs(velocityY) >= SelectionGestureThresholds.scrollFlickVelocity
    }

    private func toggledSet(_ current: Set<String>, id: String) -> Set<String> {
        var next = current
        if next.contains(id) {
            next.remove(id)
        } else {
            next.insert(id)
        }
        return next
    }
}
