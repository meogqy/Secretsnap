import Foundation
import SwiftData
import Photos
import UniformTypeIdentifiers

enum ImportSource {
    case inApp
    case share
}

struct ImportResult {
    let photoUUID: String
    let deleteAttempted: Bool
    let originalDeleted: Bool
}

@MainActor
final class PhotoRepository: ObservableObject {
    private let storage = VaultFileStorage.shared
    private let thumbnails = ThumbnailService.shared
    private let crypto = CbcCryptoEngine()

    func importPhoto(
        from url: URL,
        source: ImportSource,
        modelContext: ModelContext,
        vmk: Data,
        deleteOriginal: Bool
    ) async throws -> ImportResult {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }

        let data = try Data(contentsOf: url)
        let type = PhotoType.from(url: url)
        guard type != .undefined else {
            throw ImportError.unsupportedType
        }

        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        let lastModified = (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970
        let photo = PhotoItem(
            fileName: url.lastPathComponent,
            type: type,
            size: Int64(data.count),
            lastModified: lastModified.map { $0 * 1000 }
        )

        try storage.encrypt(data: data, fileName: photo.internalFileName, vmk: vmk)
        if let thumbData = thumbnails.generateThumbnail(from: data, isVideo: type.isVideo) {
            try storage.encrypt(data: thumbData, fileName: photo.internalThumbnailFileName, vmk: vmk)
        }

        modelContext.insert(photo)
        try modelContext.save()

        var originalDeleted = false
        var deleteAttempted = false
        if deleteOriginal && source == .inApp {
            deleteAttempted = true
            originalDeleted = await deleteFromPhotoLibrary(assetURL: url)
        }

        return ImportResult(photoUUID: photo.uuid, deleteAttempted: deleteAttempted, originalDeleted: originalDeleted)
    }

    func importPhotos(
        urls: [URL],
        source: ImportSource,
        modelContext: ModelContext,
        vmk: Data,
        deleteOriginal: Bool,
        onProgress: @escaping (Int, Int) -> Void
    ) async -> [(url: URL, result: Result<ImportResult, Error>)] {
        var results: [(URL, Result<ImportResult, Error>)] = []
        for (index, url) in urls.enumerated() {
            do {
                let result = try await importPhoto(
                    from: url,
                    source: source,
                    modelContext: modelContext,
                    vmk: vmk,
                    deleteOriginal: deleteOriginal
                )
                results.append((url, .success(result)))
            } catch {
                results.append((url, .failure(error)))
            }
            onProgress(index + 1, urls.count)
        }
        return results
    }

    func delete(photos: [PhotoItem], modelContext: ModelContext) throws {
        for photo in photos {
            storage.delete(fileName: photo.internalFileName)
            storage.delete(fileName: photo.internalThumbnailFileName)
            storage.delete(fileName: photo.internalVideoPreviewFileName)
            modelContext.delete(photo)
        }
        try modelContext.save()
    }

    func export(photo: PhotoItem, vmk: Data) throws -> Data {
        try storage.decrypt(fileName: photo.internalFileName, vmk: vmk)
    }

    func thumbnailData(for photo: PhotoItem, vmk: Data) -> Data? {
        try? storage.decrypt(fileName: photo.internalThumbnailFileName, vmk: vmk)
    }

    func decryptedData(for photo: PhotoItem, vmk: Data) throws -> Data {
        try storage.decrypt(fileName: photo.internalFileName, vmk: vmk)
    }

    func sortedPhotos(_ photos: [PhotoItem], sort: SortPreference, refs: [AlbumPhotoRef] = []) -> [PhotoItem] {
        let refMap = Dictionary(uniqueKeysWithValues: refs.map { ($0.photoUUID, $0) })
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

    private func deleteFromPhotoLibrary(assetURL: URL) async -> Bool {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
                guard status == .authorized || status == .limited else {
                    continuation.resume(returning: false)
                    return
                }
                let isVideo = assetURL.pathExtension.lowercased().hasPrefix("m4v") ||
                              ["mp4", "mov", "m4v"].contains(assetURL.pathExtension.lowercased())
                let targetName = assetURL.lastPathComponent
                var assetToDelete: PHAsset?

                // Try matching by localIdentifier first (most robust), then fall back to filename.
                let mediaType: PHAssetMediaType = isVideo ? .video : .image
                let options = PHFetchOptions()
                let allAssets = PHAsset.fetchAssets(with: mediaType, options: options)
                allAssets.enumerateObjects { asset, _, stop in
                    let resources = PHAssetResource.assetResources(for: asset)
                    if resources.contains(where: { $0.originalFilename == targetName }) {
                        assetToDelete = asset
                        stop.pointee = true
                    }
                }
                guard let asset = assetToDelete else {
                    continuation.resume(returning: false)
                    return
                }
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.deleteAssets([asset] as NSArray)
                }) { success, _ in
                    continuation.resume(returning: success)
                }
            }
        }
    }
}

enum ImportError: LocalizedError {
    case unsupportedType

    var errorDescription: String? { "不支持的文件类型" }
}

@MainActor
final class AlbumRepository {
    func create(name: String, modelContext: ModelContext) throws -> AlbumItem {
        let album = AlbumItem(name: name)
        modelContext.insert(album)
        try modelContext.save()
        return album
    }

    func rename(album: AlbumItem, name: String, modelContext: ModelContext) throws {
        album.name = name
        album.modifiedAt = Date().timeIntervalSince1970 * 1000
        try modelContext.save()
    }

    func delete(album: AlbumItem, modelContext: ModelContext) throws {
        let albumUUID = album.uuid
        let descriptor = FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID })
        let refs = try modelContext.fetch(descriptor)
        refs.forEach { modelContext.delete($0) }
        modelContext.delete(album)
        try modelContext.save()
    }

    func link(photos: [PhotoItem], to album: AlbumItem, modelContext: ModelContext) throws {
        for photo in photos {
            let ref = AlbumPhotoRef(albumUUID: album.uuid, photoUUID: photo.uuid)
            modelContext.insert(ref)
        }
        album.modifiedAt = Date().timeIntervalSince1970 * 1000
        try modelContext.save()
    }

    func unlink(photos: [PhotoItem], from album: AlbumItem, modelContext: ModelContext) throws {
        let photoUUIDs = Set(photos.map(\.uuid))
        let albumUUID = album.uuid
        let descriptor = FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID })
        let refs = try modelContext.fetch(descriptor).filter { photoUUIDs.contains($0.photoUUID) }
        refs.forEach { modelContext.delete($0) }
        try modelContext.save()
    }

    func setPinned(photos: [PhotoItem], album: AlbumItem, pinned: Bool, modelContext: ModelContext) throws {
        let photoUUIDs = Set(photos.map(\.uuid))
        let albumUUID = album.uuid
        let descriptor = FetchDescriptor<AlbumPhotoRef>(predicate: #Predicate { $0.albumUUID == albumUUID })
        let refs = try modelContext.fetch(descriptor).filter { photoUUIDs.contains($0.photoUUID) }
        refs.forEach { $0.pinned = pinned }
        try modelContext.save()
    }

    func photos(in album: AlbumItem, allPhotos: [PhotoItem], refs: [AlbumPhotoRef]) -> [PhotoItem] {
        let uuids = Set(refs.filter { $0.albumUUID == album.uuid }.map(\.photoUUID))
        return allPhotos.filter { uuids.contains($0.uuid) }
    }
}
