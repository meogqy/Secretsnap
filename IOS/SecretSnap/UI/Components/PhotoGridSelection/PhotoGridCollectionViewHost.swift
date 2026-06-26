import SwiftUI
import UIKit

// MARK: - Compositional layout (square grid, matches PhotoGridLayoutMetrics)

@MainActor
enum PhotoGridCollectionLayout {
    static func make(columnCount: Int, spacing: CGFloat) -> UICollectionViewCompositionalLayout {
        let columns = max(1, columnCount)
        let fraction = 1.0 / CGFloat(columns)

        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(fraction),
            heightDimension: .fractionalWidth(fraction)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .fractionalWidth(fraction)
        )
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: groupSize,
            repeatingSubitem: item,
            count: columns
        )
        group.interItemSpacing = .fixed(spacing)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = spacing
        section.contentInsets = .zero

        return UICollectionViewCompositionalLayout(section: section)
    }
}

// MARK: - Scroll insets (overlay tab bar + home indicator)

@MainActor
enum PhotoGridCollectionViewConfiguration {
    /// Edge-to-edge grid with enough bottom inset to scroll the last row above overlay chrome.
    static func applyScrollInsets(to collectionView: UICollectionView, overlayBottomInset: CGFloat = 0) {
        collectionView.contentInsetAdjustmentBehavior = .never
        let bottom = overlayBottomInset > 0
            ? overlayBottomInset
            : max(0, collectionView.safeAreaInsets.bottom)
        guard collectionView.contentInset.bottom != bottom else { return }
        var inset = collectionView.contentInset
        inset.bottom = bottom
        collectionView.contentInset = inset
        collectionView.verticalScrollIndicatorInsets.bottom = bottom
    }

    static func refreshScrollInsetsIfNeeded(for collectionView: UICollectionView, overlayBottomInset: CGFloat = 0) {
        applyScrollInsets(to: collectionView, overlayBottomInset: overlayBottomInset)
    }
}

// MARK: - Hosting cell

final class PhotoGridHostingCollectionCell: UICollectionViewCell {
    static let reuseIdentifier = "PhotoGridHostingCollectionCell"

    private var hostingController: UIHostingController<AnyView>?
    private(set) var itemID: String?
    private var usesBrowseHighlight = false
    private var selectionModeEnabled = false
    private var photoIsSelected = false
    private var photoIsPressed = false

    private let selectionVeil: UIView = {
        let view = UIView()
        view.isHidden = true
        view.isUserInteractionEnabled = false
        return view
    }()

