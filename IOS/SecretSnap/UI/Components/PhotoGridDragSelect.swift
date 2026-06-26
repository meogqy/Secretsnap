import SwiftUI
import UIKit
import QuartzCore

// MARK: - Interaction policy (View-layer alias)

/// View-facing policy mapped to `SelectionInteractionContext` in the coordinator.
enum PhotosGridInteractionPolicy {
    /// Picker / active multi-select — 0 ms intent delay.
    case selectionMode
    /// Browse grid — 150 ms intent window.
    case browseRequiresHold
}

extension PhotosGridInteractionPolicy {
    var selectionContext: SelectionInteractionContext {
        switch self {
        case .selectionMode: .pickerOrActiveSelection
        case .browseRequiresHold: .browse
        }
    }
}

// MARK: - Edge auto-scroll

@MainActor
final class SmoothEdgeAutoScroller: NSObject {
    var onTick: (() -> Void)?

    private weak var scrollView: UIScrollView?
    private var displayLink: CADisplayLink?
    private var velocity: CGFloat = 0
    private let maxSpeed: CGFloat = 900

    func attach(scrollView: UIScrollView) {
        self.scrollView = scrollView
    }

    func detach() {
        stop()
        scrollView = nil
    }

    func updateEdgeProximity(fingerY: CGFloat, viewportHeight: CGFloat) {
        let edgeZone: CGFloat = 56
        if fingerY < edgeZone {
            let proximity = 1 - max(0, fingerY / edgeZone)
            velocity = -maxSpeed * proximity * proximity
        } else if fingerY > viewportHeight - edgeZone {
            let dist = fingerY - (viewportHeight - edgeZone)
            let proximity = min(1, max(0, dist / edgeZone))
            velocity = maxSpeed * proximity * proximity
        } else {
            velocity = 0
        }

        if velocity != 0 {
            startDisplayLinkIfNeeded()
        } else {
            stopDisplayLink()
        }
    }

    func stop() {
        velocity = 0
        stopDisplayLink()
    }

    private func startDisplayLinkIfNeeded() {
        guard displayLink == nil else { return }
        let link = CADisplayLink(target: self, selector: #selector(step(_:)))
        if #available(iOS 15.0, *) {
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        }
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    private func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func step(_ link: CADisplayLink) {
        guard let scrollView, velocity != 0 else { return }
        let maxOffsetY = max(
            0,
            scrollView.contentSize.height - scrollView.bounds.height + scrollView.adjustedContentInset.bottom
        )
        var offset = scrollView.contentOffset
        offset.y += velocity * CGFloat(link.duration)
        offset.y = min(max(offset.y, -scrollView.adjustedContentInset.top), maxOffsetY)
        scrollView.contentOffset = offset
        onTick?()
    }
}

// MARK: - UIKit gesture bridge → SelectionGestureCoordinator

@MainActor
final class SelectionGestureTouchBridge: NSObject, UIGestureRecognizerDelegate {
    private weak var scrollView: UIScrollView?

    private let touchTracker: UILongPressGestureRecognizer
    private let coordinator: SelectionGestureCoordinator
    private let autoScroller: SmoothEdgeAutoScroller
    private weak var store: PhotoGridSelectionStore?
    private let onSelectionCountChange: () -> Void

    private var lastLocationInScroll: CGPoint = .zero
    private var scrollWasEnabledBeforeLock = true

