@testable import WeatherApp

final class MockAnalyticsService: AnalyticsServiceProtocol {
    var trackedEvents: [AnalyticsEvent] = []

    func track(event: AnalyticsEvent) {
        trackedEvents.append(event)
    }
}
