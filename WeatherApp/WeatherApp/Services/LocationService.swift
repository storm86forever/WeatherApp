import CoreLocation

final class LocationService: NSObject {

    /// Moscow coordinates as fallback.
    static let defaultLatitude: Double = 55.7558
    static let defaultLongitude: Double = 37.6173

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var completion: ((Double, Double, String?) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    /// Requests location. Calls completion with coordinates and optional localized city name.
    func requestLocation(completion: @escaping (Double, Double, String?) -> Void) {
        self.completion = completion

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            completion(Self.defaultLatitude, Self.defaultLongitude, nil)
            self.completion = nil
        }
    }
}

extension LocationService: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else {
            completion?(Self.defaultLatitude, Self.defaultLongitude, nil)
            return
        }
        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            let cityName = placemarks?.first?.locality
            self?.completion?(lat, lon, cityName)
            self?.completion = nil
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        completion?(Self.defaultLatitude, Self.defaultLongitude, nil)
        completion = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            completion?(Self.defaultLatitude, Self.defaultLongitude, nil)
            completion = nil
        default:
            break
        }
    }
}
