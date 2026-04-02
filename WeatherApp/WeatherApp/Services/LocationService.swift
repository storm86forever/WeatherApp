import CoreLocation

final class LocationService: NSObject, CLLocationManagerDelegate, LocationServiceProtocol {

    static let moscowLatitude: Double = 55.7558
    static let moscowLongitude: Double = 37.6173

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?
    private var hasResumed = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestLocation() async -> CLLocation? {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            self.hasResumed = false

            switch manager.authorizationStatus {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .authorizedWhenInUse, .authorizedAlways:
                manager.requestLocation()
            default:
                resumeContinuation(returning: nil)
            }
        }
    }

    func reverseGeocode(_ location: CLLocation) async -> String? {
        try? await CLGeocoder().reverseGeocodeLocation(location).first?.locality
    }

    // MARK: - Private

    private func resumeContinuation(returning value: CLLocation?) {
        guard !hasResumed else { return }
        hasResumed = true
        continuation?.resume(returning: value)
        continuation = nil
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        resumeContinuation(returning: locations.first)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        resumeContinuation(returning: nil)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            resumeContinuation(returning: nil)
        default:
            break
        }
    }
}
