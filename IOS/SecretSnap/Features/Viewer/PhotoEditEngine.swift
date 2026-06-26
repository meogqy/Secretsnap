import CoreImage
import AVFoundation
import PencilKit
import UIKit

// MARK: - Save destination

enum EditorSaveMode {
    case overwriteOriginal
    case saveAsNewCopy
}

// MARK: - Privacy mask (mosaic / blur)

enum PrivacyMaskKind: String, CaseIterable, Identifiable {
    case mosaic
    case blur

    var id: String { rawValue }

    var title: String {
        switch self {
        case .mosaic: return L10n.privacyMosaic
        case .blur: return L10n.privacyBlur
        }
    }
}

struct PrivacyMaskStroke: Identifiable, Equatable {
    let id: UUID
    /// Normalized rect in image space (0...1).
    var rect: CGRect
    var kind: PrivacyMaskKind

    init(id: UUID = UUID(), rect: CGRect, kind: PrivacyMaskKind) {
        self.id = id
        self.rect = rect
        self.kind = kind
    }
}

// MARK: - System-aligned filter presets (Photos app naming)

struct PhotoFilterPreset: Identifiable, Hashable {
    let id: String
    let title: String
    /// Core Image filter name; nil = original.
    let filterName: String?

    static let all: [PhotoFilterPreset] = [
        .init(id: "original", title: L10n.filterOriginal, filterName: nil),
        .init(id: "vivid", title: L10n.filterVivid, filterName: "CIPhotoEffectVivid"),
        .init(id: "vivid_warm", title: L10n.filterVividWarm, filterName: "CIPhotoEffectVividWarm"),
        .init(id: "vivid_cool", title: L10n.filterVividCool, filterName: "CIPhotoEffectVividCool"),
        .init(id: "dramatic", title: L10n.filterDramatic, filterName: "CIPhotoEffectDramatic"),
        .init(id: "dramatic_warm", title: L10n.filterDramaticWarm, filterName: "CIPhotoEffectDramaticWarm"),
        .init(id: "dramatic_cool", title: L10n.filterDramaticCool, filterName: "CIPhotoEffectDramaticCool"),
        .init(id: "mono", title: L10n.filterMono, filterName: "CIPhotoEffectMono"),
        .init(id: "silvertone", title: L10n.filterSilvertone, filterName: "CIPhotoEffectTonal"),
        .init(id: "noir", title: L10n.filterNoir, filterName: "CIPhotoEffectNoir"),
    ]
}

// MARK: - Adjustments (Photos-style sliders)

enum PhotoAdjustKind: String, CaseIterable, Identifiable {
    case exposure
    case brilliance
    case highlights
    case shadows
    case contrast
    case brightness
    case blackPoint
    case saturation
    case vibrance
    case warmth
    case tint

    var id: String { rawValue }

    var title: String {
        switch self {
        case .exposure: return L10n.adjustExposure
        case .brilliance: return L10n.adjustBrilliance
        case .highlights: return L10n.adjustHighlights
        case .shadows: return L10n.adjustShadows
        case .contrast: return L10n.adjustContrast
        case .brightness: return L10n.adjustBrightness
        case .blackPoint: return L10n.adjustBlackPoint
        case .saturation: return L10n.adjustSaturation
        case .vibrance: return L10n.adjustVibrance
        case .warmth: return L10n.adjustWarmth
        case .tint: return L10n.adjustTint
        }
    }

    var systemImage: String {
        switch self {
        case .exposure: return "plusminus.circle"
        case .brilliance: return "sparkles"
        case .highlights: return "sun.max"
        case .shadows: return "moon"
        case .contrast: return "circle.lefthalf.filled"
        case .brightness: return "sun.min"
        case .blackPoint: return "circle.fill"
        case .saturation: return "drop.fill"
        case .vibrance: return "leaf.fill"
        case .warmth: return "thermometer.sun"
        case .tint: return "paintpalette.fill"
        }
    }

    /// Slider range mapped to Photos-like feel.
    var range: ClosedRange<Double> { -1...1 }

    var defaultValue: Double { 0 }
}

