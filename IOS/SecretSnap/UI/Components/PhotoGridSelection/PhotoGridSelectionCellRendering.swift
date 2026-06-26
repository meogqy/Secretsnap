import UIKit

// MARK: - Imperative cell presentation (UIKit native path)

/// Updates visible `UICollectionViewCell` selection chrome without SwiftUI/@Published.
@MainActor
protocol PhotoGridSelectionCellRendering: AnyObject {
    func renderSelectionDelta(_ toggledIDs: Set<String>, selectedIDs: Set<String>)
    func renderPressed(previous: String?, current: String?)
}

@MainActor
enum PhotoGridSelectionCellRenderer {
    static func applySelection(
        toggledIDs: Set<String>,
        orderedIDs: [String],
        selectedIDs: Set<String>,
        in collectionView: UICollectionView
    ) {
        for id in toggledIDs {
            guard let index = orderedIDs.firstIndex(of: id) else { continue }
            let indexPath = IndexPath(item: index, section: 0)
            let selected = selectedIDs.contains(id)

            if let cell = collectionView.cellForItem(at: indexPath) as? PhotoGridUIKitThumbnailCell {
                cell.applySelectionVisuals(isSelected: selected, isPressed: false, animated: false)
            } else if let cell = collectionView.cellForItem(at: indexPath) as? PhotoGridHostingCollectionCell {
                cell.applySelectionVisuals(isSelected: selected, isPressed: false, animated: false)
            }
        }
    }

    static func applyPressed(
        previous: String?,
        current: String?,
        orderedIDs: [String],
        selectedIDs: Set<String>,
        in collectionView: UICollectionView
    ) {
        func update(_ id: String?, pressed: Bool) {
            guard let id, let index = orderedIDs.firstIndex(of: id) else { return }
            let indexPath = IndexPath(item: index, section: 0)
            let selected = selectedIDs.contains(id)

            if let cell = collectionView.cellForItem(at: indexPath) as? PhotoGridUIKitThumbnailCell {
                cell.applySelectionVisuals(isSelected: selected, isPressed: pressed, animated: false)
            } else if let cell = collectionView.cellForItem(at: indexPath) as? PhotoGridHostingCollectionCell {
                cell.applySelectionVisuals(isSelected: selected, isPressed: pressed, animated: false)
            }
        }

        update(previous, pressed: false)
        update(current, pressed: true)
    }

    /// Re-sync every visible tile after a gesture ends (guards against binding echo).
    static func refreshVisibleSelection(
        orderedIDs: [String],
        selectedIDs: Set<String>,
        in collectionView: UICollectionView
    ) {
        for indexPath in collectionView.indexPathsForVisibleItems {
            guard orderedIDs.indices.contains(indexPath.item) else { continue }
            let id = orderedIDs[indexPath.item]
            let selected = selectedIDs.contains(id)
            if let cell = collectionView.cellForItem(at: indexPath) as? PhotoGridUIKitThumbnailCell {
                cell.applySelectionVisuals(isSelected: selected, isPressed: false, animated: false)
            } else if let cell = collectionView.cellForItem(at: indexPath) as? PhotoGridHostingCollectionCell {
                cell.applySelectionVisuals(isSelected: selected, isPressed: false, animated: false)
            }
        }
    }
}
