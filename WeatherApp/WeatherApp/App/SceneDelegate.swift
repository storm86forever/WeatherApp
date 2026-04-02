import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let weatherService = WeatherService()
        let locationService = LocationService()
        let networkMonitor = NetworkMonitor()
        let analyticsService = ConsoleAnalyticsService()
        let viewModel = WeatherViewModel(
            weatherService: weatherService,
            locationService: locationService,
            networkMonitor: networkMonitor,
            analyticsService: analyticsService
        )
        let weatherVC = WeatherViewController(viewModel: viewModel)

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = weatherVC
        window.makeKeyAndVisible()
        self.window = window
    }
}
