import Foundation

enum AnalyticsEvent {
    case weatherLoaded(city: String)
    case weatherFailed(error: String)
    case retryTapped
    case locationPermissionGranted
    case locationPermissionDenied
}

protocol AnalyticsServiceProtocol {
    func track(event: AnalyticsEvent)
}
