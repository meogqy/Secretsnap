import SwiftUI

// MARK: - Archive UI tokens (guide / onboarding)

enum ArchiveUIStyle {
    enum Guide {
        static let itemSpacing: CGFloat = 12
        static let iconSpacing: CGFloat = 12
        static let iconWidth: CGFloat = 22
        static let iconTopInset: CGFloat = 1
        static let horizontalInset: CGFloat = 32

        static let defaultIcon = "checkmark.circle.fill"

        static let bodyFont: Font = .body
        static let highlightedFont: Font = .body.weight(.medium)

        static var iconColor: Color { VaultPalette.primary }
        static var bodyColor: Color { .secondary }
        static var highlightedColor: Color { .primary }
    }
}

// MARK: - Guide list item

/// Standard onboarding / guide row — consistent icon, typography, and spacing.
struct GuideListItem: View {
    let title: String
    var icon: String = ArchiveUIStyle.Guide.defaultIcon
    var isHighlighted: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: ArchiveUIStyle.Guide.iconSpacing) {
            if !isHighlighted {
                Image(systemName: icon)
                    .font(ArchiveUIStyle.Guide.bodyFont)
                    .foregroundStyle(ArchiveUIStyle.Guide.iconColor)
                    .frame(
                        width: ArchiveUIStyle.Guide.iconWidth,
                        alignment: .center
                    )
                    .padding(.top, ArchiveUIStyle.Guide.iconTopInset)
                    .accessibilityHidden(true)
            }

            Text(Self.sanitized(title))
                .font(isHighlighted ? ArchiveUIStyle.Guide.highlightedFont : ArchiveUIStyle.Guide.bodyFont)
                .foregroundStyle(isHighlighted ? ArchiveUIStyle.Guide.highlightedColor : ArchiveUIStyle.Guide.bodyColor)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Strip legacy copy prefixes (`·`, `•`, `*`) so the checkmark icon is the only marker.
    static func sanitized(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let legacyPrefixes = ["· ", "• ", "* ", "- ", "·", "•", "*"]
        for prefix in legacyPrefixes {
            if text.hasPrefix(prefix) {
                text = String(text.dropFirst(prefix.count))
                    .trimmingCharacters(in: .whitespaces)
            }
        }
        return text
    }
}

// MARK: - Guide list

struct GuideList: View {
    var subtitle: String?
    let bullets: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: ArchiveUIStyle.Guide.itemSpacing) {
            if let subtitle {
                GuideListItem(title: subtitle, isHighlighted: true)
            }
            ForEach(bullets, id: \.self) { bullet in
                GuideListItem(title: bullet)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
