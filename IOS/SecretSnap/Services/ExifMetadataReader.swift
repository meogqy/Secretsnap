import CoreLocation
import Foundation
import ImageIO
import AVFoundation

struct PhotoExifMetadata {
    var capturedAt: TimeInterval?
    var latitude: Double?
    var longitude: Double?
    var pixelWidth: Int?
    var pixelHeight: Int?
    var cameraMake: String?
    var cameraModel: String?
}

enum ExifMetadataReader {
    static func read(from data: Data, type: PhotoType) async -> PhotoExifMetadata {
        if type.isVideo {
            return await readVideo(from: data)
        }
        if type.isImage {
            return readImage(from: data)
        }
        return PhotoExifMetadata()
    }

    /// Synchronous image-only read for callers that already know the payload is not video.
    static func readImageMetadata(from data: Data) -> PhotoExifMetadata {
        readImage(from: data)
    }

    private static func readImage(from data: Data) -> PhotoExifMetadata {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else {
            return PhotoExifMetadata()
        }

        var meta = PhotoExifMetadata()
        if let width = properties[kCGImagePropertyPixelWidth] as? Int {
            meta.pixelWidth = width
        } else if let width = properties[kCGImagePropertyPixelWidth] as? Double {
            meta.pixelWidth = Int(width)
        }
        if let height = properties[kCGImagePropertyPixelHeight] as? Int {
            meta.pixelHeight = height
        } else if let height = properties[kCGImagePropertyPixelHeight] as? Double {
            meta.pixelHeight = Int(height)
        }

        if let tiff = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any] {
            meta.cameraMake = tiff[kCGImagePropertyTIFFMake] as? String
            meta.cameraModel = tiff[kCGImagePropertyTIFFModel] as? String
        }

        if let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any],
           let dateString = exif[kCGImagePropertyExifDateTimeOriginal] as? String
            ?? exif[kCGImagePropertyExifDateTimeDigitized] as? String {
            meta.capturedAt = parseExifDate(dateString)
        }

        if let gps = properties[kCGImagePropertyGPSDictionary] as? [CFString: Any] {
            meta.latitude = gpsCoordinate(from: gps, key: kCGImagePropertyGPSLatitude, refKey: kCGImagePropertyGPSLatitudeRef)
            meta.longitude = gpsCoordinate(from: gps, key: kCGImagePropertyGPSLongitude, refKey: kCGImagePropertyGPSLongitudeRef)
            if meta.capturedAt == nil {
                meta.capturedAt = gpsTimestamp(from: gps)
            }
        }

        return meta
    }

    private static func readVideo(from data: Data) async -> PhotoExifMetadata {
        let temp = FileManager.default.temporaryDirectory
            .appendingPathComponent("exif_\(UUID().uuidString).mp4")
        defer { try? FileManager.default.removeItem(at: temp) }
        do {
            try data.write(to: temp)
            let asset = AVURLAsset(url: temp)
            var meta = PhotoExifMetadata()
            let tracks = try await asset.loadTracks(withMediaType: .video)
            if let track = tracks.first {
                let naturalSize = try await track.load(.naturalSize)
                let preferredTransform = try await track.load(.preferredTransform)
                let size = naturalSize.applying(preferredTransform)
                meta.pixelWidth = Int(abs(size.width))
                meta.pixelHeight = Int(abs(size.height))
            }
            if let creationItem = try await asset.load(.creationDate),
               let creation = try await creationItem.load(.dateValue) {
                meta.capturedAt = creation.timeIntervalSince1970 * 1000
            }
            let metadata = try await asset.load(.metadata)
            if metadata.first(where: { $0.identifier?.rawValue.contains("location") == true }) != nil {
                // AVMetadata leaves location sparse; GPS in QuickTime is uncommon for imports.
            }
            return meta
        } catch {
            return PhotoExifMetadata()
        }
    }

    private static func gpsTimestamp(from gps: [CFString: Any]) -> TimeInterval? {
        let dateStamp = gps[kCGImagePropertyGPSDateStamp] as? String
        let timeStamp = gps[kCGImagePropertyGPSTimeStamp] as? String
        if let dateStamp, let timeStamp {
            return parseExifDate("\(dateStamp) \(timeStamp)")
        }
        if let dateStamp {
            return parseExifDate("\(dateStamp) 00:00:00")
        }
        return nil
    }

    private static func gpsCoordinate(from gps: [CFString: Any], key: CFString, refKey: CFString) -> Double? {
        guard let value = gps[key] else { return nil }
        let ref = (gps[refKey] as? String)?.uppercased()
        var coordinate: Double?
        if let number = value as? Double {
            coordinate = number
        } else if let numbers = value as? [Double], numbers.count >= 3 {
            coordinate = numbers[0] + numbers[1] / 60 + numbers[2] / 3600
        }
        guard var coord = coordinate else { return nil }
        if ref == "S" || ref == "W" { coord = -coord }
        return coord
    }

    private static func parseExifDate(_ string: String) -> TimeInterval? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        guard let date = formatter.date(from: string) else { return nil }
        return date.timeIntervalSince1970 * 1000
    }

    static func apply(_ meta: PhotoExifMetadata, to photo: PhotoItem) {
        if let capturedAt = meta.capturedAt { photo.capturedAt = capturedAt }
        if let latitude = meta.latitude { photo.captureLatitude = latitude }
        if let longitude = meta.longitude { photo.captureLongitude = longitude }
        if let pixelWidth = meta.pixelWidth { photo.pixelWidth = pixelWidth }
        if let pixelHeight = meta.pixelHeight { photo.pixelHeight = pixelHeight }
        if let cameraMake = meta.cameraMake { photo.cameraMake = cameraMake }
        if let cameraModel = meta.cameraModel { photo.cameraModel = cameraModel }
    }
}

