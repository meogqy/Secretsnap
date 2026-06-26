import Foundation
@preconcurrency import SwiftData

/// Deletes vault items whose `expiresAt` timestamp has passed.
@MainActor
enum ContentExpirationService {
    static func purgeExpired(modelContext: ModelContext) throws -> Int {
        let now = Date().timeIntervalSince1970 * 1000
        let descriptor = FetchDescriptor<PhotoItem>()
        let all = try modelContext.fetch(descriptor)
        let expired = all.filter { photo in
            guard let expiresAt = photo.expiresAt else { return false }
            return expiresAt <= now
        }
        guard !expired.isEmpty else { return 0 }

        let repo = PhotoRepository()
        try repo.delete(photos: expired, modelContext: modelContext)
        return expired.count
    }
}
