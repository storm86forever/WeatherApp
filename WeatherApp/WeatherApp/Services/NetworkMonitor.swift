import Network

final class NetworkMonitor: NetworkMonitorProtocol {

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.weather.networkmonitor")
    private var currentPath: NWPath?

    var isConnected: Bool {
        currentPath?.status == .satisfied
    }

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?.currentPath = path
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
