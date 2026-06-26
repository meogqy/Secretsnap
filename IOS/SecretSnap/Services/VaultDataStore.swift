import Foundation
@preconcurrency import SwiftData

final class VaultDataStore {
    static let shared = VaultDataStore()

    let primaryContainer: ModelContainer
    let decoyContainer: ModelContainer

    private(set) var activeScope: VaultScope = .primary

    var activeContainer: ModelContainer {
        activeScope == .decoy ? decoyContainer : primaryContainer
    }

    private init() {
        let schema = Schema([PhotoItem.self, AlbumItem.self, AlbumPhotoRef.self])
        let fileManager = FileManager.default
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]

        let primaryConfig = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .none
        )
        let decoyURL = appSupport.appendingPathComponent("decoy.store")
        let decoyConfig = ModelConfiguration(
            "decoy",
            schema: schema,
            url: decoyURL,
            cloudKitDatabase: .none
        )

        do {
            primaryContainer = try ModelContainer(for: schema, configurations: [primaryConfig])
            decoyContainer = try ModelContainer(for: schema, configurations: [decoyConfig])
        } catch {
            fatalError("Could not create ModelContainers: \(error)")
        }
    }

    func setActiveScope(_ scope: VaultScope) {
        activeScope = scope
    }

    @MainActor
    func wipeDecoyDatabase() throws {
        let context = decoyContainer.mainContext
        try context.delete(model: PhotoItem.self)
        try context.delete(model: AlbumItem.self)
        try context.delete(model: AlbumPhotoRef.self)
        try context.save()
    }
}
