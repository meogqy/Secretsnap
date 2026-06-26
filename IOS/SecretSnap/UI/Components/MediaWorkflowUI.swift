import SwiftUI

// MARK: - PV-style bottom action bar (Move / Delete)

struct MediaActionBottomBar: View {
    struct Item: Identifiable {
        let id = UUID()
        let title: String
        let systemImage: String
        var isDestructive = false
        var enabled = true
        var accessibilityIdentifier: String?
        let action: () -> Void
    }

    let items: [Item]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                Button(action: item.action) {
                    VStack(spacing: 4) {
                        Image(systemName: item.systemImage)
                            .font(.title3)
                        Text(item.title)
                            .font(.caption2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(item.isDestructive ? Color.red : Color.primary)
                    .opacity(item.enabled ? 1 : 0.35)
                }
                .disabled(!item.enabled)
                .modifier(OptionalAccessibilityIdentifier(item.accessibilityIdentifier))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }
}

private struct OptionalAccessibilityIdentifier: ViewModifier {
    let identifier: String?

    init(_ identifier: String?) {
        self.identifier = identifier
    }

    func body(content: Content) -> some View {
        if let identifier, !identifier.isEmpty {
            content.accessibilityIdentifier(identifier)
        } else {
            content
        }
    }
}

// MARK: - PV-style Done result sheet

struct CompletionResultSheet: View {
    let title: String
    let message: String
    let confirmTitle: String
    let onConfirm: () -> Void

    var body: some View {
        VaultDialogKit.successCard(
            title: title,
            message: message,
            confirmTitle: confirmTitle,
            onConfirm: onConfirm
        )
        .padding()
    }
}
