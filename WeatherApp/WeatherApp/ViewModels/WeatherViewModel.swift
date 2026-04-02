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
    let localizedCityName: String?
}

@MainActor
final class WeatherViewModel {

    var onStateChange: ((ViewState) -> Void)?

    private(set) var state: ViewState = .loading {
        didSet { onStateChange?(state) }
    }

    private let locationService: LocationServiceProtocol
    private let weatherService: WeatherServiceProtocol
    private let networkMonitor: NetworkMonitorProtocol
    private let analyticsService: AnalyticsServiceProtocol

    init(weatherService: WeatherServiceProtocol = WeatherService(),
         locationService: LocationServiceProtocol = LocationService(),
         networkMonitor: NetworkMonitorProtocol = NetworkMonitor(),
         analyticsService: AnalyticsServiceProtocol = ConsoleAnalyticsService()) {
        self.weatherService = weatherService
        self.locationService = locationService
        self.networkMonitor = networkMonitor
        self.analyticsService = analyticsService
    }

    func loadWeather() {
        state = .loading

        Task {
            guard networkMonitor.isConnected else {
                let errorMessage = WeatherError.noConnection.localizedDescription
                analyticsService.track(event: .weatherFailed(error: errorMessage))
                state = .error(errorMessage)
                return
            }

            do {
                let location = await locationService.requestLocation()
                if location != nil {
                    analyticsService.track(event: .locationPermissionGranted)
                } else {
                    analyticsService.track(event: .locationPermissionDenied)
                }
                let lat = location?.coordinate.latitude ?? LocationService.moscowLatitude
                let lon = location?.coordinate.longitude ?? LocationService.moscowLongitude

                // Run API call and reverse geocoding in parallel
                async let forecast = weatherService.fetchForecast(lat: lat, lon: lon)
                async let cityName = resolveCity(from: location)

                let response = try await forecast
                let city = await cityName
                let hourly = buildHourlyForecast(from: response.forecast.forecastday)

                analyticsService.track(event: .weatherLoaded(city: response.location.name))
                state = .loaded(WeatherData(
                    location: response.location,
                    current: response.current,
                    hourlyForecast: hourly,
                    dailyForecast: response.forecast.forecastday,
                    localizedCityName: city
                ))
            } catch {
                analyticsService.track(event: .weatherFailed(error: error.localizedDescription))
                state = .error(error.localizedDescription)
            }
        }
    }

    func retryLoadWeather() {
        analyticsService.track(event: .retryTapped)
        loadWeather()
    }

    private nonisolated func resolveCity(from location: CLLocation?) async -> String? {
        guard let location else { return nil }
        return await locationService.reverseGeocode(location)
    }

    private func buildHourlyForecast(from days: [ForecastDay]) -> [HourWeather] {
        guard !days.isEmpty else { return [] }

        let currentHour = Calendar.current.component(.hour, from: Date())

        var result = days[0].hour.filter { hourWeather in
            let components = hourWeather.time.split(separator: " ")
            guard components.count == 2 else { return false }
            let hourPart = components[1].split(separator: ":")
            guard let hour = Int(hourPart[0]) else { return false }
            return hour >= currentHour
        }

        if days.count > 1 {
            result.append(contentsOf: days[1].hour)
        }

        return result
    }
}
