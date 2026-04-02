import Foundation

enum WeatherError: Error, LocalizedError {
    case invalidURL
    case noConnection
    case httpError(Int)
    case apiLimitExceeded
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL запроса"
        case .noConnection:
            return "Нет подключения к интернету"
        case .httpError(let code):
            return "Ошибка сервера: \(code)"
        case .apiLimitExceeded:
            return "Превышен лимит запросов. Попробуйте позже"
        case .decodingError:
            return "Ошибка обработки данных"
        }
    }
}

final class WeatherService: WeatherServiceProtocol {

    private let apiKey: String = {
        guard let key = Bundle.main.infoDictionary?["WeatherAPIKey"] as? String,
              !key.isEmpty, key != "YOUR_API_KEY_HERE" else {
            fatalError("WeatherAPIKey not configured. Copy Secrets.xcconfig.example to Secrets.xcconfig and set your API key.")
        }
        return key
    }()
    private let baseURL = "https://api.weatherapi.com/v1"
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchForecast(lat: Double, lon: Double) async throws -> ForecastResponse {
        let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(lat),\(lon)&days=3&lang=ru"
        guard let url = URL(string: urlString) else { throw WeatherError.invalidURL }

        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            if httpResponse.statusCode == 429 {
                throw WeatherError.apiLimitExceeded
            }
            throw WeatherError.httpError(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(ForecastResponse.self, from: data)
        } catch {
            throw WeatherError.decodingError(error)
        }
    }
}
