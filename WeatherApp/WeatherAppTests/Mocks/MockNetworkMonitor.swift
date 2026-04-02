@testable import WeatherApp

final class MockNetworkMonitor: NetworkMonitorProtocol {
    var isConnected: Bool = true
}
