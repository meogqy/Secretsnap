import Foundation
import UIKit
import AVFoundation

final class VaultFileStorage {
    static let shared = VaultFileStorage()

    private let crypto = CbcCryptoEngine()
    private let fileManager = FileManager.default

    private func vaultDirectory(scope: VaultScope) -> URL {
        let folderName = scope == .decoy ? "vault-decoy" : "vault"
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = appSupport.appendingPathComponent(folderName, isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func fileURL(for fileName: String, scope: VaultScope = .primary) -> URL {
        vaultDirectory(scope: scope).appendingPathComponent(fileName)
    }

    func encrypt(data: Data, fileName: String, vmk: Data, scope: VaultScope = .primary) throws {
        let encrypted = try crypto.encryptData(data, vmk: vmk)
        try encrypted.write(to: fileURL(for: fileName, scope: scope), options: .completeFileProtection)
    }

    func decrypt(fileName: String, vmk: Data, scope: VaultScope = .primary) throws -> Data {
        let encrypted = try Data(contentsOf: fileURL(for: fileName, scope: scope))
        return try crypto.decryptToData(from: encrypted, vmk: vmk)
    }

    func delete(fileName: String, scope: VaultScope = .primary) {
        try? fileManager.removeItem(at: fileURL(for: fileName, scope: scope))
    }

    func deleteAll(scope: VaultScope = .primary) {
        let dir = vaultDirectory(scope: scope)
        try? fileManager.removeItem(at: dir)
        _ = vaultDirectory(scope: scope)
    }

    func rename(from: String, to: String, scope: VaultScope = .primary) throws {
        try fileManager.moveItem(
            at: fileURL(for: from, scope: scope),
            to: fileURL(for: to, scope: scope)
        )
    }
}

final class ThumbnailService {
    static let shared = ThumbnailService()

    func generateThumbnail(from data: Data, isVideo: Bool) -> Data? {
        if isVideo {
            return generateVideoThumbnail(from: data)
        }
        guard let image = DeviceCapabilities.downsampledImage(from: data, maxPixelSize: 300) else {
            return nil
        }
        return DeviceCapabilities.jpegData(from: image, compressionQuality: 0.7)
    }

    private func generateVideoThumbnail(from data: Data) -> Data? {
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
        defer { try? FileManager.default.removeItem(at: tempURL) }
        do {
            try data.write(to: tempURL)
            let asset = AVAsset(url: tempURL)
            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true
            generator.maximumSize = CGSize(width: 300, height: 300)
            let cgImage = try generator.copyCGImage(at: .zero, actualTime: nil)
            return DeviceCapabilities.jpegData(from: UIImage(cgImage: cgImage), compressionQuality: 0.7)
        } catch {
            return nil
        }
    }
}
