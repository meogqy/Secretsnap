import AVFoundation
import CoreMotion
import ImageIO
import LocalAuthentication
import SwiftUI
import UniformTypeIdentifiers
import UIKit

/// Hardware / OS capability checks shared across features.
/// Centralizes fallbacks so new iPhone models behave consistently.
enum DeviceCapabilities {
    // MARK: - Camera

    @MainActor
    static var isRearCameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    static var isFrontCameraAvailable: Bool {
        frontCameraDevice() != nil
    }

    static func frontCameraDevice() -> AVCaptureDevice? {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return nil }
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) {
            return device
        }
        return AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera, .builtInTrueDepthCamera],
            mediaType: .video,
            position: .front
        ).devices.first
    }

    // MARK: - Motion
    // Uses CMMotionManager device motion (gravity) for Emergency Lock only — not
    // CMPedometer / CMMotionActivity. No NSMotionUsageDescription required.
    // Console warnings about com.apple.CoreMotion.plist are benign; see
    // docs/KNOWN_CONSOLE_LOGS.md.

    static var isDeviceMotionAvailable: Bool {
        CMMotionManager().isDeviceMotionAvailable
    }

    // MARK: - Biometrics

    static var biometryType: LABiometryType {
        let context = LAContext()
        var error: NSError?
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        return context.biometryType
    }

    static var biometricSymbolName: String {
        switch biometryType {
        case .touchID: return "touchid"
        case .faceID: return "faceid"
        case .opticID: return "opticid"
        default: return "lock.fill"
        }
    }

    static var biometricUnlockTitle: String {
        switch biometryType {
        case .touchID: return L10n.biometricUnlockTouchID
        case .faceID: return L10n.biometricUnlockFaceID
        case .opticID: return L10n.biometricUnlockOpticID
        default: return L10n.biometricUnlock
        }
    }

    static var biometricSettingTitle: String {
        switch biometryType {
        case .touchID: return L10n.biometricSettingTouchID
        case .faceID: return L10n.biometricSettingFaceID
        case .opticID: return L10n.biometricSettingOpticID
        default: return L10n.biometricUnlockSetting
        }
    }

    // MARK: - Layout

    /// Adaptive grid for photo thumbnails — scales from iPhone SE to Pro Max / iPad.
    static func photoGridColumns(minimumWidth: CGFloat = 110, spacing: CGFloat = 2) -> [GridItem] {
        [GridItem(.adaptive(minimum: minimumWidth), spacing: spacing)]
    }

    /// Apple-Photos-style 1:1 photo grid.
    ///
    /// Returns a `[GridItem]` array whose columns are explicitly locked to a
    /// *count* derived from the actual screen width, so every cell is
    /// mathematically square, with a 2pt gutter between cells. The column
    /// count is the same one Apple Photos ships with on iOS 17 — which is
    /// the *safe* baseline that all iOS apps inherit for free:
    ///
    ///   * iPhone SE / 8 (375pt)        → 3 columns × ~123pt
    ///   * iPhone 14 / 15 / 15 Plus /   → 3 columns × ~128-141pt
    ///     16 Pro Max / 17 Pro Max
    ///   * iPad mini (744pt)            → 5 columns
    ///   * iPad 11"  (820pt)            → 6 columns
    ///   * iPad 13"  (1024pt)           → 7 columns
    ///
    /// iOS 18 quietly moved the largest iPhones (Plus / Pro Max) to 4
    /// columns in the system Photos app, but other first-party apps (Files,
    /// Notes) still use 3 across the entire iPhone lineup. 3 columns is the
    /// safer cross-device choice: every thumbnail is big enough to read at
    /// arm's length, the layout never changes between SE and Pro Max, and
    /// there is no "staircase" mid-scroll on devices that hover near the
    /// 4-column threshold (430-460pt).
    ///
    /// The column count is computed from the live `UIScreen.main.bounds.width`
    /// so it adapts correctly across simulators (which report the actual
    /// device's logical width) and physical devices.
    @MainActor
    static func photosAppStyleGrid(
        targetColumns: Int? = nil,
        minColumnWidth: CGFloat = 105,
        spacing: CGFloat = 2
    ) -> [GridItem] {
        let columns: Int
        if let targetColumns {
            columns = targetColumns
        } else {
            #if os(iOS) && !targetEnvironment(macCatalyst)
            let idiom = UIDevice.current.userInterfaceIdiom
            if idiom == .pad {
                // iPad scales by screen width using the same ≥120pt
                // min-cell rule Photos.app itself uses.
                let screenWidth = UIScreen.main.bounds.width
                let target = max(4, Int((screenWidth + spacing) / (minColumnWidth + spacing)))
                columns = min(target, 8)
            } else {
                // All iPhones — every model, every screen size — get 3
                // columns. This is the conservative choice that keeps
                // thumbnails legible and avoids mid-scroll reflow.
                columns = 3
            }
            #else
            columns = 0
            #endif
        }
        if columns > 0 {
            return Array(
                repeating: GridItem(.flexible(), spacing: spacing),
                count: columns
            )
        }
        return [GridItem(.adaptive(minimum: minColumnWidth), spacing: spacing)]
    }

    static func albumListColumns(minimumWidth: CGFloat = 160, spacing: CGFloat = 12) -> [GridItem] {
        [GridItem(.adaptive(minimum: minimumWidth), spacing: spacing)]
    }

    // MARK: - Images (memory-safe downsample)

    /// Decode a thumbnail without loading full-resolution pixels into memory.
    /// Important on 48MP / ProRAW devices (iPhone 14 Pro and later).
    static func downsampledImage(from data: Data, maxPixelSize: Int = 300) -> UIImage? {
        guard !data.isEmpty,
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetCount(source) > 0 else {
            return nil
        }
        if let typeID = CGImageSourceGetType(source) as String?,
           let utType = UTType(typeID),
           !utType.conforms(to: .image) {
            return nil
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: max(1, maxPixelSize),
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    /// Encode a `UIImage` as JPEG via an opaque RGB bitmap. Thumbnails decoded
    /// with `CGImageSourceCreateThumbnailAtIndex` often carry a premultiplied-
    /// last alpha tag even when pixels are fully opaque; feeding that straight
    /// into `jpegData` triggers ImageIO `writeImageAtIndex` warnings and wastes
    /// memory on decode.
    static func jpegData(from image: UIImage, compressionQuality: CGFloat) -> Data? {
        guard let cgImage = image.cgImage else {
            return image.jpegData(compressionQuality: compressionQuality)
        }
        let width = cgImage.width
        let height = cgImage.height
        guard width > 0, height > 0 else { return nil }

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else {
            return image.jpegData(compressionQuality: compressionQuality)
        }

        context.interpolationQuality = .high
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let opaqueImage = context.makeImage() else {
            return image.jpegData(compressionQuality: compressionQuality)
        }
        return UIImage(cgImage: opaqueImage).jpegData(compressionQuality: compressionQuality)
    }

    /// Viewer display downsample — keeps swiping large libraries stable on all iPhones.
    static func viewerDisplayImage(from data: Data, maxPixelSize: Int = 4096) -> UIImage? {
        downsampledImage(from: data, maxPixelSize: maxPixelSize)
    }
}

extension PhotoItem {
    /// Correct temp-file extension for AVPlayer (`.mov` vs `.mp4`, etc.).
    var playbackFileExtension: String {
        let ext = (fileName as NSString).pathExtension.lowercased()
        if !ext.isEmpty { return ext }
        switch type {
        case .mov: return "mov"
        case .mp4, .mpeg: return "mp4"
        case .webm: return "webm"
        case .mkv: return "mkv"
        default: return "mp4"
        }
    }
}

/// iOS 17-safe AVAssetExportSession wrapper (iOS 18 introduced async `export()`).
/// Session configuration and status reads are confined to the main actor.
@MainActor
enum AVAssetExportCompat {
    enum ExportFailure: Error {
        case failed(underlying: Error?)
        case cancelled
    }

    static func exportThrowing(_ session: AVAssetExportSession) async throws {
        if #available(iOS 18.0, *) {
            await session.export()
            try resolveTerminalState(status: session.status, error: session.error)
            return
        }

        await waitForExportCompletion(session)
        try resolveTerminalState(status: session.status, error: session.error)
    }

    static func export(_ session: AVAssetExportSession) async -> Error? {
        if #available(iOS 18.0, *) {
            await session.export()
            return session.error
        }

        await waitForExportCompletion(session)
        return session.error
    }

    /// Waits for `exportAsynchronously` without capturing the non-Sendable
    /// session inside its `@Sendable` completion handler. Status is read on the
    /// main actor after the continuation resumes.
    private static func waitForExportCompletion(_ session: AVAssetExportSession) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            session.exportAsynchronously {
                continuation.resume()
            }
        }
    }

    private static func resolveTerminalState(status: AVAssetExportSession.Status, error: Error?) throws {
        switch status {
        case .completed:
            return
        case .failed:
            throw ExportFailure.failed(underlying: error)
        case .cancelled:
            throw ExportFailure.cancelled
        default:
            throw ExportFailure.failed(underlying: error)
        }
    }
}
