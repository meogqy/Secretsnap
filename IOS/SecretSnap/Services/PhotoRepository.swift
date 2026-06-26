import Foundation
@preconcurrency import SwiftData
import AVFoundation

private func saveVaultContext(_ modelContext: ModelContext) throws {
    try modelContext.save()
    VaultStoreNotifications.postDataDidChange()
}

@MainActor
final class PhotoRepository: ObservableObject {
    private let storage = VaultFileStorage.shared
    private let thumbnails = ThumbnailService.shared
    private let crypto = CbcCryptoEngine()

    private var vaultScope: VaultScope {
        SessionRepository.shared.vaultScope
    }

    /// Encrypt a file from disk into the vault. Used by UI tests to seed media.
    func ingestVaultFile(
        from url: URL,
        modelContext: ModelContext,
        vmk: Data,
        displayName: String? = nil,
        expiresAt: TimeInterval? = nil
    ) async throws -> String {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }

        let data = try Data(contentsOf: url)
        let type = PhotoType.from(url: url)
        guard type != .undefined else {
            throw IngestError.unsupportedType
        }

        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        let lastModified = (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970
        let chosenName: String
        if let provided = displayName?.trimmingCharacters(in: .whitespacesAndNewlines),
           !provided.isEmpty {
            let originalExt = url.pathExtension.isEmpty ? type.mimeType.fileExtensionFromMime : url.pathExtension
            if !originalExt.isEmpty,
               !provided.lowercased().hasSuffix(".\(originalExt.lowercased())") {
                chosenName = "\(provided).\(originalExt)"
            } else {
                chosenName = provided
            }
        } else {
            chosenName = url.lastPathComponent
        }

        var videoDuration: Double?
        if type.isVideo {
            videoDuration = await Self.probeVideoDuration(url: url)
        }

        let photo = PhotoItem(
            fileName: chosenName,
            type: type,
            size: Int64(data.count),
            lastModified: lastModified.map { $0 * 1000 },
            videoDuration: videoDuration,
            expiresAt: expiresAt
        )

        try storage.encrypt(data: data, fileName: photo.internalFileName, vmk: vmk, scope: vaultScope)
        if !type.isAudio, let thumbData = thumbnails.generateThumbnail(from: data, isVideo: type.isVideo) {
            try storage.encrypt(data: thumbData, fileName: photo.internalThumbnailFileName, vmk: vmk, scope: vaultScope)
        }

        modelContext.insert(photo)
        let exif = await ExifMetadataReader.read(from: data, type: type)
        ExifMetadataReader.apply(exif, to: photo)
        try saveVaultContext(modelContext)
        return photo.uuid
    }

    func delete(photos: [PhotoItem], modelContext: ModelContext) throws {
        let uuids = Set(photos.map(\.uuid))
        if !uuids.isEmpty {
            let allRefs = try modelContext.fetch(FetchDescriptor<AlbumPhotoRef>())
            for ref in allRefs where uuids.contains(ref.photoUUID) {
                modelContext.delete(ref)
            }
        }
        for photo in photos {
            storage.delete(fileName: photo.internalFileName, scope: vaultScope)
            storage.delete(fileName: photo.internalThumbnailFileName, scope: vaultScope)
            storage.delete(fileName: photo.internalVideoPreviewFileName, scope: vaultScope)
            modelContext.delete(photo)
        }
        try saveVaultContext(modelContext)
    }

    func export(photo: PhotoItem, vmk: Data) throws -> Data {
        try storage.decrypt(fileName: photo.internalFileName, vmk: vmk, scope: vaultScope)
    }

    /// Update the display name of a `PhotoItem`. The encrypted file on disk
    /// keeps its UUID-based name; only the SwiftData `fileName` field is
    /// changed, so existing album references and backup entries remain
    /// stable.
    func rename(photo: PhotoItem, to newName: String, modelContext: ModelContext) throws {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        // Preserve the original extension so file-system hints (e.g. .m4a)
        // still match the underlying media type if the user strips them.
        let originalExtension = (photo.fileName as NSString).pathExtension
        let stem = (trimmed as NSString).deletingPathExtension
        let final: String
        if originalExtension.isEmpty {
            final = stem
        } else if trimmed.lowercased().hasSuffix(".\(originalExtension.lowercased())") {
            final = stem
        } else {
            final = "\(stem).\(originalExtension)"
        }
        photo.fileName = final
        photo.lastModified = Date().timeIntervalSince1970 * 1000
        try saveVaultContext(modelContext)
    }

