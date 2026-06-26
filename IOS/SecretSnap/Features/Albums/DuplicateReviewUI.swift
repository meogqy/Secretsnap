import SwiftUI
@preconcurrency import SwiftData
import UIKit

// MARK: - Scan options

struct DuplicateScanOptionsSheet: View {
    let mode: DuplicateScanMode
    let onSearch: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    Section {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(VaultPalette.primary)
                            Text(mode.optionLabel)
                                .foregroundStyle(.primary)
                        }
                    }
                }
                .listStyle(.insetGrouped)

                Button(action: onSearch) {
                    Text(L10n.search)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(VaultPalette.primaryDeep)
                .padding()
                .background(.bar)
            }
            .navigationTitle(mode.optionsTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancel) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Review model

struct DuplicateReviewGroup: Identifiable {
    let id = UUID()
    let items: [PhotoItem]
    var selectedForDeletion: Set<String>

    init(from group: DuplicateGroup) {
        let sorted = group.items.sorted { $0.importedAt > $1.importedAt }
        self.items = sorted
        let keeperID = group.keeper.uuid
        self.selectedForDeletion = Set(sorted.filter { $0.uuid != keeperID }.map(\.uuid))
    }

    var deletablePhotos: [PhotoItem] {
        items.filter { selectedForDeletion.contains($0.uuid) }
    }

    mutating func toggleDeletion(for photo: PhotoItem) {
        if selectedForDeletion.contains(photo.uuid) {
            selectedForDeletion.remove(photo.uuid)
        } else {
            let keeperCount = items.filter { !selectedForDeletion.contains($0.uuid) }.count
            guard keeperCount > 1 else { return }
            selectedForDeletion.insert(photo.uuid)
        }
    }

    mutating func selectAllDuplicatesForDeletion() {
        guard items.count > 1 else { return }
        selectedForDeletion = Set(items.dropFirst().map(\.uuid))
    }
}

struct DuplicateReviewPayload: Identifiable, Hashable {
    let id = UUID()
    let mode: DuplicateScanMode
    let albumName: String

    static func == (lhs: DuplicateReviewPayload, rhs: DuplicateReviewPayload) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Review screen

struct DuplicateReviewView: View {
    let mode: DuplicateScanMode
    let albumName: String
    @Binding var groups: [DuplicateReviewGroup]
    let onDelete: ([PhotoItem]) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirm = false

    private var selectedCount: Int {
        groups.reduce(0) { $0 + $1.selectedForDeletion.count }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach($groups) { $group in
                    DuplicateGroupCard(
                        albumName: albumName,
                        group: $group
                    )
                }
            }
            .padding()
            .padding(.bottom, 80)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(mode.reviewTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    selectAllDuplicates()
                } label: {
                    Image(systemName: "checkmark.circle")
                }
                .accessibilityLabel(L10n.selectAllDuplicates)
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                showDeleteConfirm = true
            } label: {
                Text(L10n.delete)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .disabled(selectedCount == 0)
            .padding()
            .background(.bar)
        }
        .vaultDecisionAlert(
            isPresented: $showDeleteConfirm,
            title: L10n.deleteDuplicates,
            message: AppDialogCopy.deleteDuplicatesMessage(selectedCount),
            confirmTitle: L10n.deleteItemsCount(selectedCount),
            isDestructive: true,
            onConfirm: {
                let photos = groups.flatMap(\.deletablePhotos)
                onDelete(photos)
                dismiss()
            }
        )
    }

    private func selectAllDuplicates() {
        for index in groups.indices {
            groups[index].selectAllDuplicatesForDeletion()
        }
    }
}

private struct DuplicateGroupCard: View {
    let albumName: String
    @Binding var group: DuplicateReviewGroup

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(group.items.enumerated()), id: \.element.uuid) { index, photo in
                if index > 0 {
                    Divider().padding(.leading, 72)
                }
                DuplicateReviewRow(
                    photo: photo,
                    albumName: albumName,
                    isSelectedForDeletion: group.selectedForDeletion.contains(photo.uuid)
                ) {
                    group.toggleDeletion(for: photo)
                }
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct DuplicateReviewRow: View {
    let photo: PhotoItem
    let albumName: String
    let isSelectedForDeletion: Bool
    let onToggle: () -> Void

    var body: some View {
        Button {
            HapticFeedback.selectionChanged()
            onToggle()
        } label: {
            HStack(spacing: 12) {
                DuplicatePhotoThumbnail(photo: photo)
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 6))

                Text(albumName)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Spacer()

                Image(systemName: isSelectedForDeletion ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelectedForDeletion ? VaultPalette.primary : Color(.tertiaryLabel))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct DuplicatePhotoThumbnail: View {
    let photo: PhotoItem
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Color(.tertiarySystemGroupedBackground)
                    .overlay {
                        Image(systemName: photo.type.isVideo ? "video" : "photo")
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .task(id: photo.uuid) { await load() }
    }

    private func load() async {
        guard let vmk = SessionRepository.shared.session?.vmk else { return }
        let repo = PhotoRepository()
        if let data = repo.thumbnailData(for: photo, vmk: vmk),
           let uiImage = UIImage(data: data) {
            await MainActor.run { image = uiImage }
            return
        }
        if photo.type.isImage,
           let data = try? repo.decryptedData(for: photo, vmk: vmk),
           let uiImage = UIImage(data: data) {
            await MainActor.run { image = uiImage }
        }
    }
}

enum DuplicateScanMode: Hashable {
    case exact
    case similar

    var optionsTitle: String {
        switch self {
        case .exact: return L10n.deleteExact
        case .similar: return L10n.deleteSimilar
        }
    }

    var reviewTitle: String {
        switch self {
        case .exact: return L10n.deleteExact
        case .similar: return L10n.deleteSimilar
        }
    }

    var optionLabel: String {
        switch self {
        case .exact: return L10n.exactOnly
        case .similar: return L10n.findSimilar
        }
    }

    var scanTitle: String {
        switch self {
        case .exact: return L10n.scanningExact
        case .similar: return L10n.scanningSimilar
        }
    }

    var emptyHint: String { self == .exact ? L10n.exactDuplicatesHint : L10n.similarPhotosHint }
    var resultHint: String { self == .exact ? L10n.exactDuplicatesResult : L10n.similarPhotosResult }
}