    init(
        coordinator: SelectionGestureCoordinator,
        autoScroller: SmoothEdgeAutoScroller,
        store: PhotoGridSelectionStore,
        onSelectionCountChange: @escaping () -> Void
    ) {
        self.coordinator = coordinator
        self.autoScroller = autoScroller
        self.store = store
        self.onSelectionCountChange = onSelectionCountChange

        let tracker = UILongPressGestureRecognizer()
        tracker.minimumPressDuration = 0
        tracker.allowableMovement = CGFloat.greatestFiniteMagnitude
        tracker.cancelsTouchesInView = false
        tracker.delaysTouchesBegan = false
        tracker.delaysTouchesEnded = false
        self.touchTracker = tracker

        super.init()
        tracker.addTarget(self, action: #selector(handleTouch(_:)))
        tracker.delegate = self
    }

    func attach(to scrollView: UIScrollView) {
        self.scrollView = scrollView
        scrollView.addGestureRecognizer(touchTracker)
        scrollView.canCancelContentTouches = true
        scrollView.delaysContentTouches = false
        scrollView.backgroundColor = UIColor.systemBackground

        if let collectionView = scrollView as? UICollectionView {
            collectionView.allowsSelection = false
            collectionView.allowsMultipleSelection = false
            coordinator.itemHitTester = { [weak collectionView, weak coordinator] location in
                guard let collectionView, let coordinator else { return nil }
                guard let indexPath = collectionView.indexPathForItem(at: location),
                      coordinator.orderedIDs.indices.contains(indexPath.item)
                else { return nil }
                return coordinator.orderedIDs[indexPath.item]
            }
        }

        autoScroller.attach(scrollView: scrollView)
        autoScroller.onTick = { [weak self] in
            self?.handleAutoScrollTick()
        }
    }

    func detach() {
        if let scrollView {
            scrollView.removeGestureRecognizer(touchTracker)
            scrollView.isScrollEnabled = scrollWasEnabledBeforeLock
        }
        autoScroller.stop()
        store?.setPressedID(nil)
        coordinator.itemHitTester = nil
        coordinator.reset()
    }

    func updateGridConfiguration(
        orderedIDs: [String],
        gridWidth: CGFloat,
        columnCount: Int,
        spacing: CGFloat
    ) {
        coordinator.orderedIDs = orderedIDs
        coordinator.gridWidth = gridWidth
        coordinator.columnCount = columnCount
        coordinator.spacing = spacing
    }

    @objc private func handleTouch(_ recognizer: UILongPressGestureRecognizer) {
        guard let scrollView else { return }

        let location = recognizer.location(in: scrollView)
        lastLocationInScroll = location

        let event: SelectionGestureEvent
        switch recognizer.state {
        case .began: event = .began
        case .changed: event = .moved
        case .ended: event = .ended
        case .cancelled, .failed: event = .cancelled
        default: return
        }

        let sample = SelectionGestureSample(
            event: event,
            locationInScrollView: location,
            contentOffsetY: scrollView.contentOffset.y,
            timestamp: CFAbsoluteTimeGetCurrent()
        )

        let outcome = coordinator.handleGesture(sample)
        apply(outcome: outcome, scrollView: scrollView)

        if event == .ended || event == .cancelled {
            autoScroller.stop()
            onSelectionCountChange()
            if let collectionView = scrollView as? UICollectionView, let store {
                PhotoGridSelectionCellRenderer.refreshVisibleSelection(
                    orderedIDs: coordinator.orderedIDs,
                    selectedIDs: store.selectedIDs,
                    in: collectionView
                )
            }
        }
    }

    private func handleAutoScrollTick() {
        guard let scrollView else { return }
        let outcome = coordinator.handleAutoScrollTick(
            locationInScrollView: lastLocationInScroll,
            contentOffsetY: scrollView.contentOffset.y
        )
        apply(outcome: outcome, scrollView: scrollView)
    }

    private func apply(outcome: SelectionGestureOutcome, scrollView: UIScrollView) {
        store?.setPressedID(outcome.pressedID)

        if outcome.isScrollEnabled {
            if !scrollView.isScrollEnabled {
                scrollView.isScrollEnabled = scrollWasEnabledBeforeLock
            }
        } else {
            if scrollView.isScrollEnabled {
                scrollWasEnabledBeforeLock = scrollView.isScrollEnabled
                scrollView.isScrollEnabled = false
            }
        }

        if !outcome.toggledIDs.isEmpty {
            HapticFeedback.lightImpact(throttled: true)
            onSelectionCountChange()
        }

        if let fingerY = outcome.autoScrollFingerY {
            autoScroller.updateEdgeProximity(
                fingerY: fingerY,
                viewportHeight: scrollView.bounds.height
            )
        } else {
            autoScroller.stop()
        }
    }

    nonisolated func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
        MainActor.assumeIsolated {
            guard gestureRecognizer === touchTracker else { return false }
            guard let scrollView else { return false }
            guard other === scrollView.panGestureRecognizer else { return false }
            if case .selecting = coordinator.phase { return false }
            return true
        }
    }
}

// MARK: - Grid session holder

@MainActor
private final class DragSelectGridSession: ObservableObject {
    let store = PhotoGridSelectionStore()
    let coordinator: SelectionGestureCoordinator
    let autoScroller = SmoothEdgeAutoScroller()

    init(interactionPolicy: PhotosGridInteractionPolicy) {
        coordinator = SelectionGestureCoordinator(
            context: interactionPolicy.selectionContext,
            store: store
        )
    }
}

// MARK: - Drag-select grid

struct DragSelectGridView<Cell: View>: View {
    let orderedIDs: [String]
    @Binding var selectedIDs: Set<String>
    var spacing: CGFloat
    var columns: [GridItem]
    var interactionPolicy: PhotosGridInteractionPolicy
    @ViewBuilder let cell: (_ itemID: String, _ selectionState: CellSelectionState) -> Cell

