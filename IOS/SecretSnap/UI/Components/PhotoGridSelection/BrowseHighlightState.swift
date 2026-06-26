import Combine
import Foundation

// MARK: - Browse callbacks (UIKit collection delegate)

struct PhotoGridBrowseCallbacks {
    let onNavigate: (PhotoItem) -> Void
    let onLongPress: (PhotoItem) -> Void
}

/// Tracks which browse-grid item is currently touch-highlighted.
/// Updated from `UICollectionViewDelegate` highlight callbacks — not from SwiftUI gestures.
@MainActor
final class BrowseHighlightState: ObservableObject {
    @Published private(set) var highlightedID: String?

    func setHighlightedID(_ id: String?) {
        guard highlightedID != id else { return }
        highlightedID = id
    }
}