    private let checkmarkView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        layoutSelectionChrome()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        if usesBrowseHighlight {
            applyBrowseHighlight(false, animated: false)
        }
        itemID = nil
        usesBrowseHighlight = false
        selectionModeEnabled = false
        photoIsSelected = false
        photoIsPressed = false
        selectionVeil.isHidden = true
        checkmarkView.isHidden = true
        contentView.transform = .identity
        contentView.alpha = 1
    }

    func configure<Content: View>(
        itemID: String,
        allowsInteraction: Bool,
        usesBrowseHighlight: Bool,
        selectionMode: Bool = false,
        isSelected: Bool = false,
        isPressed: Bool = false,
        rootView: Content
    ) {
        self.usesBrowseHighlight = usesBrowseHighlight
        self.selectionModeEnabled = selectionMode
        applyInteractionPolicy(allowsInteraction)
        applySelectionVisuals(isSelected: isSelected, isPressed: isPressed, animated: false)
        checkmarkView.isHidden = !selectionMode

        let wrapped = AnyView(rootView)
        guard self.itemID != itemID else {
            hostingController?.rootView = wrapped
            bringSelectionChromeToFront()
            return
        }

        self.itemID = itemID

        if let hostingController {
            hostingController.rootView = wrapped
            bringSelectionChromeToFront()
            return
        }

        let controller = UIHostingController(rootView: wrapped)
        controller.view.backgroundColor = .clear
        controller.view.isUserInteractionEnabled = allowsInteraction
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(controller.view)

        NSLayoutConstraint.activate([
            controller.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            controller.view.topAnchor.constraint(equalTo: contentView.topAnchor),
            controller.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
        ])

        hostingController = controller
        bringSelectionChromeToFront()
    }

    private func bringSelectionChromeToFront() {
        contentView.bringSubviewToFront(selectionVeil)
        contentView.bringSubviewToFront(checkmarkView)
    }

    /// Imperative selection update for picker / hosting grids.
    func applySelectionVisuals(isSelected: Bool, isPressed: Bool, animated: Bool) {
        photoIsSelected = isSelected
        photoIsPressed = isPressed
        applySelectionChrome()
        refreshVisualState(animated: animated)
    }

    private func layoutSelectionChrome() {
        selectionVeil.translatesAutoresizingMaskIntoConstraints = false
        checkmarkView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(selectionVeil)
        contentView.addSubview(checkmarkView)

        NSLayoutConstraint.activate([
            selectionVeil.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            selectionVeil.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            selectionVeil.topAnchor.constraint(equalTo: contentView.topAnchor),
            selectionVeil.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            checkmarkView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            checkmarkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            checkmarkView.widthAnchor.constraint(equalToConstant: 24),
            checkmarkView.heightAnchor.constraint(equalToConstant: 24),
        ])
    }

    private func applySelectionChrome() {
        selectionVeil.isHidden = !(selectionModeEnabled && photoIsSelected)
        guard selectionModeEnabled else {
            checkmarkView.isHidden = true
            return
        }
        checkmarkView.isHidden = false
        if photoIsSelected {
            var config = UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)
            config = config.applying(UIImage.SymbolConfiguration(paletteColors: [.white, PhotoGridUIKitThumbnailCell.brandUIColor]))
            checkmarkView.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: config)
        } else {
            let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
            checkmarkView.image = UIImage(systemName: "circle", withConfiguration: config)
            checkmarkView.tintColor = .white
        }
        updateSelectionVeilColor()
    }

    private func updateSelectionVeilColor() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        selectionVeil.backgroundColor = isDark
            ? UIColor.white.withAlphaComponent(0.10)
            : UIColor.black.withAlphaComponent(0.15)
    }

    private func refreshVisualState(animated: Bool) {
        if selectionModeEnabled {
            PhotoGridCellHighlightAnimation.applySelectionFeedback(
                to: contentView,
                isSelected: photoIsSelected,
                isPressed: photoIsPressed,
                animated: animated
            )
        }
    }

    private func applyInteractionPolicy(_ allowsInteraction: Bool) {
        isUserInteractionEnabled = allowsInteraction
        contentView.isUserInteractionEnabled = allowsInteraction
        hostingController?.view.isUserInteractionEnabled = allowsInteraction
    }

    /// Touch-down / touch-up highlight driven by `UICollectionViewDelegate` (Browse mode).
    func setBrowseHighlighted(_ highlighted: Bool, animated: Bool = true) {
        guard usesBrowseHighlight else { return }
        applyBrowseHighlight(highlighted, animated: animated)
    }

    private func applyBrowseHighlight(_ highlighted: Bool, animated: Bool) {
        PhotoGridCellHighlightAnimation.applyBrowseHighlight(
            to: contentView,
            highlighted: highlighted,
            animated: animated
        )
    }
}

// MARK: - Native photo drag-select host

struct PhotoGridNativeSelectCollectionViewHost: UIViewRepresentable {
    @Environment(\.vaultMainTabBarInset) private var vaultMainTabBarInset

