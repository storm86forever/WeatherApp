import CoreLocation

protocol LocationServiceProtocol {
    static var moscowLatitude: Double { get }
    static var moscowLongitude: Double { get }
    func requestLocation() async -> CLLocation?
    func reverseGeocode(_ location: CLLocation) async -> String?
}
