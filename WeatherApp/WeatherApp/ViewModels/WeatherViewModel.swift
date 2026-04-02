import Foundation
import CoreLocation

enum ViewState {
    case loading
    case loaded(WeatherData)
    case error(String)
}

struct WeatherData {
    let location: WeatherLocation
    let current: CurrentWeather
    let hourlyForecast: [HourWeather]
    let dailyForecast: [ForecastDay]
    /// Localized city name from reverse geocoding (device locale).
    let localizedCityName: String?
}

final class WeatherViewModel {

    var onStateChange: ((ViewState) -> Void)?

    private(set) var state: ViewState = .loading {
        didSet { onStateChange?(state) }
    }

    private let locationService = LocationService()
    private let weatherService = WeatherService()

    func loadWeather() {
        state = .loading

        locationService.requestLocation { [weak self] location in
            let lat = location?.coordinate.latitude ?? LocationService.defaultLatitude
            let lon = location?.coordinate.longitude ?? LocationService.defaultLongitude

            // Run API call and reverse geocoding in parallel
            var forecastResult: Result<ForecastResponse, WeatherError>?
            var cityName: String?
            let group = DispatchGroup()

            group.enter()
            self?.weatherService.fetchForecast(lat: lat, lon: lon) { result in
                forecastResult = result
                group.leave()
            }

            group.enter()
            if let location = location {
                self?.locationService.reverseGeocode(location) { name in
                    cityName = name
                    group.leave()
                }
            } else {
                group.leave()
            }

            group.notify(queue: .main) {
                guard let result = forecastResult else { return }
                switch result {
                case .success(let response):
                    let hourly = self?.buildHourlyForecast(from: response.forecast.forecastday) ?? []
                    let data = WeatherData(
                        location: response.location,
                        current: response.current,
                        hourlyForecast: hourly,
                        dailyForecast: response.forecast.forecastday,
                        localizedCityName: cityName
                    )
                    self?.state = .loaded(data)

                case .failure(let error):
                    self?.state = .error(error.localizedDescription)
                }
            }
        }
    }

    /// Builds hourly forecast: remaining hours today + all hours tomorrow.
    private func buildHourlyForecast(from days: [ForecastDay]) -> [HourWeather] {
        guard !days.isEmpty else { return [] }

        var result: [HourWeather] = []
        let calendar = Calendar.current
        let currentHour = calendar.component(.hour, from: Date())

        // Remaining hours today (from current hour onward)
        let today = days[0]
        let todayHours = today.hour.filter { hourWeather in
            let components = hourWeather.time.split(separator: " ")
            guard components.count == 2 else { return false }
            let hourPart = components[1].split(separator: ":")
            guard let hour = Int(hourPart[0]) else { return false }
            return hour >= currentHour
        }
        result.append(contentsOf: todayHours)

        // All hours tomorrow
        if days.count > 1 {
            result.append(contentsOf: days[1].hour)
        }

        return result
    }
}