struct PhotoAdjustments: Equatable {
    var values: [PhotoAdjustKind: Double] = Dictionary(
        uniqueKeysWithValues: PhotoAdjustKind.allCases.map { ($0, 0.0) }
    )

    subscript(_ kind: PhotoAdjustKind) -> Double {
        get { values[kind, default: 0] }
        set { values[kind] = newValue }
    }

    var isDefault: Bool {
        PhotoAdjustKind.allCases.allSatisfy { abs(self[$0]) < 0.001 }
    }

    mutating func reset() {
        for kind in PhotoAdjustKind.allCases {
            values[kind] = 0
        }
    }
}

// MARK: - Crop

enum CropAspect: String, CaseIterable, Identifiable {
    case original
    case free
    case square
    case ratio3x4
    case ratio4x3
    case ratio9x16
    case ratio16x9

    var id: String { rawValue }

    var title: String {
        switch self {
        case .original: return L10n.cropOriginal
        case .free: return L10n.cropFree
        case .square: return L10n.cropSquare
        case .ratio3x4: return "3:4"
        case .ratio4x3: return "4:3"
        case .ratio9x16: return "9:16"
        case .ratio16x9: return "16:9"
        }
    }

    /// width / height; nil = use image aspect.
    var aspectRatio: CGFloat? {
        switch self {
        case .original, .free: return nil
        case .square: return 1
        case .ratio3x4: return 3.0 / 4.0
        case .ratio4x3: return 4.0 / 3.0
        case .ratio9x16: return 9.0 / 16.0
        case .ratio16x9: return 16.0 / 9.0
        }
    }
}

struct PhotoCropState: Equatable {
    var aspect: CropAspect = .original
    /// 1 = fit; >1 zoom in (center crop).
    var zoom: CGFloat = 1
    /// Straighten in degrees, like Photos crop straighten.
    var straightenDegrees: Double = 0
    /// Normalized pan while cropping (-1...1), moves image under the crop frame.
    var offsetX: CGFloat = 0
    var offsetY: CGFloat = 0

    var isDefault: Bool {
        aspect == .original
            && abs(zoom - 1) < 0.001
            && abs(straightenDegrees) < 0.001
            && abs(offsetX) < 0.001
            && abs(offsetY) < 0.001
    }

    mutating func reset() {
        aspect = .original
        zoom = 1
        straightenDegrees = 0
        offsetX = 0
        offsetY = 0
    }
}

// MARK: - Full edit state

struct PhotoEditState: Equatable {
    var filterID: String = PhotoFilterPreset.all[0].id
    var adjustments = PhotoAdjustments()
    var crop = PhotoCropState()
    var quarterTurns: Int = 0
    var privacyStrokes: [PrivacyMaskStroke] = []

    var selectedFilter: PhotoFilterPreset {
        PhotoFilterPreset.all.first { $0.id == filterID } ?? PhotoFilterPreset.all[0]
    }
}

// MARK: - Renderer

/// Image/video edit pipeline. CPU/GPU work runs off the main actor; only
/// `AVAssetExportSession` configuration stays on `@MainActor`.
enum PhotoEditEngine {
    private static let maxRenderDimension: CGFloat = 4096
    private static let filterEngine = FilterEngine.shared

