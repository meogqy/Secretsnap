import CoreGraphics
import XCTest
@testable import SecretSnap

final class PhotoGridSelectionArchitectureTests: XCTestCase {
    func testContentCoordinateAddsScrollOffset() {
        let point = PhotoGridContentCoordinate.contentPoint(
            locationInScrollView: CGPoint(x: 10, y: 20),
            contentOffsetY: 100
        )
        XCTAssertEqual(point.x, 10)
        XCTAssertEqual(point.y, 120)
    }

    func testLayoutMetricsIndexAtPoint() {
        let metrics = PhotoGridLayoutMetrics.resolve(width: 300, columnCount: 3, spacing: 2)
        // First cell center-ish
        XCTAssertEqual(metrics.index(at: CGPoint(x: 10, y: 10)), 0)
        // Second column, first row
        let secondColumnX = metrics.cellSize + metrics.spacing + 1
        XCTAssertEqual(metrics.index(at: CGPoint(x: secondColumnX, y: 10)), 1)
    }

    @MainActor
    func testSelectionStoreApplyDeltaUpdatesOnlyFlippedCells() throws {
        let store = PhotoGridSelectionStore()
        store.syncOrderedIDs(["a", "b", "c"], preservingSelection: false)

        let stateA = store.cellState(for: "a")
        let stateB = store.cellState(for: "b")
        XCTAssertFalse(stateA.isSelected)
        XCTAssertFalse(stateB.isSelected)

        let flipped = store.applyDelta(from: [], to: ["a", "b"])
        XCTAssertEqual(flipped, ["a", "b"])
        XCTAssertTrue(stateA.isSelected)
        XCTAssertTrue(stateB.isSelected)
        XCTAssertFalse(store.cellState(for: "c").isSelected)
    }

    @MainActor
    func testCoordinatorIntentDelayPickerIsZero() {
        let store = PhotoGridSelectionStore()
        let coordinator = SelectionGestureCoordinator(
            context: .pickerOrActiveSelection,
            store: store
        )
        XCTAssertEqual(coordinator.intentDelay, 0)
    }

    @MainActor
    func testCoordinatorBrowseIntentDelayIs150ms() {
        let store = PhotoGridSelectionStore()
        let coordinator = SelectionGestureCoordinator(
            context: .browse,
            store: store
        )
        XCTAssertEqual(coordinator.intentDelay, 0.15, accuracy: 0.001)
    }

