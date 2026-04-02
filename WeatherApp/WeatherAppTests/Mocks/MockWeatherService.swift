import Foundation
@testable import WeatherApp

final class MockWeatherService: WeatherServiceProtocol {
    var result: Result<ForecastResponse, Error> = .failure(WeatherError.invalidURL)

    func fetchForecast(lat: Double, lon: Double) async throws -> ForecastResponse {
        try result.get()
    }
}
