import SwiftUI

// MARK: - Layout metrics

enum VaultMainTabBarHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct VaultMainTabBarInsetKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var vaultMainTabBarInset: CGFloat {
        get { self[VaultMainTabBarInsetKey.self] }
        set { self[VaultMainTabBarInsetKey.self] = newValue }
    }
}

extension View {
    /// Extra bottom scroll margin so the last row clears the main tab bar.
    func vaultMainTabBarScrollInset(extra: CGFloat = 8) -> some View {
        modifier(VaultMainTabBarScrollInsetModifier(extra: extra))
    }

    /// Bottom padding for non-scroll layouts (grids, stacks).
    func vaultMainTabBarBottomPadding(extra: CGFloat = 8) -> some View {
        modifier(VaultMainTabBarBottomPaddingModifier(extra: extra))
    }
}

private struct VaultMainTabBarScrollInsetModifier: ViewModifier {
    @Environment(\.vaultMainTabBarInset) private var inset
    var extra: CGFloat

    func body(content: Content) -> some View {
        content
            .contentMargins(.bottom, inset + extra, for: .scrollContent)
    }
}

private struct VaultMainTabBarBottomPaddingModifier: ViewModifier {
    @Environment(\.vaultMainTabBarInset) private var inset
    var extra: CGFloat

    func body(content: Content) -> some View {
        content
            .safeAreaPadding(.bottom, inset > 0 ? inset + extra : 0)
    }
}

/// Primary app navigation — bottom-aligned for one-handed reach on modern iPhones.
struct VaultBottomTabBar: View {
    /// Fallback before GeometryReader reports the live height (tabs + home indicator).
    static let estimatedHeight: CGFloat = 84

    @Binding var selection: VaultSection
    @Environment(\.colorScheme) private var colorScheme

    private struct TabDescriptor: Identifiable {
        let section: VaultSection
        let title: String
        let symbol: String
        let accessibilityID: String

        var id: VaultSection { section }
    }

    private var tabs: [TabDescriptor] {
        [
            TabDescriptor(
                section: .library,
                title: L10n.allFiles,
                symbol: "photo.on.rectangle.angled",
                accessibilityID: "root.tab.library"
            ),
            TabDescriptor(
                section: .collections,
                title: L10n.albums,
                symbol: "rectangle.stack",
                accessibilityID: "root.tab.collections"
            ),
            TabDescriptor(
                section: .preferences,
                title: L10n.settings,
                symbol: "gearshape.fill",
                accessibilityID: "root.tab.settings"
            ),
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .overlay(VaultPalette.borderSubtle(for: colorScheme))

            HStack(spacing: 0) {
                ForEach(tabs) { tab in
                    tabButton(tab)
                }
            }
            .padding(.horizontal, 4)
            .padding(.top, 6)
            .padding(.bottom, 2)
        }
        .background {
            barBackground
                .ignoresSafeArea(edges: .bottom)
        }
        .background {
            GeometryReader { proxy in
                Color.clear
                    .preference(key: VaultMainTabBarHeightKey.self, value: proxy.size.height)
            }
        }
        .accessibilityIdentifier("root.tab-bar")
        .refreshOnLocaleChange()
    }

    @ViewBuilder
    private func tabButton(_ tab: TabDescriptor) -> some View {
        let isSelected = selection == tab.section

        Button {
            guard selection != tab.section else { return }
            selection = tab.section
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.symbol)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .symbolVariant(isSelected ? .fill : .none)

                Text(tab.title)
                    .font(.caption2.weight(isSelected ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .foregroundStyle(isSelected ? VaultPalette.accentPrimary(for: colorScheme) : Color.secondary)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(VaultPalette.tintedPanelFill(for: colorScheme, lightOpacity: 0.16))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(tab.accessibilityID)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }

    private var barBackground: some View {
        VaultPalette.surfaceCard(for: colorScheme)
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.08), radius: 12, y: -4)
    }
}