    @StateObject private var session: DragSelectGridSession
    @State private var suppressSelectionBindingEcho = false

    private let columnCount: Int

    init(
        orderedIDs: [String],
        selectedIDs: Binding<Set<String>>,
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        interactionPolicy: PhotosGridInteractionPolicy = .selectionMode,
        @ViewBuilder cell: @escaping (_ itemID: String, _ selectionState: CellSelectionState) -> Cell
    ) {
        self.orderedIDs = orderedIDs
        self._selectedIDs = selectedIDs
        self.spacing = spacing
        self.columns = columns
        self.interactionPolicy = interactionPolicy
        self.cell = cell
        self.columnCount = max(1, columns.count)
        _session = StateObject(wrappedValue: DragSelectGridSession(interactionPolicy: interactionPolicy))
    }

    var body: some View {
        PhotoGridCollectionViewHost(
            orderedIDs: orderedIDs,
            spacing: spacing,
            columnCount: columnCount,
            store: session.store,
            coordinator: session.coordinator,
            autoScroller: session.autoScroller,
            onSelectionCountChange: syncBindingFromStore,
            cell: cell
        )
        .background(Color(.systemBackground))
        .onAppear(perform: bootstrap)
        .onChange(of: orderedIDs) { _, ids in
            session.store.syncOrderedIDs(ids, preservingSelection: true)
            session.coordinator.orderedIDs = ids
        }
        .onChange(of: selectedIDs) { _, external in
            guard !suppressSelectionBindingEcho else { return }
            guard session.coordinator.phase == .idle else { return }
            guard external != session.store.selectedIDs else { return }
            session.store.setSelectedIDs(external)
            session.coordinator.reset()
        }
        .onDisappear {
            session.autoScroller.detach()
            session.store.setPressedID(nil)
            session.coordinator.reset()
        }
    }

    private func bootstrap() {
        session.store.syncOrderedIDs(orderedIDs, preservingSelection: true)
        if !selectedIDs.isEmpty, session.store.selectedIDs != selectedIDs {
            session.store.setSelectedIDs(selectedIDs)
        }
        session.coordinator.orderedIDs = orderedIDs
        session.coordinator.columnCount = columnCount
        session.coordinator.spacing = spacing
        session.coordinator.reset()
    }

    private func syncBindingFromStore() {
        guard selectedIDs != session.store.selectedIDs else { return }
        suppressSelectionBindingEcho = true
        selectedIDs = session.store.selectedIDs
        Task { @MainActor in
            suppressSelectionBindingEcho = false
        }
    }
}

// MARK: - Photo grid wrappers

struct DragSelectPhotoGridView: View {
    let orderedPhotoIDs: [String]
    let photosByID: [String: PhotoItem]
    let pinnedPhotoIDs: Set<String>
    @Binding var selectedIDs: Set<String>
    var spacing: CGFloat
    var columns: [GridItem]
    var interactionPolicy: PhotosGridInteractionPolicy

    @StateObject private var session: DragSelectGridSession
    @State private var suppressSelectionBindingEcho = false

    private var columnCount: Int { max(1, columns.count) }

    init(
        photos: [PhotoItem],
        pinnedPhotoIDs: Set<String> = [],
        selectedIDs: Binding<Set<String>>,
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        interactionPolicy: PhotosGridInteractionPolicy = .selectionMode
    ) {
        self.orderedPhotoIDs = photos.map(\.uuid)
        self.photosByID = Dictionary(uniqueKeysWithValues: photos.map { ($0.uuid, $0) })
        self.pinnedPhotoIDs = pinnedPhotoIDs
        self._selectedIDs = selectedIDs
        self.spacing = spacing
        self.columns = columns
        self.interactionPolicy = interactionPolicy
        _session = StateObject(wrappedValue: DragSelectGridSession(interactionPolicy: interactionPolicy))
    }

    init(
        orderedPhotoIDs: [String],
        photosByID: [String: PhotoItem],
        pinnedPhotoIDs: Set<String> = [],
        selectedIDs: Binding<Set<String>>,
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        interactionPolicy: PhotosGridInteractionPolicy = .selectionMode
    ) {
        self.orderedPhotoIDs = orderedPhotoIDs
        self.photosByID = photosByID
        self.pinnedPhotoIDs = pinnedPhotoIDs
        self._selectedIDs = selectedIDs
        self.spacing = spacing
        self.columns = columns
        self.interactionPolicy = interactionPolicy
        _session = StateObject(wrappedValue: DragSelectGridSession(interactionPolicy: interactionPolicy))
    }

