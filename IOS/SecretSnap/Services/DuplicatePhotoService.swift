import Foundation
import UIKit
import CryptoKit

struct DuplicateGroup: Identifiable {
    let id = UUID()
    let items: [PhotoItem]

    var keeper: PhotoItem {
        items.max(by: { $0.importedAt < $1.importedAt }) ?? items[0]
    }

    var removable: [PhotoItem] {
        items.filter { $0.uuid != keeper.uuid }
    }
}

@MainActor
enum DuplicatePhotoService {
    /// Exact duplicates via SHA-256 of decrypted file bytes.
    static func findExactDuplicates(
        in photos: [PhotoItem],
        vmk: Data,
        progress: ((Double, String) -> Void)? = nil
    ) async -> [DuplicateGroup] {
        let candidates = photos.filter { $0.type.isImage || $0.type.isVideo }
        guard candidates.count > 1 else { return [] }

        let repo = PhotoRepository()
        var hashBuckets: [String: [PhotoItem]] = [:]

        for (index, photo) in candidates.enumerated() {
            progress?(Double(index + 1) / Double(candidates.count), "\(index + 1) / \(candidates.count)")
            guard let data = try? repo.decryptedData(for: photo, vmk: vmk) else { continue }
            let digest = SHA256.hash(data: data)
            let hash = digest.map { String(format: "%02x", $0) }.joined()
            hashBuckets[hash, default: []].append(photo)
        }

        return hashBuckets.values
            .filter { $0.count > 1 }
            .map { DuplicateGroup(items: $0) }
            .sorted { $0.removable.count > $1.removable.count }
    }

    /// Similar images via difference-hash; uses thumbnail or downscaled full image.
    static func findSimilarPhotos(
        in photos: [PhotoItem],
        vmk: Data,
        threshold: Int = 12,
        progress: ((Double, String) -> Void)? = nil
    ) async -> [DuplicateGroup] {
        let images = photos.filter(\.type.isImage)
        guard images.count > 1 else { return [] }

        let repo = PhotoRepository()
        var hashed: [(PhotoItem, UInt64)] = []

        for (index, photo) in images.enumerated() {
            progress?(Double(index + 1) / Double(images.count), "\(index + 1) / \(images.count)")
            guard let image = fingerprintImage(for: photo, vmk: vmk, repo: repo),
                  let hash = differenceHash(for: image) else { continue }
            hashed.append((photo, hash))
        }

        guard hashed.count > 1 else { return [] }

        // Union-find so A~B and B~C end up in one group.
        var parent = Array(0..<hashed.count)
        func find(_ i: Int) -> Int {
            if parent[i] != i { parent[i] = find(parent[i]) }
            return parent[i]
        }
        func union(_ a: Int, _ b: Int) {
            let ra = find(a), rb = find(b)
            if ra != rb { parent[rb] = ra }
        }

        for i in 0..<hashed.count {
            for j in (i + 1)..<hashed.count {
                if hammingDistance(hashed[i].1, hashed[j].1) <= threshold {
                    union(i, j)
                }
            }
        }

        var clusters: [Int: [PhotoItem]] = [:]
        for i in 0..<hashed.count {
            clusters[find(i), default: []].append(hashed[i].0)
        }

        return clusters.values
            .filter { $0.count > 1 }
            .map { DuplicateGroup(items: $0) }
            .sorted { $0.removable.count > $1.removable.count }
    }

    static func totalRemovable(in groups: [DuplicateGroup]) -> Int {
        groups.reduce(0) { $0 + $1.removable.count }
    }

    private static func fingerprintImage(for photo: PhotoItem, vmk: Data, repo: PhotoRepository) -> UIImage? {
        if let thumbData = repo.thumbnailData(for: photo, vmk: vmk),
           let image = UIImage(data: thumbData) {
            return downscale(image, maxSide: 320)
        }
        guard photo.type.isImage,
              let data = try? repo.decryptedData(for: photo, vmk: vmk),
              let image = UIImage(data: data) else { return nil }
        return downscale(image, maxSide: 320)
    }

    private static func downscale(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let size = image.size
        guard max(size.width, size.height) > maxSide else { return image }
        let scale = maxSide / max(size.width, size.height)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        UIGraphicsBeginImageContextWithOptions(newSize, true, 1)
        defer { UIGraphicsEndImageContext() }
        image.draw(in: CGRect(origin: .zero, size: newSize))
        return UIGraphicsGetImageFromCurrentImageContext() ?? image
    }

    private static func differenceHash(for image: UIImage) -> UInt64? {
        guard let cg = image.cgImage else { return nil }
        let width = 9
        let height = 8
        let colorSpace = CGColorSpaceCreateDeviceGray()
        var pixels = [UInt8](repeating: 0, count: width * height)
        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else { return nil }

        context.interpolationQuality = .medium
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))

        var hash: UInt64 = 0
        var bitIndex = 0
        for y in 0..<height {
            for x in 0..<(width - 1) {
                guard bitIndex < 64 else { break }
                let left = pixels[y * width + x]
                let right = pixels[y * width + x + 1]
                if left > right {
                    hash |= (1 << bitIndex)
                }
                bitIndex += 1
            }
        }
        return hash
    }

    private static func hammingDistance(_ a: UInt64, _ b: UInt64) -> Int {
        (a ^ b).nonzeroBitCount
    }
}
