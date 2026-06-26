import SwiftUI

/// Inline navigation title with optional item count — shared across Gallery and Albums tabs.
struct BrowseTitleHeader: View {
    let title: String
    let itemCount: Int?
    var accessibilityIdentifier: String = "screen.title"

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.9)
                .layoutPriority(2)
            if let itemCount {
                Text(L10n.galleryPhotoCount(itemCount))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
                    .layoutPriority(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .layoutPriority(1)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(accessibilityIdentifier)
    }
}