    /// Downscales source when needed so CIContext peak memory stays bounded.
    private static func boundedSource(_ source: UIImage) -> (image: UIImage, scale: CGFloat) {
        let maxSide = max(source.size.width, source.size.height)
        guard maxSide > maxRenderDimension else { return (source, 1) }
        let scale = maxRenderDimension / maxSide
        let newSize = CGSize(width: source.size.width * scale, height: source.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: newSize, format: format)
        let scaled = renderer.image { _ in
            source.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return (scaled, scale)
    }

    static func thumbnail(for preset: PhotoFilterPreset, source: CIImage, size: CGFloat = 56) -> UIImage? {
        filterEngine.thumbnail(for: preset, source: source, size: size)
    }

    static func buildFilterThumbnails(from source: CIImage, size: CGFloat = 56) -> [String: UIImage] {
        filterEngine.buildThumbnails(from: source, size: size)
    }

    static func render(source: UIImage, state: PhotoEditState, includeCrop: Bool = true) -> UIImage? {
        let (bounded, _) = boundedSource(source)
        guard var ciImage = CIImage(image: bounded) else { return nil }
        ciImage = ciImage.oriented(forExifOrientation: Int32(bounded.imageOrientation.exifOrientation))

        if state.quarterTurns % 4 != 0 {
            ciImage = rotateCIImage(ciImage, quarterTurns: state.quarterTurns)
        }

        if abs(state.crop.straightenDegrees) > 0.01 {
            let radians = CGFloat(state.crop.straightenDegrees * .pi / 180)
            ciImage = ciImage.transformed(by: CGAffineTransform(rotationAngle: radians))
        }

        if includeCrop, !state.crop.isDefault || state.crop.aspect != .original || abs(state.crop.offsetX) > 0.001 || abs(state.crop.offsetY) > 0.001 {
            ciImage = cropImage(ciImage, crop: state.crop)
        }

        ciImage = filterEngine.apply(filter: state.selectedFilter.filterName, to: ciImage)

        ciImage = applyAdjustments(ciImage, adjustments: state.adjustments)

        guard let cg = filterEngine.context.createCGImage(ciImage, from: ciImage.extent) else { return nil }
        var output = UIImage(cgImage: cg, scale: bounded.scale, orientation: .up)

        if !state.privacyStrokes.isEmpty {
            output = applyPrivacyMasks(to: output, strokes: state.privacyStrokes) ?? output
        }
        return output
    }

    static func applyPrivacyMasks(to image: UIImage, strokes: [PrivacyMaskStroke]) -> UIImage? {
        guard !strokes.isEmpty else { return image }
        guard var ciImage = CIImage(image: image) else { return image }
        let extent = ciImage.extent

        for stroke in strokes {
            let rect = CGRect(
                x: extent.minX + stroke.rect.minX * extent.width,
                y: extent.minY + stroke.rect.minY * extent.height,
                width: stroke.rect.width * extent.width,
                height: stroke.rect.height * extent.height
            ).integral
            guard rect.width > 2, rect.height > 2 else { continue }

            let patch = ciImage.cropped(to: rect)
            let masked: CIImage
            switch stroke.kind {
            case .mosaic:
                masked = patch
                    .clampedToExtent()
                    .applyingFilter("CIPixellate", parameters: [kCIInputScaleKey: 18])
                    .cropped(to: rect)
            case .blur:
                masked = patch
                    .clampedToExtent()
                    .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 14])
                    .cropped(to: rect)
            }

            guard let compositor = CIFilter(name: "CISourceOverCompositing") else { continue }
            compositor.setValue(masked, forKey: kCIInputImageKey)
            compositor.setValue(ciImage, forKey: kCIInputBackgroundImageKey)
            if let out = compositor.outputImage { ciImage = out }
        }

