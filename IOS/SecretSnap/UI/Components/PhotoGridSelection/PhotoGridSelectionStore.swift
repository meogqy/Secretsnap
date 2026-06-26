import Foundation

// MARK: - Per-cell state (data only — no SwiftUI observation)

/// Selection flags for one grid item. Presentation is driven imperatively by
/// `PhotoGridSelectionCellRendering`, not by `@Published` / `@ObservedObject`.
@MainActor
final class CellSelectionState {
    var isSelected: Bool
    /// Finger-down highlight before marquee commits (Photos press-down feedback).
    var isPressed: Bool

    init(isSelected: Bool = false, isPressed: Bool = false) {
        self.isSelected = isSelected
        self.isPressed = isPressed
    }
}

// MARK: - Store protocol (Coordinator ↔ State, no View references)

/// Abstraction consumed by `SelectionGestureCoordinator` for testability and decoupling.
@MainActor
protocol PhotoGridSelectionStoring: AnyObject {
    var selectedIDs: Set<String> { get }
    func cellState(for id: String) -> CellSelectionState
    /// Applies a selection delta; returns IDs whose state flipped.
    @discardableResult
    func applyDelta(from old: Set<String>, to new: Set<String>) -> Set<String>
    func syncOrderedIDs(_ ids: [String], preservingSelection: Bool)
    func setSelectedIDs(_ ids: Set<String>)
    func setPressedID(_ id: String?)
}

// MARK: - Store implementation

/// Central selection store with incremental cell updates.
@MainActor
final class PhotoGridSelectionStore: ObservableObject, PhotoGridSelectionStoring {
    private(set) var selectedIDs: Set<String> = []

    /// IDs flipped in the most recent `applyDelta` — useful for haptics / animations.
    private(set) var lastToggledIDs: Set<String> = []

    /// Imperative UIKit renderer — bypasses SwiftUI for selection chrome updates.
    weak var cellRenderer: PhotoGridSelectionCellRendering?

    private var cellStates: [String: CellSelectionState] = [:]
    private var pressedID: String?

    func cellState(for id: String) -> CellSelectionState {
        if let existing = cellStates[id] {
            return existing
        }
        let state = CellSelectionState(isSelected: selectedIDs.contains(id))
        cellStates[id] = state
        return state
    }

    @discardableResult
    func applyDelta(from old: Set<String>, to new: Set<String>) -> Set<String> {
        let flipped = old.symmetricDifference(new)
        guard !flipped.isEmpty else { return [] }

        selectedIDs = new
        lastToggledIDs = flipped

        for id in flipped {
            let selected = new.contains(id)
            if let state = cellStates[id] {
                state.isSelected = selected
            } else {
                cellStates[id] = CellSelectionState(isSelected: selected)
            }
        }

        cellRenderer?.renderSelectionDelta(flipped, selectedIDs: new)
        return flipped
    }

    func syncOrderedIDs(_ ids: [String], preservingSelection: Bool = true) {
        let validSet = Set(ids)

        cellStates = cellStates.filter { validSet.contains($0.key) }

        for id in ids where cellStates[id] == nil {
            cellStates[id] = CellSelectionState(isSelected: false)
        }

        if preservingSelection {
            let pruned = selectedIDs.intersection(validSet)
            if pruned != selectedIDs {
                applyDelta(from: selectedIDs, to: pruned)
            } else {
                for id in ids {
                    cellStates[id]?.isSelected = selectedIDs.contains(id)
                }
                cellRenderer?.renderSelectionDelta(Set(ids), selectedIDs: selectedIDs)
            }
        } else {
            applyDelta(from: selectedIDs, to: [])
        }
    }

    func setSelectedIDs(_ ids: Set<String>) {
        applyDelta(from: selectedIDs, to: ids)
    }

    func toggle(id: String) {
        var next = selectedIDs
        if next.contains(id) {
            next.remove(id)
        } else {
            next.insert(id)
        }
        applyDelta(from: selectedIDs, to: next)
    }

    func setPressedID(_ id: String?) {
        guard pressedID != id else { return }

        let previous = pressedID

        if let previous {
            cellStates[previous]?.isPressed = false
        }

        pressedID = id

        if let id {
            cellState(for: id).isPressed = true
        }

        cellRenderer?.renderPressed(previous: previous, current: id)
    }
}
