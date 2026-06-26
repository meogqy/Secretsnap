import SwiftData
import SwiftUI

/// iOS 18 Photos-style photo picker sheet.
///
/// Visually mirrors the system "Choose from Library" surface:
/// - large, fully rounded modal sheet (28pt corner radius)
/// - top bar: Cancel (left) · Title (center) · "Done (N)" confirm (right)
/// - 3-column photo grid with corner checkmark + scale-bounce selection
///
/// Interaction parity with the system picker:
/// - tap-to-toggle single selection
/// - drag-to-select many items (scroll-safe; vertical scrolling still wins)
/// - smooth edge auto-scroll while dragging near the top/bottom edges
/// - light haptic feedback on every state change
///
/// Implementation note:
/// The drag-to-select logic and haptics are owned by `SelectablePhotoGridView`
/// (defined in `UI/Components/PhotoGridDragSelect.swift`). This view only
/// composes the chrome — title bar, grid container, done button — and wires
/// the photo source / selection binding.
struct VaultSelectionView: View {
    let photos: [PhotoItem]
    @Binding var selection: Set<String>
    let onDone: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private let titleText = L10n.privateTransferSelectVault

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                photoGrid
            }
            .background(backgroundColor)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(L10n.cancel, action: dismiss.callAsFunction)
                        .accessibilityIdentifier("vaultPicker.cancel")
                }
                ToolbarItem(placement: .principal) {
                    Text(titleText)
                        .font(.headline)
                        .lineLimit(1)
                        .accessibilityIdentifier("vaultPicker.title")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    doneButton
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(backgroundColor, for: .navigationBar)
        }
        .presentationDetents([.large])
        .presentationCornerRadius(28)
        .presentationDragIndicator(.hidden)
        .tint(VaultPalette.accentPrimary(for: colorScheme))
    }

    // MARK: - Grid

    @ViewBuilder
    private var photoGrid: some View {
        if photos.isEmpty {
            emptyState
        } else {
            SelectablePhotoGridView(
                photos: photos,
                selectionMode: true,
                selectedIDs: $selection,
                browseCallbacks: PhotoGridBrowseCallbacks(
                    onNavigate: { _ in },
                    onLongPress: { _ in }
                ),
                interactionPolicy: .selectionMode
            )
            .padding(.horizontal, 2)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "tray")
                .font(.system(size: 36, weight: .regular))
                .foregroundStyle(.secondary)
            Text(L10n.privateTransferNoFilesSelected)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Top bar

    private var doneButton: some View {
        let count = selection.count
        let title = count > 0 ? "\(L10n.ok) (\(count))" : L10n.ok
        return Button(title) {
            onDone()
            dismiss()
        }
        .disabled(count == 0)
        .accessibilityIdentifier("vaultPicker.done")
    }

    // MARK: - Chrome

    private var backgroundColor: Color {
        colorScheme == .dark
            ? Color(.systemBackground)
            : Color(.systemBackground)
    }
}

// MARK: - Sheet wrapper

extension View {
    /// Presents a `VaultSelectionView` as a large rounded sheet.
    /// The picker reads its photo source and selection from the host view.
    func vaultPickerSheet(
        isPresented: Binding<Bool>,
        photos: [PhotoItem],
        selection: Binding<Set<String>>,
        onDone: @escaping () -> Void
    ) -> some View {
        sheet(isPresented: isPresented) {
            VaultSelectionView(
                photos: photos,
                selection: selection,
                onDone: onDone
            )
        }
    }
}