    let orderedIDs: [String]
    let photosByID: [String: PhotoItem]
    let pinnedPhotoIDs: Set<String>
    let spacing: CGFloat
    let columnCount: Int
    let store: PhotoGridSelectionStore
    let coordinator: SelectionGestureCoordinator
    let autoScroller: SmoothEdgeAutoScroller
    let onSelectionCountChange: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(host: self)
    }

    func makeUIView(context: Context) -> UICollectionView {
        let layout = PhotoGridCollectionLayout.make(columnCount: columnCount, spacing: spacing)
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = UIColor.systemBackground
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = true
        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )
        collectionView.register(
            PhotoGridUIKitThumbnailCell.self,
            forCellWithReuseIdentifier: PhotoGridUIKitThumbnailCell.reuseIdentifier
        )
        collectionView.dataSource = context.coordinator
        collectionView.delegate = context.coordinator
        collectionView.allowsSelection = false
        collectionView.allowsMultipleSelection = false
        context.coordinator.collectionView = collectionView
        context.coordinator.attachBridgeIfNeeded()
        return collectionView
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.host = self

        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )

        let width = collectionView.bounds.width
        if width > 0 {
            coordinator.gridWidth = width
        }
        coordinator.orderedIDs = orderedIDs
        coordinator.columnCount = columnCount
        coordinator.spacing = spacing

        context.coordinator.bridge?.updateGridConfiguration(
            orderedIDs: orderedIDs,
            gridWidth: width,
            columnCount: columnCount,
            spacing: spacing
        )

        if context.coordinator.lastOrderedIDs != orderedIDs {
            context.coordinator.lastOrderedIDs = orderedIDs
            collectionView.reloadData()
        }

        context.coordinator.attachBridgeIfNeeded()
    }

    static func dismantleUIView(_ uiView: UICollectionView, coordinator: Coordinator) {
        coordinator.host.store.cellRenderer = nil
        coordinator.bridge?.detach()
        coordinator.bridge = nil
    }

    @MainActor
    final class Coordinator: NSObject, UICollectionViewDataSource, UICollectionViewDelegate, PhotoGridSelectionCellRendering {
        var host: PhotoGridNativeSelectCollectionViewHost
        weak var collectionView: UICollectionView?
        var bridge: SelectionGestureTouchBridge?
        var lastOrderedIDs: [String] = []

        init(host: PhotoGridNativeSelectCollectionViewHost) {
            self.host = host
        }

        func attachBridgeIfNeeded() {
            guard let collectionView else { return }
            guard bridge == nil else { return }

            host.store.cellRenderer = self

            let bridge = SelectionGestureTouchBridge(
                coordinator: host.coordinator,
                autoScroller: host.autoScroller,
                store: host.store,
                onSelectionCountChange: host.onSelectionCountChange
            )
            bridge.attach(to: collectionView)
            self.bridge = bridge
        }

        func renderSelectionDelta(_ toggledIDs: Set<String>, selectedIDs: Set<String>) {
            guard let collectionView else { return }
            PhotoGridSelectionCellRenderer.applySelection(
                toggledIDs: toggledIDs,
                orderedIDs: host.orderedIDs,
                selectedIDs: selectedIDs,
                in: collectionView
            )
        }

        func renderPressed(previous: String?, current: String?) {
            guard let collectionView else { return }
            PhotoGridSelectionCellRenderer.applyPressed(
                previous: previous,
                current: current,
                orderedIDs: host.orderedIDs,
                selectedIDs: host.store.selectedIDs,
                in: collectionView
            )
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            host.orderedIDs.count
        }

        func collectionView(
            _ collectionView: UICollectionView,
            cellForItemAt indexPath: IndexPath
        ) -> UICollectionViewCell {
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: PhotoGridUIKitThumbnailCell.reuseIdentifier,
                    for: indexPath
                ) as? PhotoGridUIKitThumbnailCell,
                host.orderedIDs.indices.contains(indexPath.item),
                let photo = host.photosByID[host.orderedIDs[indexPath.item]]
            else {
                return UICollectionViewCell()
            }

            let itemID = photo.uuid
            let selected = host.store.selectedIDs.contains(itemID)
            cell.configure(
                snapshot: photo.snapshot,
                isPinned: host.pinnedPhotoIDs.contains(itemID),
                selectionMode: true,
                isSelected: selected,
                isPressed: false,
                enableBrowseHighlight: false
            )
            return cell
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if let collectionView = scrollView as? UICollectionView {
                PhotoGridCollectionViewConfiguration.refreshScrollInsetsIfNeeded(
                    for: collectionView,
                    overlayBottomInset: host.vaultMainTabBarInset
                )
            }
            let width = scrollView.bounds.width
            guard width > 0 else { return }
            host.coordinator.gridWidth = width
            bridge?.updateGridConfiguration(
                orderedIDs: host.orderedIDs,
                gridWidth: width,
                columnCount: host.columnCount,
                spacing: host.spacing
            )
        }
    }
}

