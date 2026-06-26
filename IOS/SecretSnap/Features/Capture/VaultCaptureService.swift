import Foundation
@preconcurrency import SwiftData

enum VaultCaptureKind {
    case photo
    case video
    case audio
}

@MainActor
enum VaultCaptureService {
    static func ingestCapture(
        from url: URL,
        kind: VaultCaptureKind,
        validityDays: Int,
        album: AlbumItem? = nil,
        modelContext: ModelContext
    ) async throws {
        guard let vmk = SessionRepository.shared.session?.vmk else {
            throw CaptureError.vaultLocked
        }

        let importedAt = Date().timeIntervalSince1970 * 1000
        let expiresAt = AppConfig.expiresAt(importedAtMs: importedAt, validityDays: validityDays)
        let displayName: String?
        switch kind {
        case .photo:
            displayName = "IMG_\(Self.timestampToken()).jpg"
        case .video:
            displayName = "VID_\(Self.timestampToken()).mov"
        case .audio:
            displayName = L10n.recordingFileName(Self.timestampToken())
        }

        let repo = PhotoRepository()
        let photoUUID = try await repo.ingestVaultFile(
            from: url,
            modelContext: modelContext,
            vmk: vmk,
            displayName: displayName,
            expiresAt: expiresAt
        )

        if let album {
            let uuid = photoUUID
            var descriptor = FetchDescriptor<PhotoItem>(predicate: #Predicate { $0.uuid == uuid })
            descriptor.fetchLimit = 1
            if let photo = try modelContext.fetch(descriptor).first {
                try AlbumRepository().link(photos: [photo], to: album, modelContext: modelContext)
            }
        }

        try? FileManager.default.removeItem(at: url)
    }

    private static func timestampToken() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return formatter.string(from: Date())
    }

    enum CaptureError: LocalizedError {
        case vaultLocked

        var errorDescription: String? {
            switch self {
            case .vaultLocked: return L10n.error
            }
        }
    }
}
