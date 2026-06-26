import CoreImage
import AVFoundation
import UIKit

// MARK: - Filter parameters

struct FilterParameters: Equatable {
    var filterID: String
    var rotationQuarterTurns: Int = 0

    static let original = FilterParameters(filterID: PhotoFilterPreset.all[0].id)

    var preset: PhotoFilterPreset {
        PhotoFilterPreset.all.first { $0.id == filterID } ?? PhotoFilterPreset.all[0]
    }

    var requiresVideoComposition: Bool {
        normalizedQuarterTurns(rotationQuarterTurns) != 0
            || filterID != PhotoFilterPreset.all[0].id
    }

    private func normalizedQuarterTurns(_ quarterTurns: Int) -> Int {
        ((quarterTurns % 4) + 4) % 4
    }
}

// MARK: - Filterable

/// Common surface for applying preset filters to still and video sources.
protocol Filterable {
    associatedtype FilterOutput
    func applyFilter(using engine: FilterEngine, parameters: FilterParameters) -> FilterOutput
}

struct FilterableImage: Filterable {
    typealias FilterOutput = UIImage?

    let image: UIImage

    func applyFilter(using engine: FilterEngine, parameters: FilterParameters) -> UIImage? {
        engine.apply(parameters: parameters, to: image)
    }
}

struct FilterableVideoItem: Filterable {
    typealias FilterOutput = AVPlayerItem

    let asset: AVAsset
    let playerItem: AVPlayerItem
    var compositor: VideoFilterCompositor

    init(
        asset: AVAsset,
        playerItem: AVPlayerItem,
        compositor: VideoFilterCompositor = VideoFilterCompositor()
    ) {
        self.asset = asset
        self.playerItem = playerItem
        self.compositor = compositor
    }

    func applyFilter(using engine: FilterEngine, parameters: FilterParameters) -> AVPlayerItem {
        compositor.bind(parameters: parameters, to: playerItem, asset: asset)
        return playerItem
    }
}

// MARK: - Filter engine

/// Single Core Image context and preset pipeline shared by thumbnails, photos,
/// and live/export video filtering.
/// CIContext is safe for concurrent read-only rendering from background queues.
final class FilterEngine: @unchecked Sendable {
    static let shared = FilterEngine()

    private(set) var context: CIContext

    init(context: CIContext? = nil) {
        self.context = context ?? CIContext(options: [
            .useSoftwareRenderer: false,
            .cacheIntermediates: true,
        ])
    }

    // MARK: CIImage pipeline (photo + video + thumbnails)

    func apply(filter filterName: String?, to source: CIImage) -> CIImage {
        guard let filterName, let filter = CIFilter(name: filterName) else { return source }
        filter.setValue(source, forKey: kCIInputImageKey)
        return filter.outputImage ?? source
    }

    func apply(parameters: FilterParameters, to source: CIImage) -> CIImage {
        var image = source.clampedToExtent()
        let turns = normalizedQuarterTurns(parameters.rotationQuarterTurns)
        if turns != 0 {
            image = rotate(image, quarterTurns: turns)
        }
        return apply(filter: parameters.preset.filterName, to: image)
    }

    // MARK: UIImage path

    func apply(filter: CIFilter, to image: UIImage) -> UIImage? {
        guard var ciImage = CIImage(image: image) else { return nil }
        ciImage = ciImage.oriented(forExifOrientation: Int32(image.imageOrientation.exifOrientation))
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        guard let output = filter.outputImage else { return nil }
        return renderToUIImage(output, scale: image.scale)
    }

    func apply(parameters: FilterParameters, to image: UIImage) -> UIImage? {
        guard var ciImage = CIImage(image: image) else { return nil }
        ciImage = ciImage.oriented(forExifOrientation: Int32(image.imageOrientation.exifOrientation))
        let filtered = apply(parameters: parameters, to: ciImage)
        return renderToUIImage(filtered, scale: image.scale)
    }

    func apply(preset: PhotoFilterPreset, to image: UIImage) -> UIImage? {
        apply(parameters: FilterParameters(filterID: preset.id), to: image)
    }

    // MARK: Thumbnails

    func thumbnail(for preset: PhotoFilterPreset, source: CIImage, size: CGFloat = 56) -> UIImage? {
        let filtered = apply(parameters: FilterParameters(filterID: preset.id), to: source)
        return downscaleToThumbnail(filtered, size: size)
    }

    func buildThumbnails(from source: CIImage, size: CGFloat = 56) -> [String: UIImage] {
        var result: [String: UIImage] = [:]
        for preset in PhotoFilterPreset.all {
            if let thumb = thumbnail(for: preset, source: source, size: size) {
                result[preset.id] = thumb
            }
        }
        return result
    }

    // MARK: Helpers

    func renderToUIImage(_ ciImage: CIImage, scale: CGFloat = 1) -> UIImage? {
        let extent = ciImage.extent
        guard extent.width > 0, extent.height > 0,
              let cg = context.createCGImage(ciImage, from: extent) else { return nil }
        return UIImage(cgImage: cg, scale: scale, orientation: .up)
    }

    private func downscaleToThumbnail(_ image: CIImage, size: CGFloat) -> UIImage? {
        let extent = image.extent
        guard extent.width > 0, extent.height > 0 else { return nil }
        let scale = min(size / extent.width, size / extent.height)
        let scaled = image.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        return renderToUIImage(scaled)
    }

    private func normalizedQuarterTurns(_ quarterTurns: Int) -> Int {
        ((quarterTurns % 4) + 4) % 4
    }

    private func rotate(_ image: CIImage, quarterTurns: Int) -> CIImage {
        let angle = CGFloat(quarterTurns) * .pi / 2
        let transform = CGAffineTransform(translationX: image.extent.midX, y: image.extent.midY)
            .rotated(by: angle)
            .translatedBy(x: -image.extent.midX, y: -image.extent.midY)
        return image.transformed(by: transform)
    }
}

// MARK: - Video compositor

/// Binds `AVVideoComposition` instructions that delegate frame processing to
/// the shared `FilterEngine`.
struct VideoFilterCompositor {
    let engine: FilterEngine

    init(engine: FilterEngine) {
        self.engine = engine
    }

    init() {
        self.engine = FilterEngine.shared
    }

    func videoComposition(for asset: AVAsset, parameters: FilterParameters) -> AVVideoComposition? {
        guard parameters.requiresVideoComposition else { return nil }
        let engine = engine
        return AVVideoComposition(asset: asset) { request in
            let output = engine.apply(parameters: parameters, to: request.sourceImage)
            request.finish(with: output, context: engine.context)
        }
    }

    func bind(
        parameters: FilterParameters,
        to playerItem: AVPlayerItem,
        asset: AVAsset
    ) {
        playerItem.videoComposition = videoComposition(for: asset, parameters: parameters)
    }
}

extension UIImage.Orientation {
    var exifOrientation: Int {
        switch self {
        case .up: return 1
        case .down: return 3
        case .left: return 8
        case .right: return 6
        case .upMirrored: return 2
        case .downMirrored: return 4
        case .leftMirrored: return 5
        case .rightMirrored: return 7
        @unknown default: return 1
        }
    }
}
