import Foundation

// MARK: - Shared

struct WeatherLocation: Decodable {
    let name: String
    let region: String
    let country: String
}

struct WeatherCondition: Decodable {
    let text: String
    let icon: String
    let code: Int

    /// Converts protocol-relative "//cdn..." URL to "https://cdn..." with @2x size.
    var iconURL: URL? {
        let urlString = icon.hasPrefix("//") ? "https:\(icon)" : icon
        let highRes = urlString.replacingOccurrences(of: "/64x64/", with: "/128x128/")
        return URL(string: highRes)
    }
}

// MARK: - Current Weather Response

struct CurrentWeatherResponse: Decodable {
    let location: WeatherLocation
    let current: CurrentWeather
}

struct CurrentWeather: Decodable {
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

struct ForecastResponse: Decodable {
    let location: WeatherLocation
    let current: CurrentWeather
    let forecast: Forecast
}

struct Forecast: Decodable {
    let forecastday: [ForecastDay]
}

struct ForecastDay: Decodable {
    let date: String
    let day: DaySummary
    let hour: [HourWeather]
}

struct DaySummary: Decodable {
    let maxtempC: Double
    let mintempC: Double
    let condition: WeatherCondition

    enum CodingKeys: String, CodingKey {
        case maxtempC = "maxtemp_c"
        case mintempC = "mintemp_c"
        case condition
    }
}

struct HourWeather: Decodable {
    let time: String
    let tempC: Double
    let condition: WeatherCondition

    enum CodingKeys: String, CodingKey {
        case time
        case tempC = "temp_c"
        case condition
    }

    /// Extracts hour string like "14:00" from "2026-04-02 14:00".
    var hourString: String {
        let components = time.split(separator: " ")
        guard components.count == 2 else { return time }
        let timePart = components[1]
        let hourMinute = timePart.split(separator: ":")
        guard hourMinute.count >= 2 else { return String(timePart) }
        return "\(hourMinute[0]):00"
    }
}