    @MainActor
    func testCoordinatorSelectingDisablesScroll() {
        let store = PhotoGridSelectionStore()
        store.syncOrderedIDs(["a", "b", "c", "d", "e", "f"], preservingSelection: false)

        let coordinator = SelectionGestureCoordinator(
            context: .pickerOrActiveSelection,
            store: store
        )
        coordinator.orderedIDs = ["a", "b", "c", "d", "e", "f"]
        coordinator.gridWidth = 300
        coordinator.columnCount = 3
        coordinator.spacing = 2

        let t0: CFAbsoluteTime = 1_000
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .began,
            locationInScrollView: CGPoint(x: 10, y: 10),
            contentOffsetY: 0,
            timestamp: t0
        ))

        let outcome = coordinator.handleGesture(SelectionGestureSample(
            event: .moved,
            locationInScrollView: CGPoint(x: 80, y: 10),
            contentOffsetY: 0,
            timestamp: t0 + 0.01
        ))

        if case .selecting = outcome.phase {
            XCTAssertFalse(outcome.isScrollEnabled)
        } else {
            XCTFail("Expected selecting phase after drag in picker context")
        }
    }

    @MainActor
    func testSelectionStoreSetPressedIDUpdatesSingleCell() {
        let store = PhotoGridSelectionStore()
        store.syncOrderedIDs(["a", "b"], preservingSelection: false)

        let stateA = store.cellState(for: "a")
        let stateB = store.cellState(for: "b")

        store.setPressedID("a")
        XCTAssertTrue(stateA.isPressed)
        XCTAssertFalse(stateB.isPressed)

        store.setPressedID("b")
        XCTAssertFalse(stateA.isPressed)
        XCTAssertTrue(stateB.isPressed)

        store.setPressedID(nil)
        XCTAssertFalse(stateA.isPressed)
        XCTAssertFalse(stateB.isPressed)
    }

    @MainActor
    func testBrowseHighlightStateTracksSingleID() {
        let state = BrowseHighlightState()
        state.setHighlightedID("a")
        XCTAssertEqual(state.highlightedID, "a")
        state.setHighlightedID("b")
        XCTAssertEqual(state.highlightedID, "b")
        state.setHighlightedID(nil)
        XCTAssertNil(state.highlightedID)
    }

    @MainActor
    func testTapSelectThenDragExtendsSelection() {
        let store = PhotoGridSelectionStore()
        store.syncOrderedIDs(["a", "b", "c", "d", "e", "f"], preservingSelection: false)

        let coordinator = SelectionGestureCoordinator(
            context: .pickerOrActiveSelection,
            store: store
        )
        coordinator.orderedIDs = ["a", "b", "c", "d", "e", "f"]
        coordinator.gridWidth = 300
        coordinator.columnCount = 3
        coordinator.spacing = 2

        let metrics = PhotoGridLayoutMetrics.resolve(width: 300, columnCount: 3, spacing: 2)
        let cellA = metrics.cellRect(row: 0, column: 0)
        let tapPoint = CGPoint(x: cellA.midX, y: cellA.midY)
        let t0: CFAbsoluteTime = 2_000

        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .began,
            locationInScrollView: tapPoint,
            contentOffsetY: 0,
            timestamp: t0
        ))
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .ended,
            locationInScrollView: tapPoint,
            contentOffsetY: 0,
            timestamp: t0 + 0.05
        ))

        XCTAssertEqual(store.selectedIDs, ["a"])
        XCTAssertEqual(coordinator.phase, .idle)

        let cellD = metrics.cellRect(row: 1, column: 0)
        let dragStart = CGPoint(x: cellD.midX, y: cellD.midY)
        let dragEnd = CGPoint(x: cellD.midX + metrics.gridHeightUnit, y: cellD.midY)

        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .began,
            locationInScrollView: dragStart,
            contentOffsetY: 0,
            timestamp: t0 + 0.2
        ))
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .moved,
            locationInScrollView: dragEnd,
            contentOffsetY: 0,
            timestamp: t0 + 0.21
        ))
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .ended,
            locationInScrollView: dragEnd,
            contentOffsetY: 0,
            timestamp: t0 + 0.22
        ))

        XCTAssertTrue(store.selectedIDs.contains("a"), "Tap selection must survive drag")
        XCTAssertTrue(store.selectedIDs.contains("d"), "Drag path must add cells")
        XCTAssertEqual(coordinator.phase, .idle)
    }

    @MainActor
    func testDragSelectThenTapTogglesCell() {
        let store = PhotoGridSelectionStore()
        store.syncOrderedIDs(["a", "b", "c"], preservingSelection: false)

        let coordinator = SelectionGestureCoordinator(
            context: .pickerOrActiveSelection,
            store: store
        )
        coordinator.orderedIDs = ["a", "b", "c"]
        coordinator.gridWidth = 300
        coordinator.columnCount = 3
        coordinator.spacing = 2

        let metrics = PhotoGridLayoutMetrics.resolve(width: 300, columnCount: 3, spacing: 2)
        let cellB = metrics.cellRect(row: 0, column: 1)
        let point = CGPoint(x: cellB.midX, y: cellB.midY)
        let t0: CFAbsoluteTime = 3_000

        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .began,
            locationInScrollView: point,
            contentOffsetY: 0,
            timestamp: t0
        ))
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .moved,
            locationInScrollView: CGPoint(x: point.x + 20, y: point.y),
            contentOffsetY: 0,
            timestamp: t0 + 0.01
        ))
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .ended,
            locationInScrollView: CGPoint(x: point.x + 20, y: point.y),
            contentOffsetY: 0,
            timestamp: t0 + 0.02
        ))

        XCTAssertTrue(store.selectedIDs.contains("b"))

        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .began,
            locationInScrollView: point,
            contentOffsetY: 0,
            timestamp: t0 + 0.5
        ))
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .ended,
            locationInScrollView: point,
            contentOffsetY: 0,
            timestamp: t0 + 0.55
        ))

        XCTAssertFalse(store.selectedIDs.contains("b"), "Tap must toggle off after drag selection")
        XCTAssertEqual(coordinator.phase, .idle)
    }

    @MainActor
    func testHitTestUsesScrollOffsetForContentCoordinates() {
        let store = PhotoGridSelectionStore()
        store.syncOrderedIDs(["a", "b", "c", "d", "e", "f"], preservingSelection: false)

        let coordinator = SelectionGestureCoordinator(
            context: .pickerOrActiveSelection,
            store: store
        )
        coordinator.orderedIDs = ["a", "b", "c", "d", "e", "f"]
        coordinator.gridWidth = 300
        coordinator.columnCount = 3
        coordinator.spacing = 2

        let metrics = PhotoGridLayoutMetrics.resolve(width: 300, columnCount: 3, spacing: 2)
        let rowHeight = metrics.gridHeightUnit
        let scrollOffset: CGFloat = rowHeight
        let cellD = metrics.cellRect(row: 1, column: 0)
        let viewportPoint = CGPoint(x: cellD.midX, y: cellD.midY - scrollOffset)
        let t0: CFAbsoluteTime = 4_000

        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .began,
            locationInScrollView: viewportPoint,
            contentOffsetY: scrollOffset,
            timestamp: t0
        ))
        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .ended,
            locationInScrollView: viewportPoint,
            contentOffsetY: scrollOffset,
            timestamp: t0 + 0.05
        ))

        XCTAssertEqual(store.selectedIDs, ["d"], "Hit test must account for contentOffsetY")
    }

    @MainActor
    func testGesturePhaseBlocksExternalOverwriteWhileActive() {
        let store = PhotoGridSelectionStore()
        store.syncOrderedIDs(["a", "b"], preservingSelection: false)

        let coordinator = SelectionGestureCoordinator(
            context: .pickerOrActiveSelection,
            store: store
        )
        coordinator.orderedIDs = ["a", "b"]
        coordinator.gridWidth = 300
        coordinator.columnCount = 3
        coordinator.spacing = 2

        let metrics = PhotoGridLayoutMetrics.resolve(width: 300, columnCount: 3, spacing: 2)
        let cellA = metrics.cellRect(row: 0, column: 0)
        let point = CGPoint(x: cellA.midX, y: cellA.midY)
        let t0: CFAbsoluteTime = 5_000

        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .began,
            locationInScrollView: point,
            contentOffsetY: 0,
            timestamp: t0
        ))

        XCTAssertTrue(coordinator.phase.isGestureActive)

        _ = coordinator.handleGesture(SelectionGestureSample(
            event: .moved,
            locationInScrollView: CGPoint(x: point.x + 40, y: point.y),
            contentOffsetY: 0,
            timestamp: t0 + 0.01
        ))

        XCTAssertTrue(store.selectedIDs.contains("a"))
        if case .selecting = coordinator.phase {
            XCTAssertTrue(coordinator.phase.isGestureActive)
        } else {
            XCTFail("Expected selecting phase during drag")
        }
    }
}
