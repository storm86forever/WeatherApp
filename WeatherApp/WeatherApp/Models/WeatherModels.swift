import Foundation

// MARK: - Shared

struct WeatherLocation: Decodable, Sendable {
    let name: String
    let region: String
    let country: String
}

struct WeatherCondition: Decodable, Sendable {
    let text: String
    let icon: String
    let code: Int

    var iconURL: URL? {
        let urlString = icon.hasPrefix("//") ? "https:\(icon)" : icon
        let highRes = urlString.replacingOccurrences(of: "/64x64/", with: "/128x128/")
        return URL(string: highRes)
    }
}

// MARK: - Current Weather

struct CurrentWeather: Decodable, Sendable {
    let tempC: Double
    let feelslikeC: Double
    let humidity: Int
    let windKph: Double
    let condition: WeatherCondition

    enum CodingKeys: String, CodingKey {
        case tempC = "temp_c"
        case feelslikeC = "feelslike_c"
        case humidity
        case windKph = "wind_kph"
        case condition
    }
}

// MARK: - Forecast Response

struct ForecastResponse: Decodable, Sendable {
    let location: WeatherLocation
    let current: CurrentWeather
    let forecast: Forecast
}

struct Forecast: Decodable, Sendable {
    let forecastday: [ForecastDay]
}

struct ForecastDay: Decodable, Sendable {
    let date: String
    let day: DaySummary
    let hour: [HourWeather]
}

struct DaySummary: Decodable, Sendable {
    let maxtempC: Double
    let mintempC: Double
    let condition: WeatherCondition

    enum CodingKeys: String, CodingKey {
        case maxtempC = "maxtemp_c"
        case mintempC = "mintemp_c"
        case condition
    }
}

struct HourWeather: Decodable, Sendable {
    let time: String
    let tempC: Double
    let condition: WeatherCondition

    enum CodingKeys: String, CodingKey {
        case time
        case tempC = "temp_c"
        case condition
    }

    var hourString: String {
        let components = time.split(separator: " ")
        guard components.count == 2 else { return time }
        let timePart = components[1]
        let hourMinute = timePart.split(separator: ":")
        guard hourMinute.count >= 2 else { return String(timePart) }
        return "\(hourMinute[0]):00"
    }
}
