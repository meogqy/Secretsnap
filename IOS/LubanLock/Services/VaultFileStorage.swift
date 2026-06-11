import Foundation
import UIKit
import AVFoundation

final class VaultFileStorage {
    static let shared = VaultFileStorage()

    private let crypto = CbcCryptoEngine()
    private let fileManager = FileManager.default

    private var vaultDirectory: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = appSupport.appendingPathComponent("vault", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func fileURL(for fileName: String) -> URL {
        vaultDirectory.appendingPathComponent(fileName)
    }

    func encrypt(data: Data, fileName: String, vmk: Data) throws {
        let encrypted = try crypto.encryptData(data, vmk: vmk)
        try encrypted.write(to: fileURL(for: fileName), options: .completeFileProtection)
    }

    func decrypt(fileName: String, vmk: Data) throws -> Data {
        let encrypted = try Data(contentsOf: fileURL(for: fileName))
        return try crypto.decryptToData(from: encrypted, vmk: vmk)
    }

    func delete(fileName: String) {
        try? fileManager.removeItem(at: fileURL(for: fileName))
    }

    func deleteAll() {
        try? fileManager.removeItem(at: vaultDirectory)
        _ = vaultDirectory
    }

    func rename(from: String, to: String) throws {
        try fileManager.moveItem(at: fileURL(for: from), to: fileURL(for: to))
    }
}

final class ThumbnailService {
    static let shared = ThumbnailService()

    func generateThumbnail(from data: Data, isVideo: Bool) -> Data? {
        if isVideo {
            return generateVideoThumbnail(from: data)
        }
        guard let image = UIImage(data: data) else { return nil }
        let size = CGSize(width: 300, height: 300)
        let renderer = UIGraphicsImageRenderer(size: size)
        let thumb = renderer.image { _ in
            let aspect = min(size.width / image.size.width, size.height / image.size.height)
            let drawSize = CGSize(width: image.size.width * aspect, height: image.size.height * aspect)
            let origin = CGPoint(x: (size.width - drawSize.width) / 2, y: (size.height - drawSize.height) / 2)
            image.draw(in: CGRect(origin: origin, size: drawSize))
        }
        return thumb.jpegData(compressionQuality: 0.7)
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
            return UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.7)
        } catch {
            return nil
        }
    }
}
