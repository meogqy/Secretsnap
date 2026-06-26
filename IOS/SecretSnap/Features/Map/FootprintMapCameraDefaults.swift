import CoreLocation
import MapKit

enum FootprintMapCameraDefaults {
    /// Nationwide fallback when no geo-tagged assets exist (China geometric center).
    static let chinaWideRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 34.3416, longitude: 108.9398),
        span: MKCoordinateSpan(latitudeDelta: 30.0, longitudeDelta: 30.0)
    )

    static let firstPhotoZoomSpan = MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)

    /// Prefer a cached device location when the user has already granted access; never prompts.
    static func initialRegion() -> MKCoordinateRegion {
        if let userRegion = roughAuthorizedUserRegion() {
            return userRegion
        }
        return chinaWideRegion
    }

    static func region(centering coordinate: CLLocationCoordinate2D, span: MKCoordinateSpan = firstPhotoZoomSpan) -> MKCoordinateRegion {
        MKCoordinateRegion(center: coordinate, span: span)
    }

    private static func roughAuthorizedUserRegion() -> MKCoordinateRegion? {
        let manager = CLLocationManager()
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            break
        default:
            return nil
        }
        guard let coordinate = manager.location?.coordinate,
              CLLocationCoordinate2DIsValid(coordinate),
              abs(coordinate.latitude) <= 90,
              abs(coordinate.longitude) <= 180 else {
            return nil
        }
        return MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 12.0, longitudeDelta: 12.0)
        )
    }
}
