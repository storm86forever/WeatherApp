import CoreLocation
@testable import WeatherApp

final class MockLocationService: LocationServiceProtocol {
    static let moscowLatitude: Double = 55.7558
    static let moscowLongitude: Double = 37.6173

    var locationToReturn: CLLocation?
    var cityNameToReturn: String?

    func requestLocation() async -> CLLocation? {
        locationToReturn
    }

    func reverseGeocode(_ location: CLLocation) async -> String? {
        cityNameToReturn
    }
}