// MARK: - UICollectionView host (SwiftUI cell — custom picker / generic)

struct PhotoGridCollectionViewHost<Cell: View>: UIViewRepresentable {
    @Environment(\.vaultMainTabBarInset) private var vaultMainTabBarInset

    let orderedIDs: [String]
    let spacing: CGFloat
    let columnCount: Int
    let store: PhotoGridSelectionStore
    let coordinator: SelectionGestureCoordinator
    let autoScroller: SmoothEdgeAutoScroller
    let onSelectionCountChange: () -> Void
    @ViewBuilder let cell: (_ itemID: String, _ selectionState: CellSelectionState) -> Cell

    func makeCoordinator() -> Coordinator {
        Coordinator(host: self)
    }

    func makeUIView(context: Context) -> UICollectionView {
        let layout = PhotoGridCollectionLayout.make(columnCount: columnCount, spacing: spacing)
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = UIColor.systemBackground
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = true
        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )
        collectionView.register(
            PhotoGridHostingCollectionCell.self,
            forCellWithReuseIdentifier: PhotoGridHostingCollectionCell.reuseIdentifier
        )
        collectionView.dataSource = context.coordinator
        collectionView.delegate = context.coordinator
        collectionView.allowsSelection = false
        collectionView.allowsMultipleSelection = false
        context.coordinator.collectionView = collectionView
        context.coordinator.attachBridgeIfNeeded()
        return collectionView
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.host = self

        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )

        let width = collectionView.bounds.width
        if width > 0 {
            coordinator.gridWidth = width
        }
        coordinator.orderedIDs = orderedIDs
        coordinator.columnCount = columnCount
        coordinator.spacing = spacing

        context.coordinator.bridge?.updateGridConfiguration(
            orderedIDs: orderedIDs,
            gridWidth: width,
            columnCount: columnCount,
            spacing: spacing
        )

        if context.coordinator.lastOrderedIDs != orderedIDs {
            context.coordinator.lastOrderedIDs = orderedIDs
            collectionView.reloadData()
        }

        context.coordinator.attachBridgeIfNeeded()
    }

    static func dismantleUIView(_ uiView: UICollectionView, coordinator: Coordinator) {
        coordinator.host.store.cellRenderer = nil
        coordinator.bridge?.detach()
        coordinator.bridge = nil
    }

    @MainActor
    final class Coordinator: NSObject, UICollectionViewDataSource, UICollectionViewDelegate, PhotoGridSelectionCellRendering {
        var host: PhotoGridCollectionViewHost<Cell>
        weak var collectionView: UICollectionView?
        var bridge: SelectionGestureTouchBridge?
        var lastOrderedIDs: [String] = []

        init(host: PhotoGridCollectionViewHost<Cell>) {
            self.host = host
        }

        func attachBridgeIfNeeded() {
            guard let collectionView else { return }
            guard bridge == nil else { return }

            host.store.cellRenderer = self

            let bridge = SelectionGestureTouchBridge(
                coordinator: host.coordinator,
                autoScroller: host.autoScroller,
                store: host.store,
                onSelectionCountChange: host.onSelectionCountChange
            )
            bridge.attach(to: collectionView)
            self.bridge = bridge
        }

        func renderSelectionDelta(_ toggledIDs: Set<String>, selectedIDs: Set<String>) {
            guard let collectionView else { return }
            PhotoGridSelectionCellRenderer.applySelection(
                toggledIDs: toggledIDs,
                orderedIDs: host.orderedIDs,
                selectedIDs: selectedIDs,
                in: collectionView
            )
        }

        func renderPressed(previous: String?, current: String?) {
            guard let collectionView else { return }
            PhotoGridSelectionCellRenderer.applyPressed(
                previous: previous,
                current: current,
                orderedIDs: host.orderedIDs,
                selectedIDs: host.store.selectedIDs,
                in: collectionView
            )
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            host.orderedIDs.count
        }

        func collectionView(
            _ collectionView: UICollectionView,
            cellForItemAt indexPath: IndexPath
        ) -> UICollectionViewCell {
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: PhotoGridHostingCollectionCell.reuseIdentifier,
                    for: indexPath
                ) as? PhotoGridHostingCollectionCell,
                host.orderedIDs.indices.contains(indexPath.item)
            else {
                return UICollectionViewCell()
            }

            let itemID = host.orderedIDs[indexPath.item]
            let selected = host.store.selectedIDs.contains(itemID)
            cell.configure(
                itemID: itemID,
                allowsInteraction: false,
                usesBrowseHighlight: false,
                selectionMode: true,
                isSelected: selected,
                isPressed: false,
                rootView: host.cell(itemID, host.store.cellState(for: itemID))
            )
            return cell
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if let collectionView = scrollView as? UICollectionView {
                PhotoGridCollectionViewConfiguration.refreshScrollInsetsIfNeeded(
                    for: collectionView,
                    overlayBottomInset: host.vaultMainTabBarInset
                )
            }
            let width = scrollView.bounds.width
            guard width > 0 else { return }
            host.coordinator.gridWidth = width
            bridge?.updateGridConfiguration(
                orderedIDs: host.orderedIDs,
                gridWidth: width,
                columnCount: host.columnCount,
                spacing: host.spacing
            )
        }
    }
}