    func thumbnailData(for photo: PhotoItem, vmk: Data) -> Data? {
        try? storage.decrypt(fileName: photo.internalThumbnailFileName, vmk: vmk, scope: vaultScope)
    }

    func decryptedData(for photo: PhotoItem, vmk: Data) throws -> Data {
        try storage.decrypt(fileName: photo.internalFileName, vmk: vmk, scope: vaultScope)
    }

    /// Replace encrypted vault bytes after in-app editing (rotate/crop).
    func replaceMediaData(photo: PhotoItem, data: Data, vmk: Data, modelContext: ModelContext) async throws {
        try storage.encrypt(data: data, fileName: photo.internalFileName, vmk: vmk, scope: vaultScope)
        if photo.type.isAudio {
            // Audio has no thumbnail.
        } else if let thumbData = thumbnails.generateThumbnail(from: data, isVideo: photo.type.isVideo) {
            try storage.encrypt(data: thumbData, fileName: photo.internalThumbnailFileName, vmk: vmk, scope: vaultScope)
        }
        photo.size = Int64(data.count)
        photo.lastModified = Date().timeIntervalSince1970 * 1000
        if photo.type.isImage {
            ExifMetadataReader.apply(ExifMetadataReader.readImageMetadata(from: data), to: photo)
        }
        if photo.type.isVideo {
            photo.videoDuration = await Self.probeVideoDuration(from: data)
        }
        try saveVaultContext(modelContext)
    }

    /// Persist an edited asset — overwrite the vault original or save a new copy.
    @discardableResult
    func persistEditedMedia(
        source: PhotoItem,
        data: Data,
        vmk: Data,
        modelContext: ModelContext,
        mode: EditorSaveMode,
        linkToAlbumUUID: String? = nil
    ) async throws -> PhotoItem {
        switch mode {
        case .overwriteOriginal:
            try await replaceMediaData(photo: source, data: data, vmk: vmk, modelContext: modelContext)
            return source
        case .saveAsNewCopy:
            let ext = (source.fileName as NSString).pathExtension
            let stem = (source.fileName as NSString).deletingPathExtension
            let suffix = L10n.editSavedCopySuffix
            let newName: String
            if ext.isEmpty {
                newName = "\(stem) \(suffix)"
            } else {
                newName = "\(stem) \(suffix).\(ext)"
            }

            let copy = PhotoItem(
                fileName: newName,
                type: source.type,
                size: Int64(data.count),
                lastModified: Date().timeIntervalSince1970 * 1000,
                userNote: source.userNote,
                tags: source.tags,
                capturedAt: source.capturedAt,
                captureLatitude: source.captureLatitude,
                captureLongitude: source.captureLongitude,
                capturePlaceName: source.capturePlaceName,
                pixelWidth: source.pixelWidth,
                pixelHeight: source.pixelHeight,
                cameraMake: source.cameraMake,
                cameraModel: source.cameraModel,
                videoDuration: source.videoDuration
            )

            try storage.encrypt(data: data, fileName: copy.internalFileName, vmk: vmk, scope: vaultScope)
            if !copy.type.isAudio,
               let thumbData = thumbnails.generateThumbnail(from: data, isVideo: copy.type.isVideo) {
                try storage.encrypt(
                    data: thumbData,
                    fileName: copy.internalThumbnailFileName,
                    vmk: vmk,
                    scope: vaultScope
                )
            }

            if copy.type.isImage {
                ExifMetadataReader.apply(ExifMetadataReader.readImageMetadata(from: data), to: copy)
            }
            if copy.type.isVideo {
                copy.videoDuration = await Self.probeVideoDuration(from: data)
            }

            modelContext.insert(copy)
            try saveVaultContext(modelContext)

            if let albumUUID = linkToAlbumUUID {
                let descriptor = FetchDescriptor<AlbumItem>(
                    predicate: #Predicate { $0.uuid == albumUUID }
                )
                if let album = try modelContext.fetch(descriptor).first {
                    try AlbumRepository().link(photos: [copy], to: album, modelContext: modelContext)
                }
            }
            return copy
        }
    }

    private static func probeVideoDuration(from data: Data) async -> Double? {
        let temp = FileManager.default.temporaryDirectory
            .appendingPathComponent("probe_\(UUID().uuidString).mp4")
        defer { try? FileManager.default.removeItem(at: temp) }
        do {
            try data.write(to: temp)
            return await probeVideoDuration(url: temp)
        } catch {
            return nil
        }
    }

