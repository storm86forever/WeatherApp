import CoreLocation

final class LocationService: NSObject {

    /// Moscow coordinates as fallback.
    static let defaultLatitude: Double = 55.7558
    static let defaultLongitude: Double = 37.6173

    private let manager = CLLocationManager()
    private var completion: ((Double, Double) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Requests location. Calls completion with coordinates (user's or Moscow fallback).
    func requestLocation(completion: @escaping (Double, Double) -> Void) {
        self.completion = completion

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            completion(Self.defaultLatitude, Self.defaultLongitude)
            self.completion = nil
        }
    }
}

extension LocationService: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else {
            completion?(Self.defaultLatitude, Self.defaultLongitude)
            return
        }
        completion?(location.coordinate.latitude, location.coordinate.longitude)
        completion = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        completion?(Self.defaultLatitude, Self.defaultLongitude)
        completion = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            completion?(Self.defaultLatitude, Self.defaultLongitude)
            completion = nil
        default:
            break
        }
    }
}