// MARK: - Native photo browse grid

struct PhotoGridNativeBrowseCollectionViewHost: UIViewRepresentable {
    @Environment(\.vaultMainTabBarInset) private var vaultMainTabBarInset

    let orderedIDs: [String]
    let photosByID: [String: PhotoItem]
    let pinnedPhotoIDs: Set<String>
    let spacing: CGFloat
    let columnCount: Int
    let highlightState: BrowseHighlightState
    let onItemTap: (String) -> Void
    let onItemLongPress: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(host: self, highlightState: highlightState)
    }

    func makeUIView(context: Context) -> UICollectionView {
        let layout = PhotoGridCollectionLayout.make(columnCount: columnCount, spacing: spacing)
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = UIColor.systemBackground
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = true
        collectionView.allowsSelection = true
        collectionView.delaysContentTouches = false
        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )
        collectionView.register(
            PhotoGridUIKitThumbnailCell.self,
            forCellWithReuseIdentifier: PhotoGridUIKitThumbnailCell.reuseIdentifier
        )
        collectionView.dataSource = context.coordinator
        collectionView.delegate = context.coordinator
        context.coordinator.collectionView = collectionView
        context.coordinator.attachLongPressRecognizer(to: collectionView)
        return collectionView
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.host = self

        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )
        DispatchQueue.main.async {
            PhotoGridCollectionViewConfiguration.applyScrollInsets(
                to: collectionView,
                overlayBottomInset: vaultMainTabBarInset
            )
        }

        if context.coordinator.lastOrderedIDs != orderedIDs {
            context.coordinator.lastOrderedIDs = orderedIDs
            collectionView.reloadData()
        }
    }

    @MainActor
    final class Coordinator: NSObject, UICollectionViewDataSource, UICollectionViewDelegate, UIGestureRecognizerDelegate {
        var host: PhotoGridNativeBrowseCollectionViewHost
        let highlightState: BrowseHighlightState
        weak var collectionView: UICollectionView?
        var lastOrderedIDs: [String] = []
        private var longPressRecognizer: UILongPressGestureRecognizer?

        init(host: PhotoGridNativeBrowseCollectionViewHost, highlightState: BrowseHighlightState) {
            self.host = host
            self.highlightState = highlightState
        }

        func attachLongPressRecognizer(to collectionView: UICollectionView) {
            guard longPressRecognizer == nil else { return }
            let recognizer = UILongPressGestureRecognizer(
                target: self,
                action: #selector(handleBrowseLongPress(_:))
            )
            recognizer.minimumPressDuration = 0.4
            // Must not cancel short taps — otherwise didSelectItemAt never fires (no navigation).
            recognizer.cancelsTouchesInView = false
            recognizer.delaysTouchesBegan = false
            recognizer.delegate = self
            collectionView.addGestureRecognizer(recognizer)
            longPressRecognizer = recognizer
        }

        @objc private func handleBrowseLongPress(_ recognizer: UILongPressGestureRecognizer) {
            guard recognizer.state == .began,
                  let collectionView,
                  let indexPath = indexPath(at: recognizer.location(in: collectionView)),
                  host.orderedIDs.indices.contains(indexPath.item)
            else { return }

            clearBrowseHighlight(on: collectionView)
            HapticFeedback.mediumImpact()
            host.onItemLongPress(host.orderedIDs[indexPath.item])
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            host.orderedIDs.count
        }

        func collectionView(
            _ collectionView: UICollectionView,
            cellForItemAt indexPath: IndexPath
        ) -> UICollectionViewCell {
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: PhotoGridUIKitThumbnailCell.reuseIdentifier,
                    for: indexPath
                ) as? PhotoGridUIKitThumbnailCell,
                host.orderedIDs.indices.contains(indexPath.item),
                let photo = host.photosByID[host.orderedIDs[indexPath.item]]
            else {
                return UICollectionViewCell()
            }

            cell.configure(
                snapshot: photo.snapshot,
                isPinned: host.pinnedPhotoIDs.contains(photo.uuid),
                selectionMode: false,
                enableBrowseHighlight: true
            )
            return cell
        }

        func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
            true
        }

        func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
            guard host.orderedIDs.indices.contains(indexPath.item) else { return }
            highlightState.setHighlightedID(host.orderedIDs[indexPath.item])
            (collectionView.cellForItem(at: indexPath) as? PhotoGridUIKitThumbnailCell)?
                .setBrowseHighlighted(true)
        }

        func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
            highlightState.setHighlightedID(nil)
            (collectionView.cellForItem(at: indexPath) as? PhotoGridUIKitThumbnailCell)?
                .setBrowseHighlighted(false)
        }

        func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
            true
        }

        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            guard host.orderedIDs.indices.contains(indexPath.item) else { return }
            HapticFeedback.lightImpact()
            host.onItemTap(host.orderedIDs[indexPath.item])
            collectionView.deselectItem(at: indexPath, animated: false)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool {
            guard gestureRecognizer === longPressRecognizer,
                  let collectionView,
                  other === collectionView.panGestureRecognizer
            else { return false }
            return true
        }

        private func indexPath(at location: CGPoint) -> IndexPath? {
            collectionView?.indexPathForItem(at: location)
        }

        private func clearBrowseHighlight(on collectionView: UICollectionView) {
            highlightState.setHighlightedID(nil)
            collectionView.indexPathsForVisibleItems.forEach { indexPath in
                (collectionView.cellForItem(at: indexPath) as? PhotoGridUIKitThumbnailCell)?
                    .setBrowseHighlighted(false, animated: true)
            }
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            guard let collectionView = scrollView as? UICollectionView else { return }
            PhotoGridCollectionViewConfiguration.refreshScrollInsetsIfNeeded(
                for: collectionView,
                overlayBottomInset: host.vaultMainTabBarInset
            )
        }
    }
}