    func updateNote(photo: PhotoItem, note: String?, modelContext: ModelContext) throws {
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        photo.userNote = trimmed?.isEmpty == true ? nil : trimmed
        try saveVaultContext(modelContext)
    }

    func updateTags(photo: PhotoItem, tags: [String], modelContext: ModelContext) throws {
        let cleaned = tags.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        photo.tags = cleaned.isEmpty ? nil : cleaned.joined(separator: ",")
        try saveVaultContext(modelContext)
    }

    /// Persist reverse-geocoded place name for header display.
    func updatePlaceName(photo: PhotoItem, placeName: String?, modelContext: ModelContext) throws {
        let trimmed = placeName?.trimmingCharacters(in: .whitespacesAndNewlines)
        photo.capturePlaceName = trimmed?.isEmpty == true ? nil : trimmed
        try saveVaultContext(modelContext)
    }

    private static func probeVideoDuration(url: URL) async -> Double? {
        let asset = AVURLAsset(url: url)
        do {
            let duration = try await asset.load(.duration)
            let seconds = CMTimeGetSeconds(duration)
            return (seconds.isFinite && seconds > 0) ? seconds : nil
        } catch {
            return nil
        }
    }

    func sortedPhotos(_ photos: [PhotoItem], sort: SortPreference, refs: [AlbumPhotoRef] = []) -> [PhotoItem] {
        let refMap = AlbumRepository.refMap(from: refs)
        return photos.sorted { lhs, rhs in
            let ascending = sort.order == .ascending
            let result: Bool
            switch sort.field {
            case .importDate:
                result = lhs.importedAt < rhs.importedAt
            case .fileName:
                result = lhs.fileName.localizedCaseInsensitiveCompare(rhs.fileName) == .orderedAscending
            case .size:
                result = lhs.size < rhs.size
            case .linkedAt:
                let l = refMap[lhs.uuid]?.linkedAt ?? 0
                let r = refMap[rhs.uuid]?.linkedAt ?? 0
                result = l < r
            case .lastModified:
                result = (lhs.lastModified ?? 0) < (rhs.lastModified ?? 0)
            }
            return ascending ? result : !result
        }
    }
}

enum IngestError: LocalizedError {
    case unsupportedType

    var errorDescription: String? {
        switch self {
        case .unsupportedType:
            return L10n.unsupportedFileType
        }
    }
}

private extension String {
    /// Reverse of `UTTypeHelper.mimeType(for:)` for the cases where we only
    /// have a MIME type at hand and need a sensible file extension hint.
    var fileExtensionFromMime: String {
        switch lowercased() {
        case "image/jpeg": return "jpg"
        case "image/png": return "png"
        case "image/gif": return "gif"
        case "image/webp": return "webp"
        case "image/heic": return "heic"
        case "video/mp4": return "mp4"
        case "video/quicktime": return "mov"
        case "video/webm": return "webm"
        case "video/x-matroska": return "mkv"
        case "audio/mpeg": return "mp3"
        case "audio/mp4": return "m4a"
        case "audio/wav": return "wav"
        case "audio/aac": return "aac"
        case "audio/flac": return "flac"
        default: return ""
        }
    }
}

@MainActor
final class AlbumRepository {
    func create(name: String, modelContext: ModelContext) throws -> AlbumItem {
        let album = AlbumItem(name: name)
        modelContext.insert(album)
        try saveVaultContext(modelContext)
        return album
    }

    func rename(album: AlbumItem, name: String, modelContext: ModelContext) throws {
        album.name = name
        album.modifiedAt = Date().timeIntervalSince1970 * 1000
        try saveVaultContext(modelContext)
    }

