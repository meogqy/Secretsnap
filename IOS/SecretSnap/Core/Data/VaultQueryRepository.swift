import Foundation
@preconcurrency import SwiftData

// MARK: - SwiftData fetch bridge
//
// Centralizes `#Predicate` / `FetchDescriptor` usage so `@Query` macros are not
// duplicated across SwiftUI views (which amplifies Swift 6 Sendable warnings).
// All fetches run on the main actor where `ModelContext` is valid.

enum VaultStoreNotifications {
    static let dataDidChange = Notification.Name("VaultStoreDataDidChange")

    static func postDataDidChange() {
        NotificationCenter.default.post(name: dataDidChange, object: nil)
    }
}

@MainActor
final class VaultQueryRepository {
    static let shared = VaultQueryRepository()

    private init() {}

    func allPhotoSnapshots(in context: ModelContext) throws -> [PhotoItemSnapshot] {
        let descriptor = FetchDescriptor<PhotoItem>(
            sortBy: [SortDescriptor(\.importedAt, order: .reverse)]
        )
        return try context.fetch(descriptor).map(PhotoItemSnapshot.init(from:))
    }

    func geoTaggedPhotoSnapshots(in context: ModelContext) throws -> [PhotoItemSnapshot] {
        let descriptor = FetchDescriptor<PhotoItem>(
            predicate: #Predicate<PhotoItem> {
                $0.captureLatitude != nil && $0.captureLongitude != nil
            },
            sortBy: [SortDescriptor(\.capturedAt, order: .reverse)]
        )
        return try context.fetch(descriptor).map(PhotoItemSnapshot.init(from:))
    }

    func albumSnapshots(in context: ModelContext) throws -> [AlbumItemSnapshot] {
        let descriptor = FetchDescriptor<AlbumItem>(
            sortBy: [SortDescriptor(\.modifiedAt, order: .reverse)]
        )
        return try context.fetch(descriptor).map(AlbumItemSnapshot.init(from:))
    }

    /// Resolves a live model for navigation / mutation (main actor only).
    func photo(uuid: String, in context: ModelContext) throws -> PhotoItem? {
        var descriptor = FetchDescriptor<PhotoItem>(
            predicate: #Predicate<PhotoItem> { $0.uuid == uuid }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