// MARK: - GPS injection for in-app camera captures

enum ExifMetadataWriter {
    /// Embeds GPS + capture timestamp into JPEG bytes without re-encoding pixels.
    static func jpegDataByAddingGPS(to jpegData: Data, location: CLLocation) -> Data? {
        guard let source = CGImageSourceCreateWithData(jpegData as CFData, nil),
              let uti = CGImageSourceGetType(source) else {
            return nil
        }

        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, uti, 1, nil) else {
            return nil
        }

        var properties = (CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]) ?? [:]
        var gps = (properties[kCGImagePropertyGPSDictionary] as? [CFString: Any]) ?? [:]
        if gps[kCGImagePropertyGPSLatitude] == nil {
            for (key, value) in gpsMetadataDictionary(for: location) {
                gps[key] = value
            }
            properties[kCGImagePropertyGPSDictionary] = gps
        }

        let exifDate = formatExifDate(location.timestamp)
        var exif = (properties[kCGImagePropertyExifDictionary] as? [CFString: Any]) ?? [:]
        if exif[kCGImagePropertyExifDateTimeOriginal] == nil {
            exif[kCGImagePropertyExifDateTimeOriginal] = exifDate
        }
        if exif[kCGImagePropertyExifDateTimeDigitized] == nil {
            exif[kCGImagePropertyExifDateTimeDigitized] = exifDate
        }
        properties[kCGImagePropertyExifDictionary] = exif

        CGImageDestinationAddImageFromSource(destination, source, 0, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }

    static func enrichJPEGDataIfNeeded(_ jpegData: Data, location: CLLocation?) -> Data {
        guard let location else { return jpegData }
        return jpegDataByAddingGPS(to: jpegData, location: location) ?? jpegData
    }

    private static func gpsMetadataDictionary(for location: CLLocation) -> [CFString: Any] {
        let coordinate = location.coordinate
        let latitude = abs(coordinate.latitude)
        let longitude = abs(coordinate.longitude)

        var gps: [CFString: Any] = [
            kCGImagePropertyGPSLatitude: latitude,
            kCGImagePropertyGPSLatitudeRef: coordinate.latitude >= 0 ? "N" : "S",
            kCGImagePropertyGPSLongitude: longitude,
            kCGImagePropertyGPSLongitudeRef: coordinate.longitude >= 0 ? "E" : "W",
            kCGImagePropertyGPSVersion: [1, 2, 0, 0],
        ]

        let utc = TimeZone(secondsFromGMT: 0) ?? .gmt
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = utc
        dateFormatter.dateFormat = "yyyy:MM:dd"
        gps[kCGImagePropertyGPSDateStamp] = dateFormatter.string(from: location.timestamp)
        dateFormatter.dateFormat = "HH:mm:ss"
        gps[kCGImagePropertyGPSTimeStamp] = dateFormatter.string(from: location.timestamp)

        if location.altitude != 0 {
            gps[kCGImagePropertyGPSAltitude] = abs(location.altitude)
            gps[kCGImagePropertyGPSAltitudeRef] = location.altitude < 0 ? 1 : 0
        }

        return gps
    }

    private static func formatExifDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        return formatter.string(from: date)
    }
}