    func delete(album: AlbumItem, modelContext: ModelContext) throws {
        let albumUUID = album.uuid
        let descriptor = FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID })
        let refs = try modelContext.fetch(descriptor)
        refs.forEach { modelContext.delete($0) }
        modelContext.delete(album)
        try saveVaultContext(modelContext)
    }

    func link(photos: [PhotoItem], to album: AlbumItem, modelContext: ModelContext) throws {
        let albumUUID = album.uuid
        let existing = try modelContext.fetch(
            FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID })
        )
        let existingUUIDs = Set(existing.map(\.photoUUID))
        for photo in photos where !existingUUIDs.contains(photo.uuid) {
            let ref = AlbumPhotoRef(albumUUID: album.uuid, photoUUID: photo.uuid)
            modelContext.insert(ref)
        }
        album.modifiedAt = Date().timeIntervalSince1970 * 1000
        try saveVaultContext(modelContext)
    }

    func unlink(photos: [PhotoItem], from album: AlbumItem, modelContext: ModelContext) throws {
        let photoUUIDs = Set(photos.map(\.uuid))
        let albumUUID = album.uuid
        let descriptor = FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID })
        let refs = try modelContext.fetch(descriptor).filter { photoUUIDs.contains($0.photoUUID) }
        refs.forEach { modelContext.delete($0) }
        try saveVaultContext(modelContext)
    }

    func setPinned(photos: [PhotoItem], album: AlbumItem, pinned: Bool, modelContext: ModelContext) throws {
        let photoUUIDs = Set(photos.map(\.uuid))
        let albumUUID = album.uuid
        let descriptor = FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID })
        let refs = try modelContext.fetch(descriptor).filter { photoUUIDs.contains($0.photoUUID) }
        refs.forEach { $0.pinned = pinned }
        try saveVaultContext(modelContext)
    }

    func setCoverPhoto(_ photo: PhotoItem, album: AlbumItem, modelContext: ModelContext) throws {
        album.coverPhotoUUID = photo.uuid
        album.modifiedAt = Date().timeIntervalSince1970 * 1000
        try saveVaultContext(modelContext)
    }

    /// Link photo to a destination album and optionally remove from a source album.
    func move(photo: PhotoItem, from sourceAlbum: AlbumItem?, to destination: AlbumItem, modelContext: ModelContext) throws {
        if let sourceAlbum, sourceAlbum.uuid != destination.uuid {
            try unlink(photos: [photo], from: sourceAlbum, modelContext: modelContext)
        }
        let albumUUID = destination.uuid
        let photoUUID = photo.uuid
        let existing = try modelContext.fetch(
            FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID && $0.photoUUID == photoUUID })
        )
        if existing.isEmpty {
            try link(photos: [photo], to: destination, modelContext: modelContext)
        } else {
            destination.modifiedAt = Date().timeIntervalSince1970 * 1000
            try saveVaultContext(modelContext)
        }
    }

    func photos(in album: AlbumItem, allPhotos: [PhotoItem], refs: [AlbumPhotoRef]) -> [PhotoItem] {
        let uuids = Set(refs.filter { $0.albumUUID == album.uuid }.map(\.photoUUID))
        return allPhotos.filter { uuids.contains($0.uuid) }
    }

    func photoCount(in album: AlbumItem, refs: [AlbumPhotoRef]) -> Int {
        Set(refs.filter { $0.albumUUID == album.uuid }.map(\.photoUUID)).count
    }

    /// One ref per photo UUID; prefers the most recently linked entry.
    static func refMap(from refs: [AlbumPhotoRef]) -> [String: AlbumPhotoRef] {
        var map: [String: AlbumPhotoRef] = [:]
        for ref in refs {
            if let existing = map[ref.photoUUID] {
                if ref.linkedAt > existing.linkedAt {
                    map[ref.photoUUID] = ref
                }
            } else {
                map[ref.photoUUID] = ref
            }
        }
        return map
    }

    /// Remove duplicate album-photo links left by older import/link paths.
    static func deduplicateRefs(modelContext: ModelContext) throws {
        let allRefs = try modelContext.fetch(FetchDescriptor<AlbumPhotoRef>())
        var keepers: [String: AlbumPhotoRef] = [:]
        var duplicates: [AlbumPhotoRef] = []

        for ref in allRefs {
            let key = "\(ref.albumUUID)_\(ref.photoUUID)"
            if let existing = keepers[key] {
                if ref.linkedAt > existing.linkedAt {
                    duplicates.append(existing)
                    keepers[key] = ref
                } else {
                    duplicates.append(ref)
                }
            } else {
                keepers[key] = ref
            }
        }

        guard !duplicates.isEmpty else { return }
        duplicates.forEach { modelContext.delete($0) }
        try saveVaultContext(modelContext)
    }

    /// Cover photo: explicit cover, else most recently linked item, else any photo in album.
    func coverPhoto(for album: AlbumItem, photos: [PhotoItem], refs: [AlbumPhotoRef]) -> PhotoItem? {
        if let coverUUID = album.coverPhotoUUID,
           let cover = photos.first(where: { $0.uuid == coverUUID }) {
            return cover
        }
        let albumRefs = refs
            .filter { $0.albumUUID == album.uuid }
            .sorted { $0.linkedAt > $1.linkedAt }
        for ref in albumRefs {
            if let photo = photos.first(where: { $0.uuid == ref.photoUUID }) {
                return photo
            }
        }
        return photos.first
    }
}