// MARK: - Browse grid (SwiftUI cell fallback)

struct PhotoGridBrowseCollectionViewHost<Cell: View>: UIViewRepresentable {
    @Environment(\.vaultMainTabBarInset) private var vaultMainTabBarInset

    let orderedIDs: [String]
    let spacing: CGFloat
    let columnCount: Int
    let highlightState: BrowseHighlightState
    let onItemTap: (String) -> Void
    let onItemLongPress: (String) -> Void
    @ViewBuilder let cell: (_ itemID: String) -> Cell

    func makeCoordinator() -> Coordinator {
        Coordinator(host: self, highlightState: highlightState)
    }

    func makeUIView(context: Context) -> UICollectionView {
        let layout = PhotoGridCollectionLayout.make(columnCount: columnCount, spacing: spacing)
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = UIColor.systemBackground
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = true
        collectionView.allowsSelection = true
        collectionView.delaysContentTouches = false
        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )
        collectionView.register(
            PhotoGridHostingCollectionCell.self,
            forCellWithReuseIdentifier: PhotoGridHostingCollectionCell.reuseIdentifier
        )
        collectionView.dataSource = context.coordinator
        collectionView.delegate = context.coordinator
        context.coordinator.collectionView = collectionView
        context.coordinator.attachLongPressRecognizer(to: collectionView)
        return collectionView
    }

    func updateUIView(_ collectionView: UICollectionView, context: Context) {
        context.coordinator.host = self

        PhotoGridCollectionViewConfiguration.applyScrollInsets(
            to: collectionView,
            overlayBottomInset: vaultMainTabBarInset
        )

        if context.coordinator.lastOrderedIDs != orderedIDs {
            context.coordinator.lastOrderedIDs = orderedIDs
            collectionView.reloadData()
        }
    }

    @MainActor
    final class Coordinator: NSObject, UICollectionViewDataSource, UICollectionViewDelegate, UIGestureRecognizerDelegate {
        var host: PhotoGridBrowseCollectionViewHost
        let highlightState: BrowseHighlightState
        weak var collectionView: UICollectionView?
        var lastOrderedIDs: [String] = []
        private var longPressRecognizer: UILongPressGestureRecognizer?

        init(host: PhotoGridBrowseCollectionViewHost, highlightState: BrowseHighlightState) {
            self.host = host
            self.highlightState = highlightState
        }

        func attachLongPressRecognizer(to collectionView: UICollectionView) {
            guard longPressRecognizer == nil else { return }
            let recognizer = UILongPressGestureRecognizer(
                target: self,
                action: #selector(handleBrowseLongPress(_:))
            )
            recognizer.minimumPressDuration = 0.4
            recognizer.cancelsTouchesInView = false
            recognizer.delaysTouchesBegan = false
            recognizer.delegate = self
            collectionView.addGestureRecognizer(recognizer)
            longPressRecognizer = recognizer
        }

        @objc private func handleBrowseLongPress(_ recognizer: UILongPressGestureRecognizer) {
            guard recognizer.state == .began,
                  let collectionView,
                  let indexPath = indexPath(at: recognizer.location(in: collectionView)),
                  host.orderedIDs.indices.contains(indexPath.item)
            else { return }

            clearBrowseHighlight(on: collectionView)
            HapticFeedback.mediumImpact()
            host.onItemLongPress(host.orderedIDs[indexPath.item])
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            host.orderedIDs.count
        }

        func collectionView(
            _ collectionView: UICollectionView,
            cellForItemAt indexPath: IndexPath
        ) -> UICollectionViewCell {
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: PhotoGridHostingCollectionCell.reuseIdentifier,
                    for: indexPath
                ) as? PhotoGridHostingCollectionCell,
                host.orderedIDs.indices.contains(indexPath.item)
            else {
                return UICollectionViewCell()
            }

            let itemID = host.orderedIDs[indexPath.item]
            cell.configure(
                itemID: itemID,
                allowsInteraction: false,
                usesBrowseHighlight: true,
                rootView: host.cell(itemID)
            )
            return cell
        }

        func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
            true
        }

        func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
            guard host.orderedIDs.indices.contains(indexPath.item) else { return }
            let itemID = host.orderedIDs[indexPath.item]
            highlightState.setHighlightedID(itemID)
            (collectionView.cellForItem(at: indexPath) as? PhotoGridHostingCollectionCell)?
                .setBrowseHighlighted(true)
        }

        func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
            highlightState.setHighlightedID(nil)
            (collectionView.cellForItem(at: indexPath) as? PhotoGridHostingCollectionCell)?
                .setBrowseHighlighted(false)
        }

        func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
            true
        }

        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            guard host.orderedIDs.indices.contains(indexPath.item) else { return }
            HapticFeedback.lightImpact()
            host.onItemTap(host.orderedIDs[indexPath.item])
            collectionView.deselectItem(at: indexPath, animated: false)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool {
            guard gestureRecognizer === longPressRecognizer,
                  let collectionView,
                  other === collectionView.panGestureRecognizer
            else { return false }
            return true
        }

        private func indexPath(at location: CGPoint) -> IndexPath? {
            collectionView?.indexPathForItem(at: location)
        }

        private func clearBrowseHighlight(on collectionView: UICollectionView) {
            highlightState.setHighlightedID(nil)
            collectionView.indexPathsForVisibleItems.forEach { indexPath in
                (collectionView.cellForItem(at: indexPath) as? PhotoGridHostingCollectionCell)?
                    .setBrowseHighlighted(false, animated: true)
            }
        }
    }
}