    var body: some View {
        PhotoGridNativeSelectCollectionViewHost(
            orderedIDs: orderedPhotoIDs,
            photosByID: photosByID,
            pinnedPhotoIDs: pinnedPhotoIDs,
            spacing: spacing,
            columnCount: columnCount,
            store: session.store,
            coordinator: session.coordinator,
            autoScroller: session.autoScroller,
            onSelectionCountChange: syncBindingFromStore
        )
        .background(Color(.systemBackground))
        .onAppear(perform: bootstrap)
        .onChange(of: orderedPhotoIDs) { _, ids in
            session.store.syncOrderedIDs(ids, preservingSelection: true)
            session.coordinator.orderedIDs = ids
        }
        .onChange(of: selectedIDs) { _, external in
            guard !suppressSelectionBindingEcho else { return }
            guard session.coordinator.phase == .idle else { return }
            guard external != session.store.selectedIDs else { return }
            session.store.setSelectedIDs(external)
            session.coordinator.reset()
        }
        .onDisappear {
            session.autoScroller.detach()
            session.store.setPressedID(nil)
            session.coordinator.reset()
        }
    }

    private func bootstrap() {
        session.store.syncOrderedIDs(orderedPhotoIDs, preservingSelection: true)
        if !selectedIDs.isEmpty, session.store.selectedIDs != selectedIDs {
            session.store.setSelectedIDs(selectedIDs)
        }
        session.coordinator.orderedIDs = orderedPhotoIDs
        session.coordinator.columnCount = columnCount
        session.coordinator.spacing = spacing
        session.coordinator.reset()
    }

    private func syncBindingFromStore() {
        guard selectedIDs != session.store.selectedIDs else { return }
        suppressSelectionBindingEcho = true
        selectedIDs = session.store.selectedIDs
        Task { @MainActor in
            suppressSelectionBindingEcho = false
        }
    }
}

struct SelectablePhotoGridView: View {
    let orderedPhotoIDs: [String]
    let photosByID: [String: PhotoItem]
    let pinnedPhotoIDs: Set<String>
    let selectionMode: Bool
    @Binding var selectedIDs: Set<String>
    var spacing: CGFloat
    var columns: [GridItem]
    var interactionPolicy: PhotosGridInteractionPolicy
    let browseCallbacks: PhotoGridBrowseCallbacks

    @StateObject private var browseHighlightState = BrowseHighlightState()

    init(
        photos: [PhotoItem],
        selectionMode: Bool,
        selectedIDs: Binding<Set<String>>,
        browseCallbacks: PhotoGridBrowseCallbacks,
        pinnedPhotoIDs: Set<String> = [],
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        interactionPolicy: PhotosGridInteractionPolicy = .selectionMode
    ) {
        self.orderedPhotoIDs = photos.map(\.uuid)
        self.photosByID = Dictionary(uniqueKeysWithValues: photos.map { ($0.uuid, $0) })
        self.pinnedPhotoIDs = pinnedPhotoIDs
        self.selectionMode = selectionMode
        self._selectedIDs = selectedIDs
        self.browseCallbacks = browseCallbacks
        self.spacing = spacing
        self.columns = columns
        self.interactionPolicy = interactionPolicy
    }

    init(
        orderedPhotoIDs: [String],
        photosByID: [String: PhotoItem],
        selectionMode: Bool,
        selectedIDs: Binding<Set<String>>,
        browseCallbacks: PhotoGridBrowseCallbacks,
        pinnedPhotoIDs: Set<String> = [],
        spacing: CGFloat = 2,
        columns: [GridItem] = galleryThreeColumns,
        interactionPolicy: PhotosGridInteractionPolicy = .selectionMode
    ) {
        self.orderedPhotoIDs = orderedPhotoIDs
        self.photosByID = photosByID
        self.pinnedPhotoIDs = pinnedPhotoIDs
        self.selectionMode = selectionMode
        self._selectedIDs = selectedIDs
        self.browseCallbacks = browseCallbacks
        self.spacing = spacing
        self.columns = columns
        self.interactionPolicy = interactionPolicy
    }

    var body: some View {
        if selectionMode {
            DragSelectPhotoGridView(
                orderedPhotoIDs: orderedPhotoIDs,
                photosByID: photosByID,
                pinnedPhotoIDs: pinnedPhotoIDs,
                selectedIDs: $selectedIDs,
                spacing: spacing,
                columns: columns,
                interactionPolicy: interactionPolicy
            )
        } else {
            ScrollableAlbumGridView(
                orderedPhotoIDs: orderedPhotoIDs,
                photosByID: photosByID,
                pinnedPhotoIDs: pinnedPhotoIDs,
                spacing: spacing,
                columns: columns,
                highlightState: browseHighlightState,
                browseCallbacks: browseCallbacks
            )
        }
    }
}
