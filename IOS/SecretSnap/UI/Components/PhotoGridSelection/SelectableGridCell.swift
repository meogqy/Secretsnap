import SwiftUI

// MARK: - Per-cell selection wrapper (presentation-free)

/// Static cell content wrapper. Selection chrome is rendered imperatively by
/// `PhotoGridUIKitThumbnailCell` / `PhotoGridHostingCollectionCell` — not here.
struct SelectableGridCell<Content: View>: View {
    let isSelected: Bool
    @ViewBuilder let content: (_ isSelected: Bool) -> Content

    init(state: CellSelectionState, @ViewBuilder content: @escaping (_ isSelected: Bool) -> Content) {
        self.isSelected = state.isSelected
        self.content = content
    }

    init(isSelected: Bool, @ViewBuilder content: @escaping (_ isSelected: Bool) -> Content) {
        self.isSelected = isSelected
        self.content = content
    }

    var body: some View {
        content(isSelected)
    }
}
