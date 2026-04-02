import Foundation

protocol WeatherServiceProtocol {
    func fetchForecast(lat: Double, lon: Double) async throws -> ForecastResponse
}
