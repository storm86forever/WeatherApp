import os.log

final class ConsoleAnalyticsService: AnalyticsServiceProtocol {

    private let logger = Logger(subsystem: "com.weather.WeatherApp", category: "Analytics")

    func track(event: AnalyticsEvent) {
        switch event {
        case .weatherLoaded(let city):
            logger.info("Weather loaded for city: \(city)")
        case .weatherFailed(let error):
            logger.error("Weather load failed: \(error)")
        case .retryTapped:
            logger.info("Retry button tapped")
        case .locationPermissionGranted:
            logger.info("Location permission granted")
        case .locationPermissionDenied:
            logger.info("Location permission denied")
        }
    }
}