        guard let cg = filterEngine.context.createCGImage(ciImage, from: extent) else { return image }
        return UIImage(cgImage: cg, scale: image.scale, orientation: .up)
    }

    /// Export a trimmed / filtered / rotated video to a temp file. Uses a
    /// memory-friendly preset for 4K sources.
    static func exportEditedVideo(
        assetURL: URL,
        trimStart: TimeInterval,
        trimEnd: TimeInterval,
        filterID: String,
        rotationQuarterTurns: Int
    ) async throws -> URL {
        let asset = AVURLAsset(url: assetURL)
        let tracks = try await asset.load(.tracks)
        let videoTrack = tracks.first { $0.mediaType == .video }
        let naturalSize = try await videoTrack?.load(.naturalSize) ?? .zero
        let preset = max(naturalSize.width, naturalSize.height) > 1920
            ? AVAssetExportPreset1920x1080
            : AVAssetExportPresetHighestQuality

        return try await exportConfiguredVideo(
            asset: asset,
            preset: preset,
            trimStart: trimStart,
            trimEnd: trimEnd,
            filterID: filterID,
            rotationQuarterTurns: rotationQuarterTurns
        )
    }

    /// `AVAssetExportSession` is not `Sendable`; configure and export on the main actor.
    @MainActor
    private static func exportConfiguredVideo(
        asset: AVURLAsset,
        preset: String,
        trimStart: TimeInterval,
        trimEnd: TimeInterval,
        filterID: String,
        rotationQuarterTurns: Int
    ) async throws -> URL {
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: preset) else {
            throw PhotoEditExportError.exportSessionUnavailable
        }

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("edited_\(UUID().uuidString).mp4")
        try? FileManager.default.removeItem(at: outputURL)

        let start = CMTime(seconds: max(0, trimStart), preferredTimescale: 600)
        let end = CMTime(seconds: max(trimStart + 0.1, trimEnd), preferredTimescale: 600)
        exportSession.timeRange = CMTimeRange(start: start, end: end)
        exportSession.outputURL = outputURL
        exportSession.outputFileType = .mp4

        let turns = ((rotationQuarterTurns % 4) + 4) % 4
        let parameters = FilterParameters(filterID: filterID, rotationQuarterTurns: turns)
        if let composition = VideoFilterCompositor().videoComposition(for: asset, parameters: parameters) {
            exportSession.videoComposition = composition
        }

        do {
            try await AVAssetExportCompat.exportThrowing(exportSession)
        } catch AVAssetExportCompat.ExportFailure.cancelled {
            throw PhotoEditExportError.exportCancelled
        } catch {
            throw PhotoEditExportError.exportFailed
        }
        return outputURL
    }

    enum PhotoEditExportError: Error {
        case exportSessionUnavailable
        case exportFailed
        case exportCancelled
    }

    static func renderVideoFilter(source: CIImage, filterID: String) -> CIImage {
        filterEngine.apply(parameters: FilterParameters(filterID: filterID), to: source)
    }

    private static func rotateCIImage(_ image: CIImage, quarterTurns: Int) -> CIImage {
        let turns = ((quarterTurns % 4) + 4) % 4
        guard turns != 0 else { return image }
        let extent = image.extent
        let angle = CGFloat(turns) * .pi / 2
        let transform = CGAffineTransform(translationX: extent.midX, y: extent.midY)
            .rotated(by: angle)
            .translatedBy(x: -extent.midX, y: -extent.midY)
        var output = image.transformed(by: transform)
        output = output.transformed(by: CGAffineTransform(
            translationX: -output.extent.origin.x,
            y: -output.extent.origin.y
        ))
        return output
    }

    private static func cropImage(_ image: CIImage, crop: PhotoCropState) -> CIImage {
        let extent = image.extent
        guard extent.width > 1, extent.height > 1 else { return image }

        let imageAspect = extent.width / extent.height
        let targetAspect = crop.aspect.aspectRatio ?? imageAspect

        var cropWidth = extent.width
        var cropHeight = extent.height

        if crop.aspect != .original && crop.aspect != .free {
            if imageAspect > targetAspect {
                cropWidth = extent.height * targetAspect
            } else {
                cropHeight = extent.width / targetAspect
            }
        }

        let zoom = max(crop.zoom, 1)
        cropWidth /= zoom
        cropHeight /= zoom

        let maxOffsetX = max(0, (extent.width - cropWidth) / 2)
        let maxOffsetY = max(0, (extent.height - cropHeight) / 2)
        let x = extent.midX - cropWidth / 2 - crop.offsetX * maxOffsetX
        let y = extent.midY - cropHeight / 2 + crop.offsetY * maxOffsetY
        let rect = CGRect(x: x, y: y, width: cropWidth, height: cropHeight).integral
        return image.cropped(to: rect)
    }

    /// Flatten a PencilKit drawing onto a rendered photo.
    static func compositeMarkup(base: UIImage, drawing: PKDrawing, canvasSize: CGSize) -> UIImage? {
        guard !drawing.strokes.isEmpty, canvasSize.width > 0, canvasSize.height > 0 else { return base }

        let markupImage = drawing.image(from: CGRect(origin: .zero, size: canvasSize), scale: base.scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = base.scale
        let renderer = UIGraphicsImageRenderer(size: base.size, format: format)
        return renderer.image { _ in
            base.draw(in: CGRect(origin: .zero, size: base.size))
            let markupRect = aspectFitRect(imageSize: canvasSize, in: base.size)
            markupImage.draw(in: markupRect)
        }
    }

    private static func aspectFitRect(imageSize: CGSize, in containerSize: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else {
            return CGRect(origin: .zero, size: containerSize)
        }
        let scale = min(containerSize.width / imageSize.width, containerSize.height / imageSize.height)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let origin = CGPoint(
            x: (containerSize.width - size.width) / 2,
            y: (containerSize.height - size.height) / 2
        )
        return CGRect(origin: origin, size: size)
    }

    private static func applyAdjustments(_ image: CIImage, adjustments: PhotoAdjustments) -> CIImage {
        var output = image

        let exposure = adjustments[.exposure] * 1.5
        if abs(exposure) > 0.001, let f = CIFilter(name: "CIExposureAdjust") {
            f.setValue(output, forKey: kCIInputImageKey)
            f.setValue(exposure, forKey: kCIInputEVKey)
            if let out = f.outputImage { output = out }
        }

        let highlight = adjustments[.highlights] * 0.75
        let shadow = adjustments[.shadows] * 0.75
        if abs(highlight) > 0.001 || abs(shadow) > 0.001,
           let f = CIFilter(name: "CIHighlightShadowAdjust") {
            f.setValue(output, forKey: kCIInputImageKey)
            f.setValue(1 + highlight, forKey: "inputHighlightAmount")
            f.setValue(shadow, forKey: "inputShadowAmount")
            if let out = f.outputImage { output = out }
        }

        let brilliance = adjustments[.brilliance]
        if abs(brilliance) > 0.001, let f = CIFilter(name: "CIColorControls") {
            f.setValue(output, forKey: kCIInputImageKey)
            f.setValue(1 + brilliance * 0.25, forKey: kCIInputContrastKey)
            f.setValue(1 + brilliance * 0.15, forKey: kCIInputSaturationKey)
            if let out = f.outputImage { output = out }
        }

        let brightness = adjustments[.brightness] * 0.35
        let contrast = 1 + adjustments[.contrast] * 0.35
        let saturation = 1 + adjustments[.saturation] * 0.75
        if abs(brightness) > 0.001 || abs(contrast - 1) > 0.001 || abs(saturation - 1) > 0.001,
           let f = CIFilter(name: "CIColorControls") {
            f.setValue(output, forKey: kCIInputImageKey)
            f.setValue(brightness, forKey: kCIInputBrightnessKey)
            f.setValue(contrast, forKey: kCIInputContrastKey)
            f.setValue(saturation, forKey: kCIInputSaturationKey)
            if let out = f.outputImage { output = out }
        }

        let vibrance = adjustments[.vibrance] * 1.2
        if abs(vibrance) > 0.001, let f = CIFilter(name: "CIVibrance") {
            f.setValue(output, forKey: kCIInputImageKey)
            f.setValue(vibrance, forKey: "inputAmount")
            if let out = f.outputImage { output = out }
        }

        let warmth = adjustments[.warmth] * 2000
        let tint = adjustments[.tint] * 80
        if abs(warmth) > 1 || abs(tint) > 0.5, let f = CIFilter(name: "CITemperatureAndTint") {
            f.setValue(output, forKey: kCIInputImageKey)
            f.setValue(CIVector(x: 6500 + warmth, y: 0), forKey: "inputNeutral")
            f.setValue(CIVector(x: 6500, y: tint), forKey: "inputTargetNeutral")
            if let out = f.outputImage { output = out }
        }

        let blackPoint = adjustments[.blackPoint] * 0.08
        if abs(blackPoint) > 0.001, let f = CIFilter(name: "CIColorControls") {
            f.setValue(output, forKey: kCIInputImageKey)
            f.setValue(blackPoint, forKey: kCIInputBrightnessKey)
            if let out = f.outputImage { output = out }
        }

        return output
    }
}
