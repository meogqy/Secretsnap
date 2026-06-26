import Foundation
import MapKit

// MARK: - Lightweight location record (Sendable for background clustering)

struct FootprintLocationRecord: Sendable, Equatable {
    let uuid: String
    let latitude: Double
    let longitude: Double
    let capturedAt: TimeInterval?

    init(photo: PhotoItem) {
        uuid = photo.uuid
        latitude = photo.captureLatitude ?? 0
        longitude = photo.captureLongitude ?? 0
        capturedAt = photo.capturedAt
    }

    init(snapshot: PhotoItemSnapshot) {
        uuid = snapshot.uuid
        latitude = snapshot.captureLatitude ?? 0
        longitude = snapshot.captureLongitude ?? 0
        capturedAt = snapshot.capturedAt
    }
}

struct FootprintRegion: Hashable, Sendable {
    var minLatitude: Double
    var maxLatitude: Double
    var minLongitude: Double
    var maxLongitude: Double

    var center: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: (minLatitude + maxLatitude) / 2,
            longitude: (minLongitude + maxLongitude) / 2
        )
    }

    var coordinateSpan: MKCoordinateSpan {
        let latDelta = max(0.002, (maxLatitude - minLatitude) * 1.35)
        let lonDelta = max(0.002, (maxLongitude - minLongitude) * 1.35)
        return MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
    }

    func contains(latitude: Double, longitude: Double) -> Bool {
        latitude >= minLatitude && latitude <= maxLatitude
            && longitude >= minLongitude && longitude <= maxLongitude
    }
}

struct FootprintCluster: Identifiable, Hashable, Sendable {
    let id: String
    let region: FootprintRegion
    let photoUUIDs: [String]
    let latestPhotoUUID: String
    let count: Int

    var coordinate: CLLocationCoordinate2D { region.center }
}

// MARK: - Offline grid clustering (no network)

enum FootprintClusterEngine {
    /// Extract geo-tagged records from vault photo snapshots (Sendable-safe).
    static func records(from photos: [PhotoItemSnapshot]) -> [FootprintLocationRecord] {
        photos.compactMap { photo in
            guard let lat = photo.captureLatitude,
                  let lon = photo.captureLongitude,
                  lat.isFinite, lon.isFinite,
                  abs(lat) <= 90, abs(lon) <= 180 else {
                return nil
            }
            return FootprintLocationRecord(snapshot: photo)
        }
    }

    /// Legacy path for call sites still holding live `PhotoItem` models on the main actor.
    static func records(from photos: [PhotoItem]) -> [FootprintLocationRecord] {
        records(from: photos.map(PhotoItemSnapshot.init(from:)))
    }

    /// Grid cell size scales with visible map latitude span (degrees).
    static func cellSizeDegrees(for latitudeSpan: Double) -> Double {
        switch latitudeSpan {
        case 40...: return 2.0
        case 15..<40: return 1.0
        case 5..<15: return 0.35
        case 1.5..<5: return 0.12
        case 0.4..<1.5: return 0.04
        case 0.12..<0.4: return 0.012
        default: return 0.004
        }
    }

    static func cluster(
        records: [FootprintLocationRecord],
        latitudeSpan: Double
    ) -> [FootprintCluster] {
        guard !records.isEmpty else { return [] }
        let cellSize = cellSizeDegrees(for: latitudeSpan)

        var buckets: [String: [FootprintLocationRecord]] = [:]
        buckets.reserveCapacity(min(records.count, 512))

        for record in records {
            let key = gridKey(
                latitude: record.latitude,
                longitude: record.longitude,
                cellSize: cellSize
            )
            buckets[key, default: []].append(record)
        }

        return buckets.map { key, items in
            let sorted = items.sorted {
                ($0.capturedAt ?? 0) > ($1.capturedAt ?? 0)
            }
            let lats = items.map(\.latitude)
            let lons = items.map(\.longitude)
            let region = FootprintRegion(
                minLatitude: lats.min() ?? 0,
                maxLatitude: lats.max() ?? 0,
                minLongitude: lons.min() ?? 0,
                maxLongitude: lons.max() ?? 0
            )
            return FootprintCluster(
                id: key,
                region: region,
                photoUUIDs: sorted.map(\.uuid),
                latestPhotoUUID: sorted[0].uuid,
                count: items.count
            )
        }
        .sorted { $0.count > $1.count }
    }

    static func regionFitting(records: [FootprintLocationRecord]) -> MKCoordinateRegion? {
        guard !records.isEmpty else { return nil }
        let lats = records.map(\.latitude)
        let lons = records.map(\.longitude)
        let minLat = lats.min() ?? 0
        let maxLat = lats.max() ?? 0
        let minLon = lons.min() ?? 0
        let maxLon = lons.max() ?? 0
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )
        let latDelta = max(0.08, (maxLat - minLat) * 1.6)
        let lonDelta = max(0.08, (maxLon - minLon) * 1.6)
        return MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
        )
    }

    /// True when the map is zoomed tightly enough to drill into a grid.
    static func isFullyZoomed(latitudeSpan: Double, cluster: FootprintCluster) -> Bool {
        if cluster.count == 1 { return true }
        let clusterLatSpan = max(0.0001, cluster.region.maxLatitude - cluster.region.minLatitude)
        return latitudeSpan <= max(0.025, clusterLatSpan * 2.5)
    }

    private static func gridKey(latitude: Double, longitude: Double, cellSize: Double) -> String {
        let latCell = Int(floor(latitude / cellSize))
        let lonCell = Int(floor(longitude / cellSize))
        return "\(latCell)_\(lonCell)_\(cellSize)"
    }
}

// MARK: - SwiftData fetch helper

enum FootprintLocationStore {
    /// Predicate-friendly fetch for geo-tagged vault items.
    static func geoTaggedPhotos(from photos: [PhotoItem]) -> [PhotoItem] {
        photos.filter { $0.captureLatitude != nil && $0.captureLongitude != nil }
    }
}
