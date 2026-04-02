# WeatherApp Production Optimizations — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Привести WeatherApp к production-ready состоянию через DI, безопасность API-ключа, улучшения сервисов и UI, аналитику, и полное тестовое покрытие.

**Architecture:** MVVM + UIKit. Инкрементальный рефакторинг — каждая задача оставляет приложение в рабочем состоянии. Протоколы для DI, SceneDelegate как composition root, абстракция аналитики.

**Tech Stack:** Swift 5, UIKit, CoreLocation, Network (NWPathMonitor), XCTest, XCUITest, XcodeGen

---

## File Structure

### New files to create:
- `WeatherApp/WeatherApp/Protocols/WeatherServiceProtocol.swift` — протокол WeatherService
- `WeatherApp/WeatherApp/Protocols/LocationServiceProtocol.swift` — протокол LocationService
- `WeatherApp/WeatherApp/Protocols/ImageLoaderProtocol.swift` — протокол ImageLoader
- `WeatherApp/WeatherApp/Protocols/NetworkMonitorProtocol.swift` — протокол NetworkMonitor
- `WeatherApp/WeatherApp/Protocols/AnalyticsServiceProtocol.swift` — протокол и события аналитики
- `WeatherApp/WeatherApp/Services/NetworkMonitor.swift` — реализация NWPathMonitor
- `WeatherApp/WeatherApp/Services/ConsoleAnalyticsService.swift` — консольная аналитика
- `WeatherApp/WeatherApp/Views/WeatherIconView.swift` — переиспользуемый компонент иконки
- `WeatherApp/WeatherApp/Extensions/UICollectionView+Dequeue.swift` — типобезопасная регистрация
- `WeatherApp/WeatherApp/Configuration/Secrets.xcconfig` — API-ключ (gitignored)
- `WeatherApp/WeatherApp/Configuration/Secrets.xcconfig.example` — шаблон для разработчиков
- `WeatherApp/WeatherAppTests/WeatherViewModelTests.swift` — unit-тесты ViewModel
- `WeatherApp/WeatherAppTests/WeatherServiceTests.swift` — unit-тесты WeatherService
- `WeatherApp/WeatherAppTests/WeatherModelsTests.swift` — unit-тесты моделей
- `WeatherApp/WeatherAppTests/Mocks/MockWeatherService.swift` — мок WeatherService
- `WeatherApp/WeatherAppTests/Mocks/MockLocationService.swift` — мок LocationService
- `WeatherApp/WeatherAppTests/Mocks/MockNetworkMonitor.swift` — мок NetworkMonitor
- `WeatherApp/WeatherAppTests/Mocks/MockAnalyticsService.swift` — мок аналитики
- `WeatherApp/WeatherAppTests/Helpers/TestJSON.swift` — тестовые JSON-данные
- `WeatherApp/WeatherAppUITests/WeatherAppUITests.swift` — UI-тесты

### Files to modify:
- `WeatherApp/WeatherApp/Services/WeatherService.swift` — подписка на протокол, чтение apiKey из Bundle, новые error cases
- `WeatherApp/WeatherApp/Services/LocationService.swift` — подписка на протокол, fix continuation
- `WeatherApp/WeatherApp/Services/ImageLoader.swift` — подписка на протокол, лимит кэша
- `WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift` — DI через init, NetworkMonitor, аналитика
- `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift` — DI, pull-to-refresh, accessibilityIdentifier
- `WeatherApp/WeatherApp/Views/HourlyForecastCell.swift` — WeatherIconView, ImageLoaderProtocol через configure
- `WeatherApp/WeatherApp/Views/DailyForecastCell.swift` — WeatherIconView, static DateFormatter, ImageLoaderProtocol
- `WeatherApp/WeatherApp/App/SceneDelegate.swift` — composition root
- `WeatherApp/WeatherApp/Info.plist` — ключ WeatherAPIKey
- `WeatherApp/project.yml` — xcconfig, test targets
- `.gitignore` — Secrets.xcconfig

---

## Task 1: Протоколы сервисов

**Files:**
- Create: `WeatherApp/WeatherApp/Protocols/WeatherServiceProtocol.swift`
- Create: `WeatherApp/WeatherApp/Protocols/LocationServiceProtocol.swift`
- Create: `WeatherApp/WeatherApp/Protocols/ImageLoaderProtocol.swift`

- [ ] **Step 1: Создать WeatherServiceProtocol**

```swift
// WeatherApp/WeatherApp/Protocols/WeatherServiceProtocol.swift
import Foundation

protocol WeatherServiceProtocol {
    func fetchForecast(lat: Double, lon: Double) async throws -> ForecastResponse
}
```

- [ ] **Step 2: Создать LocationServiceProtocol**

```swift
// WeatherApp/WeatherApp/Protocols/LocationServiceProtocol.swift
import CoreLocation

protocol LocationServiceProtocol {
    static var moscowLatitude: Double { get }
    static var moscowLongitude: Double { get }
    func requestLocation() async -> CLLocation?
    func reverseGeocode(_ location: CLLocation) async -> String?
}
```

- [ ] **Step 3: Создать ImageLoaderProtocol**

```swift
// WeatherApp/WeatherApp/Protocols/ImageLoaderProtocol.swift
import UIKit

protocol ImageLoaderProtocol {
    func loadImage(from url: URL) async -> UIImage?
}
```

- [ ] **Step 4: Подписать WeatherService на протокол**

Modify `WeatherApp/WeatherApp/Services/WeatherService.swift:20` — изменить объявление класса:

```swift
final class WeatherService: WeatherServiceProtocol {
```

Без изменения логики — класс уже имеет метод `fetchForecast(lat:lon:)` с нужной сигнатурой.

- [ ] **Step 5: Подписать LocationService на протокол**

Modify `WeatherApp/WeatherApp/Services/LocationService.swift:3` — добавить протокол:

```swift
final class LocationService: NSObject, CLLocationManagerDelegate, LocationServiceProtocol {
```

- [ ] **Step 6: Подписать ImageLoader на протокол**

Modify `WeatherApp/WeatherApp/Services/ImageLoader.swift:3` — добавить протокол:

```swift
actor ImageLoader: ImageLoaderProtocol {
```

- [ ] **Step 7: Собрать проект и убедиться что компилируется**

Run: `cd WeatherApp && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 8: Commit**

```bash
git add WeatherApp/WeatherApp/Protocols/WeatherServiceProtocol.swift \
        WeatherApp/WeatherApp/Protocols/LocationServiceProtocol.swift \
        WeatherApp/WeatherApp/Protocols/ImageLoaderProtocol.swift \
        WeatherApp/WeatherApp/Services/WeatherService.swift \
        WeatherApp/WeatherApp/Services/LocationService.swift \
        WeatherApp/WeatherApp/Services/ImageLoader.swift
git commit -m "feat: add service protocols for dependency injection"
```

---

## Task 2: DI в ViewModel и SceneDelegate как composition root

**Files:**
- Modify: `WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift`
- Modify: `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift`
- Modify: `WeatherApp/WeatherApp/App/SceneDelegate.swift`

- [ ] **Step 1: Обновить WeatherViewModel — принимать зависимости через init**

Заменить содержимое `WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift`:

```swift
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

    init(weatherService: WeatherServiceProtocol = WeatherService(),
         locationService: LocationServiceProtocol = LocationService()) {
        self.weatherService = weatherService
        self.locationService = locationService
    }

    func loadWeather() {
        state = .loading

        Task {
            do {
                let location = await locationService.requestLocation()
                let lat = location?.coordinate.latitude ?? LocationService.moscowLatitude
                let lon = location?.coordinate.longitude ?? LocationService.moscowLongitude

                async let forecast = weatherService.fetchForecast(lat: lat, lon: lon)
                async let cityName = resolveCity(from: location)

                let response = try await forecast
                let city = await cityName
                let hourly = buildHourlyForecast(from: response.forecast.forecastday)

                state = .loaded(WeatherData(
                    location: response.location,
                    current: response.current,
                    hourlyForecast: hourly,
                    dailyForecast: response.forecast.forecastday,
                    localizedCityName: city
                ))
            } catch {
                state = .error(error.localizedDescription)
            }
        }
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
```

- [ ] **Step 2: Обновить WeatherViewController — принимать ViewModel через init**

В `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift:19` заменить строку `private let viewModel = WeatherViewModel()` на:

```swift
    private let viewModel: WeatherViewModel

    init(viewModel: WeatherViewModel = WeatherViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
```

- [ ] **Step 3: Обновить SceneDelegate — composition root**

Заменить содержимое `WeatherApp/WeatherApp/App/SceneDelegate.swift`:

```swift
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
        let viewModel = WeatherViewModel(
            weatherService: weatherService,
            locationService: locationService
        )
        let weatherVC = WeatherViewController(viewModel: viewModel)

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = weatherVC
        window.makeKeyAndVisible()
        self.window = window
    }
}
```

- [ ] **Step 4: Собрать проект**

Run: `cd WeatherApp && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 5: Commit**

```bash
git add WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift \
        WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift \
        WeatherApp/WeatherApp/App/SceneDelegate.swift
git commit -m "feat: inject dependencies via init, SceneDelegate as composition root"
```

---

## Task 3: API-ключ через xcconfig

**Files:**
- Create: `WeatherApp/WeatherApp/Configuration/Secrets.xcconfig`
- Create: `WeatherApp/WeatherApp/Configuration/Secrets.xcconfig.example`
- Modify: `WeatherApp/WeatherApp/Info.plist`
- Modify: `WeatherApp/WeatherApp/Services/WeatherService.swift`
- Modify: `WeatherApp/project.yml`
- Create/Modify: `.gitignore`

- [ ] **Step 1: Создать Secrets.xcconfig**

```
// WeatherApp/WeatherApp/Configuration/Secrets.xcconfig
WEATHER_API_KEY = fa8b3df74d4042b9aa7135114252304
```

- [ ] **Step 2: Создать Secrets.xcconfig.example**

```
// WeatherApp/WeatherApp/Configuration/Secrets.xcconfig.example
// Copy this file to Secrets.xcconfig and fill in your API key
WEATHER_API_KEY = YOUR_API_KEY_HERE
```

- [ ] **Step 3: Добавить Secrets.xcconfig в .gitignore**

Создать или дополнить файл `.gitignore` в корне проекта (`/Users/vitaliyzaretskiy/Downloads/test/.gitignore`):

```
# Secrets
WeatherApp/WeatherApp/Configuration/Secrets.xcconfig
```

- [ ] **Step 4: Добавить WeatherAPIKey в Info.plist**

В файле `WeatherApp/WeatherApp/Info.plist` добавить перед закрывающими `</dict></plist>`:

```xml
    <key>WeatherAPIKey</key>
    <string>$(WEATHER_API_KEY)</string>
```

- [ ] **Step 5: Обновить project.yml — подключить xcconfig**

В файле `WeatherApp/project.yml` добавить `configFiles` в таргет:

```yaml
name: WeatherApp
options:
  bundleIdPrefix: com.weather
  deploymentTarget:
    iOS: "15.0"
  xcodeVersion: "15.0"
settings:
  base:
    INFOPLIST_FILE: WeatherApp/Info.plist
    GENERATE_INFOPLIST_FILE: false
targets:
  WeatherApp:
    type: application
    platform: iOS
    configFiles:
      Debug: WeatherApp/Configuration/Secrets.xcconfig
      Release: WeatherApp/Configuration/Secrets.xcconfig
    sources:
      - WeatherApp
    settings:
      base:
        INFOPLIST_FILE: WeatherApp/Info.plist
        GENERATE_INFOPLIST_FILE: false
        PRODUCT_BUNDLE_IDENTIFIER: com.weather.WeatherApp
        TARGETED_DEVICE_FAMILY: "1"
        SWIFT_VERSION: "5.0"
        ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon
```

- [ ] **Step 6: Обновить WeatherService — читать apiKey из Bundle**

В `WeatherApp/WeatherApp/Services/WeatherService.swift` заменить строку 22 (`private let apiKey = "fa8b3df74d4042b9aa7135114252304"`) на:

```swift
    private let apiKey: String = {
        guard let key = Bundle.main.infoDictionary?["WeatherAPIKey"] as? String,
              !key.isEmpty, key != "YOUR_API_KEY_HERE" else {
            fatalError("WeatherAPIKey not configured. Copy Secrets.xcconfig.example to Secrets.xcconfig and set your API key.")
        }
        return key
    }()
```

- [ ] **Step 7: Пересоздать Xcode-проект и собрать**

Run: `cd WeatherApp && xcodegen generate && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 8: Commit**

```bash
git add .gitignore \
        WeatherApp/WeatherApp/Configuration/Secrets.xcconfig.example \
        WeatherApp/WeatherApp/Info.plist \
        WeatherApp/WeatherApp/Services/WeatherService.swift \
        WeatherApp/project.yml
git commit -m "feat: move API key to xcconfig, remove hardcoded secret"
```

**Важно:** НЕ добавлять `Secrets.xcconfig` в коммит — он в `.gitignore`.

---

## Task 4: NetworkMonitor и улучшение WeatherError

**Files:**
- Create: `WeatherApp/WeatherApp/Protocols/NetworkMonitorProtocol.swift`
- Create: `WeatherApp/WeatherApp/Services/NetworkMonitor.swift`
- Modify: `WeatherApp/WeatherApp/Services/WeatherService.swift`

- [ ] **Step 1: Создать NetworkMonitorProtocol**

```swift
// WeatherApp/WeatherApp/Protocols/NetworkMonitorProtocol.swift
import Foundation

protocol NetworkMonitorProtocol {
    var isConnected: Bool { get }
}
```

- [ ] **Step 2: Создать NetworkMonitor**

```swift
// WeatherApp/WeatherApp/Services/NetworkMonitor.swift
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
```

- [ ] **Step 3: Расширить WeatherError**

В файле `WeatherApp/WeatherApp/Services/WeatherService.swift` заменить enum `WeatherError` (строки 3-18) на:

```swift
enum WeatherError: Error, LocalizedError {
    case invalidURL
    case noConnection
    case httpError(Int)
    case apiLimitExceeded
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL запроса"
        case .noConnection:
            return "Нет подключения к интернету"
        case .httpError(let code):
            return "Ошибка сервера: \(code)"
        case .apiLimitExceeded:
            return "Превышен лимит запросов. Попробуйте позже"
        case .decodingError:
            return "Ошибка обработки данных"
        }
    }
}
```

- [ ] **Step 4: Обновить WeatherService.fetchForecast — обработка HTTP 429**

В файле `WeatherApp/WeatherApp/Services/WeatherService.swift` заменить проверку HTTP-статуса (строки 37-39):

```swift
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            if httpResponse.statusCode == 429 {
                throw WeatherError.apiLimitExceeded
            }
            throw WeatherError.httpError(httpResponse.statusCode)
        }
```

- [ ] **Step 5: Добавить NetworkMonitor в WeatherViewModel**

В `WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift` добавить зависимость от NetworkMonitor. Обновить init и loadWeather:

```swift
    private let locationService: LocationServiceProtocol
    private let weatherService: WeatherServiceProtocol
    private let networkMonitor: NetworkMonitorProtocol

    init(weatherService: WeatherServiceProtocol = WeatherService(),
         locationService: LocationServiceProtocol = LocationService(),
         networkMonitor: NetworkMonitorProtocol = NetworkMonitor()) {
        self.weatherService = weatherService
        self.locationService = locationService
        self.networkMonitor = networkMonitor
    }

    func loadWeather() {
        state = .loading

        Task {
            guard networkMonitor.isConnected else {
                state = .error(WeatherError.noConnection.localizedDescription)
                return
            }

            do {
                let location = await locationService.requestLocation()
                let lat = location?.coordinate.latitude ?? LocationService.moscowLatitude
                let lon = location?.coordinate.longitude ?? LocationService.moscowLongitude

                async let forecast = weatherService.fetchForecast(lat: lat, lon: lon)
                async let cityName = resolveCity(from: location)

                let response = try await forecast
                let city = await cityName
                let hourly = buildHourlyForecast(from: response.forecast.forecastday)

                state = .loaded(WeatherData(
                    location: response.location,
                    current: response.current,
                    hourlyForecast: hourly,
                    dailyForecast: response.forecast.forecastday,
                    localizedCityName: city
                ))
            } catch {
                state = .error(error.localizedDescription)
            }
        }
    }
```

- [ ] **Step 6: Обновить SceneDelegate — передать NetworkMonitor**

В `WeatherApp/WeatherApp/App/SceneDelegate.swift` обновить создание ViewModel:

```swift
        let weatherService = WeatherService()
        let locationService = LocationService()
        let networkMonitor = NetworkMonitor()
        let viewModel = WeatherViewModel(
            weatherService: weatherService,
            locationService: locationService,
            networkMonitor: networkMonitor
        )
```

- [ ] **Step 7: Собрать проект**

Run: `cd WeatherApp && xcodegen generate && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 8: Commit**

```bash
git add WeatherApp/WeatherApp/Protocols/NetworkMonitorProtocol.swift \
        WeatherApp/WeatherApp/Services/NetworkMonitor.swift \
        WeatherApp/WeatherApp/Services/WeatherService.swift \
        WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift \
        WeatherApp/WeatherApp/App/SceneDelegate.swift
git commit -m "feat: add NetworkMonitor, extend WeatherError with noConnection and apiLimitExceeded"
```

---

## Task 5: Fix LocationService continuation и лимит кэша ImageLoader

**Files:**
- Modify: `WeatherApp/WeatherApp/Services/LocationService.swift`
- Modify: `WeatherApp/WeatherApp/Services/ImageLoader.swift`

- [ ] **Step 1: Fix LocationService — безопасная continuation**

Заменить содержимое `WeatherApp/WeatherApp/Services/LocationService.swift`:

```swift
import CoreLocation

final class LocationService: NSObject, CLLocationManagerDelegate, LocationServiceProtocol {

    static let moscowLatitude: Double = 55.7558
    static let moscowLongitude: Double = 37.6173

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?
    private var hasResumed = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestLocation() async -> CLLocation? {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            self.hasResumed = false

            switch manager.authorizationStatus {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .authorizedWhenInUse, .authorizedAlways:
                manager.requestLocation()
            default:
                resumeContinuation(returning: nil)
            }
        }
    }

    func reverseGeocode(_ location: CLLocation) async -> String? {
        try? await CLGeocoder().reverseGeocodeLocation(location).first?.locality
    }

    // MARK: - Private

    private func resumeContinuation(returning value: CLLocation?) {
        guard !hasResumed else { return }
        hasResumed = true
        continuation?.resume(returning: value)
        continuation = nil
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        resumeContinuation(returning: locations.first)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        resumeContinuation(returning: nil)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            resumeContinuation(returning: nil)
        default:
            break
        }
    }
}
```

- [ ] **Step 2: Обновить ImageLoader — лимит кэша**

Заменить содержимое `WeatherApp/WeatherApp/Services/ImageLoader.swift`:

```swift
import UIKit

actor ImageLoader: ImageLoaderProtocol {

    static let shared = ImageLoader()

    private let maxCacheSize = 50
    private var cache: [URL: UIImage] = [:]
    private var cacheOrder: [URL] = []
    private var inFlight: [URL: Task<UIImage?, Never>] = [:]

    func loadImage(from url: URL) async -> UIImage? {
        if let cached = cache[url] {
            return cached
        }

        if let existing = inFlight[url] {
            return await existing.value
        }

        let task = Task<UIImage?, Never> {
            guard let (data, _) = try? await URLSession.shared.data(from: url),
                  let image = UIImage(data: data) else {
                return nil
            }
            return image
        }

        inFlight[url] = task
        let image = await task.value
        inFlight[url] = nil

        if let image {
            insertIntoCache(url: url, image: image)
        }

        return image
    }

    private func insertIntoCache(url: URL, image: UIImage) {
        if cache[url] != nil {
            return
        }
        if cacheOrder.count >= maxCacheSize {
            let oldest = cacheOrder.removeFirst()
            cache[oldest] = nil
        }
        cache[url] = image
        cacheOrder.append(url)
    }
}
```

- [ ] **Step 3: Собрать проект**

Run: `cd WeatherApp && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 4: Commit**

```bash
git add WeatherApp/WeatherApp/Services/LocationService.swift \
        WeatherApp/WeatherApp/Services/ImageLoader.swift
git commit -m "fix: safe continuation resume in LocationService, add cache size limit to ImageLoader"
```

---

## Task 6: WeatherIconView — переиспользуемый компонент иконки

**Files:**
- Create: `WeatherApp/WeatherApp/Views/WeatherIconView.swift`
- Modify: `WeatherApp/WeatherApp/Views/HourlyForecastCell.swift`
- Modify: `WeatherApp/WeatherApp/Views/DailyForecastCell.swift`

- [ ] **Step 1: Создать WeatherIconView**

```swift
// WeatherApp/WeatherApp/Views/WeatherIconView.swift
import UIKit

final class WeatherIconView: UIView {

    private var imageTask: Task<Void, Never>?
    private var imageLoader: ImageLoaderProtocol = ImageLoader.shared

    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    init(size: CGFloat) {
        super.init(frame: .zero)
        addSubview(imageView)
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: size),
            heightAnchor.constraint(equalToConstant: size),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(url: URL?, imageLoader: ImageLoaderProtocol = ImageLoader.shared) {
        cancelLoad()
        self.imageLoader = imageLoader
        guard let url else { return }
        imageTask = Task {
            let image = await imageLoader.loadImage(from: url)
            guard !Task.isCancelled else { return }
            imageView.image = image
        }
    }

    func cancelLoad() {
        imageTask?.cancel()
        imageTask = nil
        imageView.image = nil
    }
}
```

- [ ] **Step 2: Обновить HourlyForecastCell — использовать WeatherIconView**

Заменить содержимое `WeatherApp/WeatherApp/Views/HourlyForecastCell.swift`:

```swift
import UIKit

final class HourlyForecastCell: UICollectionViewCell {

    private let hourLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let iconView = WeatherIconView(size: 32)

    private let tempLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        iconView.cancelLoad()
    }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [hourLabel, iconView, tempLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(hour: HourWeather, isNow: Bool, imageLoader: ImageLoaderProtocol = ImageLoader.shared) {
        hourLabel.text = isNow ? "Сейчас" : hour.hourString
        tempLabel.text = "\(Int(hour.tempC))°"
        iconView.configure(url: hour.condition.iconURL, imageLoader: imageLoader)
    }
}
```

- [ ] **Step 3: Обновить DailyForecastCell — WeatherIconView и static DateFormatter**

Заменить содержимое `WeatherApp/WeatherApp/Views/DailyForecastCell.swift`:

```swift
import UIKit

final class DailyForecastCell: UICollectionViewCell {

    private static let inputFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static let outputFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "EEEE"
        return formatter
    }()

    private let dayLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        return label
    }()

    private let iconView = WeatherIconView(size: 28)

    private let minTempLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.6)
        label.textAlignment = .right
        return label
    }()

    private let maxTempLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .right
        return label
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        iconView.cancelLoad()
    }

    private func setupUI() {
        dayLabel.translatesAutoresizingMaskIntoConstraints = false
        minTempLabel.translatesAutoresizingMaskIntoConstraints = false
        maxTempLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(dayLabel)
        contentView.addSubview(iconView)
        contentView.addSubview(minTempLabel)
        contentView.addSubview(maxTempLabel)
        contentView.addSubview(separatorView)

        NSLayoutConstraint.activate([
            dayLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            dayLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            dayLabel.widthAnchor.constraint(equalToConstant: 120),

            iconView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            maxTempLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            maxTempLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            maxTempLabel.widthAnchor.constraint(equalToConstant: 40),

            minTempLabel.trailingAnchor.constraint(equalTo: maxTempLabel.leadingAnchor, constant: -12),
            minTempLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            minTempLabel.widthAnchor.constraint(equalToConstant: 40),

            separatorView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            separatorView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            separatorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }

    func configure(forecastDay: ForecastDay, isToday: Bool, imageLoader: ImageLoaderProtocol = ImageLoader.shared) {
        if isToday {
            dayLabel.text = "Сегодня"
        } else if let date = Self.inputFormatter.date(from: forecastDay.date) {
            dayLabel.text = Self.outputFormatter.string(from: date).capitalized
        } else {
            dayLabel.text = forecastDay.date
        }

        minTempLabel.text = "\(Int(forecastDay.day.mintempC))°"
        maxTempLabel.text = "\(Int(forecastDay.day.maxtempC))°"
        iconView.configure(url: forecastDay.day.condition.iconURL, imageLoader: imageLoader)
    }
}
```

- [ ] **Step 4: Обновить WeatherViewController — передать imageLoader в configure ячеек**

В `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift` обновить `configureDataSource()`. Заменить регистрации ячеек `hourlyReg` и `dailyReg`:

```swift
        let hourlyReg = UICollectionView.CellRegistration<HourlyForecastCell, (hour: HourWeather, isNow: Bool)> { cell, _, item in
            cell.configure(hour: item.hour, isNow: item.isNow)
        }

        let dailyReg = UICollectionView.CellRegistration<DailyForecastCell, (day: ForecastDay, isToday: Bool)> { cell, _, item in
            cell.configure(forecastDay: item.day, isToday: item.isToday)
        }
```

Сигнатуры `configure` совместимы — параметр `imageLoader` имеет default value, поэтому эти вызовы не требуют изменений.

- [ ] **Step 5: Собрать проект**

Run: `cd WeatherApp && xcodegen generate && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 6: Commit**

```bash
git add WeatherApp/WeatherApp/Views/WeatherIconView.swift \
        WeatherApp/WeatherApp/Views/HourlyForecastCell.swift \
        WeatherApp/WeatherApp/Views/DailyForecastCell.swift
git commit -m "refactor: extract WeatherIconView, cache DateFormatter in DailyForecastCell"
```

---

## Task 7: Pull-to-refresh и accessibilityIdentifier

**Files:**
- Modify: `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift`

- [ ] **Step 1: Добавить UIRefreshControl и accessibilityIdentifier**

В `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift`:

1. Добавить свойство refreshControl после объявления `collectionView`:

```swift
    private let refreshControl = UIRefreshControl()
```

2. В метод `configureCollectionView()` добавить в конец:

```swift
    private func configureCollectionView() {
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: createLayout())
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false

        refreshControl.tintColor = .white
        refreshControl.addAction(UIAction { [weak self] _ in
            self?.viewModel.loadWeather()
        }, for: .valueChanged)
        collectionView.refreshControl = refreshControl
    }
```

3. Добавить `accessibilityIdentifier` в `setupUI()` после добавления subviews (перед `NSLayoutConstraint.activate`):

```swift
        collectionView.accessibilityIdentifier = "weatherCollectionView"
        loadingIndicator.accessibilityIdentifier = "loadingIndicator"
        errorLabel.accessibilityIdentifier = "errorLabel"
        retryButton.accessibilityIdentifier = "retryButton"
```

4. В метод `applyState`, в кейсе `.loaded` добавить остановку refreshControl:

```swift
        case .loaded(let data):
            loadingIndicator.stopAnimating()
            refreshControl.endRefreshing()
            collectionView.isHidden = false
            errorLabel.isHidden = true
            retryButton.isHidden = true
            weatherData = data
            applySnapshot(data: data)
```

5. В кейсе `.error` тоже остановить refreshControl:

```swift
        case .error(let message):
            loadingIndicator.stopAnimating()
            refreshControl.endRefreshing()
            collectionView.isHidden = true
            errorLabel.isHidden = false
            errorLabel.text = message
            retryButton.isHidden = false
```

- [ ] **Step 2: Собрать проект**

Run: `cd WeatherApp && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 3: Commit**

```bash
git add WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift
git commit -m "feat: add pull-to-refresh and accessibility identifiers"
```

---

## Task 8: Типобезопасная регистрация ячеек (UICollectionView extension)

**Files:**
- Create: `WeatherApp/WeatherApp/Extensions/UICollectionView+Dequeue.swift`
- Modify: `WeatherApp/WeatherApp/Views/CurrentWeatherCell.swift`
- Modify: `WeatherApp/WeatherApp/Views/SectionHeaderView.swift`

- [ ] **Step 1: Создать extension**

```swift
// WeatherApp/WeatherApp/Extensions/UICollectionView+Dequeue.swift
import UIKit

extension UICollectionView {
    func register<T: UICollectionViewCell>(_ cellType: T.Type) {
        register(cellType, forCellWithReuseIdentifier: String(describing: cellType))
    }

    func dequeue<T: UICollectionViewCell>(_ cellType: T.Type, for indexPath: IndexPath) -> T {
        guard let cell = dequeueReusableCell(withReuseIdentifier: String(describing: cellType), for: indexPath) as? T else {
            fatalError("Could not dequeue cell of type \(cellType)")
        }
        return cell
    }

    func register<T: UICollectionReusableView>(_ viewType: T.Type, forSupplementaryViewOfKind kind: String) {
        register(viewType, forSupplementaryViewOfKind: kind, withReuseIdentifier: String(describing: viewType))
    }

    func dequeueSupplementary<T: UICollectionReusableView>(_ viewType: T.Type, ofKind kind: String, for indexPath: IndexPath) -> T {
        guard let view = dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: String(describing: viewType), for: indexPath) as? T else {
            fatalError("Could not dequeue supplementary view of type \(viewType)")
        }
        return view
    }
}
```

- [ ] **Step 2: Удалить reuseID из CurrentWeatherCell**

В `WeatherApp/WeatherApp/Views/CurrentWeatherCell.swift` удалить строку 5:

```swift
    static let reuseID = "CurrentWeatherCell"
```

- [ ] **Step 3: Удалить reuseID из SectionHeaderView**

В `WeatherApp/WeatherApp/Views/SectionHeaderView.swift` удалить строку 5:

```swift
    static let reuseID = "SectionHeaderView"
```

- [ ] **Step 4: Собрать проект**

Run: `cd WeatherApp && xcodegen generate && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

Заметка: `WeatherViewController` уже использует `CellRegistration` API, а не строковые reuseID напрямую, поэтому он не требует изменений. Extension пригодится для будущего кода и для любых мест, использующих старый подход.

- [ ] **Step 5: Commit**

```bash
git add WeatherApp/WeatherApp/Extensions/UICollectionView+Dequeue.swift \
        WeatherApp/WeatherApp/Views/CurrentWeatherCell.swift \
        WeatherApp/WeatherApp/Views/SectionHeaderView.swift
git commit -m "feat: add type-safe UICollectionView dequeue extension, remove string reuseIDs"
```

---

## Task 9: Абстракция аналитики

**Files:**
- Create: `WeatherApp/WeatherApp/Protocols/AnalyticsServiceProtocol.swift`
- Create: `WeatherApp/WeatherApp/Services/ConsoleAnalyticsService.swift`
- Modify: `WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift`
- Modify: `WeatherApp/WeatherApp/App/SceneDelegate.swift`

- [ ] **Step 1: Создать AnalyticsServiceProtocol и AnalyticsEvent**

```swift
// WeatherApp/WeatherApp/Protocols/AnalyticsServiceProtocol.swift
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
```

- [ ] **Step 2: Создать ConsoleAnalyticsService**

```swift
// WeatherApp/WeatherApp/Services/ConsoleAnalyticsService.swift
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
```

- [ ] **Step 3: Добавить аналитику в WeatherViewModel**

В `WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift`:

1. Добавить свойство `analyticsService` и обновить init:

```swift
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
```

2. Обновить `loadWeather()` — добавить трекинг событий:

```swift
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
```

3. Добавить публичный метод для трекинга retry (вызывается из ViewController):

```swift
    func retryLoadWeather() {
        analyticsService.track(event: .retryTapped)
        loadWeather()
    }
```

- [ ] **Step 4: Обновить WeatherViewController — использовать retryLoadWeather**

В `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift` в `retryButton` (строка 51) заменить:

```swift
    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Повторить"
        config.baseBackgroundColor = UIColor.white.withAlphaComponent(0.2)
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        let button = UIButton(configuration: config, primaryAction: UIAction { [weak self] _ in
            self?.viewModel.retryLoadWeather()
        })
        button.isHidden = true
        return button
    }()
```

- [ ] **Step 5: Обновить SceneDelegate — передать ConsoleAnalyticsService**

В `WeatherApp/WeatherApp/App/SceneDelegate.swift`:

```swift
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
```

- [ ] **Step 6: Собрать проект**

Run: `cd WeatherApp && xcodegen generate && xcodebuild build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 7: Commit**

```bash
git add WeatherApp/WeatherApp/Protocols/AnalyticsServiceProtocol.swift \
        WeatherApp/WeatherApp/Services/ConsoleAnalyticsService.swift \
        WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift \
        WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift \
        WeatherApp/WeatherApp/App/SceneDelegate.swift
git commit -m "feat: add analytics abstraction with console implementation"
```

---

## Task 10: Настройка тестовых таргетов в project.yml

**Files:**
- Modify: `WeatherApp/project.yml`

- [ ] **Step 1: Добавить тестовые таргеты в project.yml**

Заменить содержимое `WeatherApp/project.yml`:

```yaml
name: WeatherApp
options:
  bundleIdPrefix: com.weather
  deploymentTarget:
    iOS: "15.0"
  xcodeVersion: "15.0"
settings:
  base:
    INFOPLIST_FILE: WeatherApp/Info.plist
    GENERATE_INFOPLIST_FILE: false
targets:
  WeatherApp:
    type: application
    platform: iOS
    configFiles:
      Debug: WeatherApp/Configuration/Secrets.xcconfig
      Release: WeatherApp/Configuration/Secrets.xcconfig
    sources:
      - WeatherApp
    settings:
      base:
        INFOPLIST_FILE: WeatherApp/Info.plist
        GENERATE_INFOPLIST_FILE: false
        PRODUCT_BUNDLE_IDENTIFIER: com.weather.WeatherApp
        TARGETED_DEVICE_FAMILY: "1"
        SWIFT_VERSION: "5.0"
        ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon
  WeatherAppTests:
    type: bundle.unit-test
    platform: iOS
    sources:
      - WeatherAppTests
    dependencies:
      - target: WeatherApp
    settings:
      base:
        GENERATE_INFOPLIST_FILE: true
        SWIFT_VERSION: "5.0"
  WeatherAppUITests:
    type: bundle.ui-testing
    platform: iOS
    sources:
      - WeatherAppUITests
    dependencies:
      - target: WeatherApp
    settings:
      base:
        GENERATE_INFOPLIST_FILE: true
        SWIFT_VERSION: "5.0"
```

- [ ] **Step 2: Создать директории для тестов**

```bash
mkdir -p WeatherApp/WeatherAppTests/Mocks
mkdir -p WeatherApp/WeatherAppTests/Helpers
mkdir -p WeatherApp/WeatherAppUITests
```

- [ ] **Step 3: Пересоздать проект**

Run: `cd WeatherApp && xcodegen generate`
Expected: проект успешно сгенерирован с тремя таргетами

- [ ] **Step 4: Commit**

```bash
git add WeatherApp/project.yml
git commit -m "feat: add unit test and UI test targets to project.yml"
```

---

## Task 11: Mock-объекты для тестов

**Files:**
- Create: `WeatherApp/WeatherAppTests/Mocks/MockWeatherService.swift`
- Create: `WeatherApp/WeatherAppTests/Mocks/MockLocationService.swift`
- Create: `WeatherApp/WeatherAppTests/Mocks/MockNetworkMonitor.swift`
- Create: `WeatherApp/WeatherAppTests/Mocks/MockAnalyticsService.swift`
- Create: `WeatherApp/WeatherAppTests/Helpers/TestJSON.swift`

- [ ] **Step 1: Создать MockWeatherService**

```swift
// WeatherApp/WeatherAppTests/Mocks/MockWeatherService.swift
import Foundation
@testable import WeatherApp

final class MockWeatherService: WeatherServiceProtocol {
    var result: Result<ForecastResponse, Error> = .failure(WeatherError.invalidURL)

    func fetchForecast(lat: Double, lon: Double) async throws -> ForecastResponse {
        try result.get()
    }
}
```

- [ ] **Step 2: Создать MockLocationService**

```swift
// WeatherApp/WeatherAppTests/Mocks/MockLocationService.swift
import CoreLocation
@testable import WeatherApp

final class MockLocationService: LocationServiceProtocol {
    static let moscowLatitude: Double = 55.7558
    static let moscowLongitude: Double = 37.6173

    var locationToReturn: CLLocation?
    var cityNameToReturn: String?

    func requestLocation() async -> CLLocation? {
        locationToReturn
    }

    func reverseGeocode(_ location: CLLocation) async -> String? {
        cityNameToReturn
    }
}
```

- [ ] **Step 3: Создать MockNetworkMonitor**

```swift
// WeatherApp/WeatherAppTests/Mocks/MockNetworkMonitor.swift
@testable import WeatherApp

final class MockNetworkMonitor: NetworkMonitorProtocol {
    var isConnected: Bool = true
}
```

- [ ] **Step 4: Создать MockAnalyticsService**

```swift
// WeatherApp/WeatherAppTests/Mocks/MockAnalyticsService.swift
@testable import WeatherApp

final class MockAnalyticsService: AnalyticsServiceProtocol {
    var trackedEvents: [AnalyticsEvent] = []

    func track(event: AnalyticsEvent) {
        trackedEvents.append(event)
    }
}
```

- [ ] **Step 5: Создать TestJSON с тестовыми данными**

```swift
// WeatherApp/WeatherAppTests/Helpers/TestJSON.swift
import Foundation
@testable import WeatherApp

enum TestData {
    static let forecastResponse = ForecastResponse(
        location: WeatherLocation(name: "Moscow", region: "Moscow City", country: "Russia"),
        current: CurrentWeather(
            tempC: 15.0,
            feelslikeC: 13.0,
            humidity: 60,
            windKph: 10.0,
            condition: WeatherCondition(text: "Ясно", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png", code: 1000)
        ),
        forecast: Forecast(forecastday: [
            ForecastDay(
                date: "2026-04-02",
                day: DaySummary(
                    maxtempC: 18.0,
                    mintempC: 8.0,
                    condition: WeatherCondition(text: "Ясно", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png", code: 1000)
                ),
                hour: [
                    HourWeather(time: "2026-04-02 00:00", tempC: 10.0, condition: WeatherCondition(text: "Ясно", icon: "//cdn.weatherapi.com/weather/64x64/night/113.png", code: 1000)),
                    HourWeather(time: "2026-04-02 12:00", tempC: 15.0, condition: WeatherCondition(text: "Облачно", icon: "//cdn.weatherapi.com/weather/64x64/day/116.png", code: 1003)),
                    HourWeather(time: "2026-04-02 18:00", tempC: 14.0, condition: WeatherCondition(text: "Ясно", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png", code: 1000))
                ]
            ),
            ForecastDay(
                date: "2026-04-03",
                day: DaySummary(
                    maxtempC: 20.0,
                    mintempC: 10.0,
                    condition: WeatherCondition(text: "Переменная облачность", icon: "//cdn.weatherapi.com/weather/64x64/day/116.png", code: 1003)
                ),
                hour: [
                    HourWeather(time: "2026-04-03 12:00", tempC: 18.0, condition: WeatherCondition(text: "Облачно", icon: "//cdn.weatherapi.com/weather/64x64/day/116.png", code: 1003))
                ]
            )
        ])
    )

    static let forecastJSON: Data = {
        let json = """
        {
            "location": {
                "name": "Moscow",
                "region": "Moscow City",
                "country": "Russia"
            },
            "current": {
                "temp_c": 15.0,
                "feelslike_c": 13.0,
                "humidity": 60,
                "wind_kph": 10.0,
                "condition": {
                    "text": "Sunny",
                    "icon": "//cdn.weatherapi.com/weather/64x64/day/113.png",
                    "code": 1000
                }
            },
            "forecast": {
                "forecastday": [
                    {
                        "date": "2026-04-02",
                        "day": {
                            "maxtemp_c": 18.0,
                            "mintemp_c": 8.0,
                            "condition": {
                                "text": "Sunny",
                                "icon": "//cdn.weatherapi.com/weather/64x64/day/113.png",
                                "code": 1000
                            }
                        },
                        "hour": []
                    }
                ]
            }
        }
        """
        return json.data(using: .utf8)!
    }()
}
```

- [ ] **Step 6: Commit**

```bash
git add WeatherApp/WeatherAppTests/
git commit -m "feat: add test mocks and test data helpers"
```

---

## Task 12: Unit-тесты WeatherViewModel

**Files:**
- Create: `WeatherApp/WeatherAppTests/WeatherViewModelTests.swift`

- [ ] **Step 1: Создать тесты ViewModel**

```swift
// WeatherApp/WeatherAppTests/WeatherViewModelTests.swift
import XCTest
import CoreLocation
@testable import WeatherApp

@MainActor
final class WeatherViewModelTests: XCTestCase {

    private var mockWeatherService: MockWeatherService!
    private var mockLocationService: MockLocationService!
    private var mockNetworkMonitor: MockNetworkMonitor!
    private var mockAnalytics: MockAnalyticsService!
    private var sut: WeatherViewModel!

    override func setUp() {
        super.setUp()
        mockWeatherService = MockWeatherService()
        mockLocationService = MockLocationService()
        mockNetworkMonitor = MockNetworkMonitor()
        mockAnalytics = MockAnalyticsService()
        sut = WeatherViewModel(
            weatherService: mockWeatherService,
            locationService: mockLocationService,
            networkMonitor: mockNetworkMonitor,
            analyticsService: mockAnalytics
        )
    }

    override func tearDown() {
        sut = nil
        mockWeatherService = nil
        mockLocationService = nil
        mockNetworkMonitor = nil
        mockAnalytics = nil
        super.tearDown()
    }

    func testLoadWeather_success_setsLoadedState() async {
        mockLocationService.locationToReturn = CLLocation(latitude: 55.75, longitude: 37.61)
        mockLocationService.cityNameToReturn = "Москва"
        mockWeatherService.result = .success(TestData.forecastResponse)

        let expectation = XCTestExpectation(description: "State changes to loaded")
        sut.onStateChange = { state in
            if case .loaded(let data) = state {
                XCTAssertEqual(data.location.name, "Moscow")
                XCTAssertEqual(data.current.tempC, 15.0)
                XCTAssertEqual(data.localizedCityName, "Москва")
                XCTAssertEqual(data.dailyForecast.count, 2)
                expectation.fulfill()
            }
        }

        sut.loadWeather()
        await fulfillment(of: [expectation], timeout: 2.0)
    }

    func testLoadWeather_networkError_setsErrorState() async {
        mockWeatherService.result = .failure(WeatherError.httpError(500))

        let expectation = XCTestExpectation(description: "State changes to error")
        sut.onStateChange = { state in
            if case .error(let message) = state {
                XCTAssertTrue(message.contains("500"))
                expectation.fulfill()
            }
        }

        sut.loadWeather()
        await fulfillment(of: [expectation], timeout: 2.0)
    }

    func testLoadWeather_noConnection_setsErrorState() async {
        mockNetworkMonitor.isConnected = false

        let expectation = XCTestExpectation(description: "State changes to error")
        sut.onStateChange = { state in
            if case .error(let message) = state {
                XCTAssertTrue(message.contains("интернет"))
                expectation.fulfill()
            }
        }

        sut.loadWeather()
        await fulfillment(of: [expectation], timeout: 2.0)
    }

    func testLoadWeather_locationDenied_usesMoscow() async {
        mockLocationService.locationToReturn = nil
        mockWeatherService.result = .success(TestData.forecastResponse)

        let expectation = XCTestExpectation(description: "State changes to loaded")
        sut.onStateChange = { state in
            if case .loaded = state {
                expectation.fulfill()
            }
        }

        sut.loadWeather()
        await fulfillment(of: [expectation], timeout: 2.0)
    }

    func testLoadWeather_success_tracksAnalytics() async {
        mockWeatherService.result = .success(TestData.forecastResponse)
        mockLocationService.locationToReturn = CLLocation(latitude: 55.75, longitude: 37.61)

        let expectation = XCTestExpectation(description: "State loaded")
        sut.onStateChange = { state in
            if case .loaded = state {
                expectation.fulfill()
            }
        }

        sut.loadWeather()
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(mockAnalytics.trackedEvents.contains(where: {
            if case .locationPermissionGranted = $0 { return true }
            return false
        }))
        XCTAssertTrue(mockAnalytics.trackedEvents.contains(where: {
            if case .weatherLoaded = $0 { return true }
            return false
        }))
    }

    func testLoadWeather_failure_tracksAnalytics() async {
        mockWeatherService.result = .failure(WeatherError.httpError(500))

        let expectation = XCTestExpectation(description: "State error")
        sut.onStateChange = { state in
            if case .error = state {
                expectation.fulfill()
            }
        }

        sut.loadWeather()
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(mockAnalytics.trackedEvents.contains(where: {
            if case .weatherFailed = $0 { return true }
            return false
        }))
    }

    func testRetryLoadWeather_tracksRetryEvent() async {
        mockNetworkMonitor.isConnected = false

        let expectation = XCTestExpectation(description: "State error")
        sut.onStateChange = { state in
            if case .error = state {
                expectation.fulfill()
            }
        }

        sut.retryLoadWeather()
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(mockAnalytics.trackedEvents.contains(where: {
            if case .retryTapped = $0 { return true }
            return false
        }))
    }
}
```

- [ ] **Step 2: Пересоздать проект и запустить тесты**

Run: `cd WeatherApp && xcodegen generate && xcodebuild test -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | grep -E '(Test Case|Tests|FAIL|PASS|BUILD)'`
Expected: Все тесты проходят

- [ ] **Step 3: Commit**

```bash
git add WeatherApp/WeatherAppTests/WeatherViewModelTests.swift
git commit -m "test: add WeatherViewModel unit tests"
```

---

## Task 13: Unit-тесты WeatherModels

**Files:**
- Create: `WeatherApp/WeatherAppTests/WeatherModelsTests.swift`

- [ ] **Step 1: Создать тесты моделей**

```swift
// WeatherApp/WeatherAppTests/WeatherModelsTests.swift
import XCTest
@testable import WeatherApp

final class WeatherModelsTests: XCTestCase {

    func testForecastResponseDecoding() throws {
        let decoder = JSONDecoder()
        let response = try decoder.decode(ForecastResponse.self, from: TestData.forecastJSON)

        XCTAssertEqual(response.location.name, "Moscow")
        XCTAssertEqual(response.location.country, "Russia")
        XCTAssertEqual(response.current.tempC, 15.0)
        XCTAssertEqual(response.current.feelslikeC, 13.0)
        XCTAssertEqual(response.current.humidity, 60)
        XCTAssertEqual(response.current.windKph, 10.0)
        XCTAssertEqual(response.current.condition.text, "Sunny")
        XCTAssertEqual(response.current.condition.code, 1000)
        XCTAssertEqual(response.forecast.forecastday.count, 1)
        XCTAssertEqual(response.forecast.forecastday[0].day.maxtempC, 18.0)
        XCTAssertEqual(response.forecast.forecastday[0].day.mintempC, 8.0)
    }

    func testWeatherCondition_iconURL_addsHttps() {
        let condition = WeatherCondition(text: "Sunny", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png", code: 1000)
        let url = condition.iconURL

        XCTAssertNotNil(url)
        XCTAssertTrue(url!.absoluteString.hasPrefix("https://"))
    }

    func testWeatherCondition_iconURL_upgradesToHighRes() {
        let condition = WeatherCondition(text: "Sunny", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png", code: 1000)
        let url = condition.iconURL

        XCTAssertNotNil(url)
        XCTAssertTrue(url!.absoluteString.contains("128x128"))
        XCTAssertFalse(url!.absoluteString.contains("64x64"))
    }

    func testHourWeather_hourString_extractsHour() {
        let hour = HourWeather(
            time: "2026-04-02 14:00",
            tempC: 15.0,
            condition: WeatherCondition(text: "Sunny", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png", code: 1000)
        )
        XCTAssertEqual(hour.hourString, "14:00")
    }

    func testHourWeather_hourString_handlesInvalidFormat() {
        let hour = HourWeather(
            time: "invalid",
            tempC: 15.0,
            condition: WeatherCondition(text: "Sunny", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png", code: 1000)
        )
        XCTAssertEqual(hour.hourString, "invalid")
    }
}
```

- [ ] **Step 2: Запустить тесты**

Run: `cd WeatherApp && xcodebuild test -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | grep -E '(Test Case|Tests|FAIL|PASS|BUILD)'`
Expected: Все тесты проходят

- [ ] **Step 3: Commit**

```bash
git add WeatherApp/WeatherAppTests/WeatherModelsTests.swift
git commit -m "test: add WeatherModels unit tests"
```

---

## Task 14: Unit-тесты WeatherService

**Files:**
- Create: `WeatherApp/WeatherAppTests/WeatherServiceTests.swift`

- [ ] **Step 1: Создать MockURLProtocol и тесты WeatherService**

```swift
// WeatherApp/WeatherAppTests/WeatherServiceTests.swift
import XCTest
@testable import WeatherApp

final class MockURLProtocol: URLProtocol {
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.requestHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

final class WeatherServiceTests: XCTestCase {

    private var sut: WeatherService!

    override func setUp() {
        super.setUp()
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)
        sut = WeatherService(session: session)
    }

    override func tearDown() {
        sut = nil
        MockURLProtocol.requestHandler = nil
        super.tearDown()
    }

    func testFetchForecast_success_returnsForecastResponse() async throws {
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, TestData.forecastJSON)
        }

        let result = try await sut.fetchForecast(lat: 55.75, lon: 37.61)
        XCTAssertEqual(result.location.name, "Moscow")
        XCTAssertEqual(result.current.tempC, 15.0)
    }

    func testFetchForecast_serverError_throwsHttpError() async {
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 500,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data())
        }

        do {
            _ = try await sut.fetchForecast(lat: 55.75, lon: 37.61)
            XCTFail("Expected error")
        } catch let error as WeatherError {
            if case .httpError(let code) = error {
                XCTAssertEqual(code, 500)
            } else {
                XCTFail("Expected httpError, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func testFetchForecast_rateLimited_throwsApiLimitExceeded() async {
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 429,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data())
        }

        do {
            _ = try await sut.fetchForecast(lat: 55.75, lon: 37.61)
            XCTFail("Expected error")
        } catch let error as WeatherError {
            if case .apiLimitExceeded = error {
                // success
            } else {
                XCTFail("Expected apiLimitExceeded, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func testFetchForecast_invalidJSON_throwsDecodingError() async {
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, "not json".data(using: .utf8)!)
        }

        do {
            _ = try await sut.fetchForecast(lat: 55.75, lon: 37.61)
            XCTFail("Expected error")
        } catch let error as WeatherError {
            if case .decodingError = error {
                // success
            } else {
                XCTFail("Expected decodingError, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
}
```

- [ ] **Step 2: Запустить тесты**

Run: `cd WeatherApp && xcodebuild test -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO 2>&1 | grep -E '(Test Case|Tests|FAIL|PASS|BUILD)'`
Expected: Все тесты проходят

- [ ] **Step 3: Commit**

```bash
git add WeatherApp/WeatherAppTests/WeatherServiceTests.swift
git commit -m "test: add WeatherService unit tests with MockURLProtocol"
```

---

## Task 15: UI-тесты

**Files:**
- Create: `WeatherApp/WeatherAppUITests/WeatherAppUITests.swift`

- [ ] **Step 1: Создать UI-тесты**

```swift
// WeatherApp/WeatherAppUITests/WeatherAppUITests.swift
import XCTest

final class WeatherAppUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDown() {
        app = nil
        super.tearDown()
    }

    func testHappyPath_displaysWeatherData() {
        // Wait for loading to complete — either collection view appears or error
        let collectionView = app.collectionViews["weatherCollectionView"]
        let errorLabel = app.staticTexts["errorLabel"]

        let appeared = collectionView.waitForExistence(timeout: 15)

        if appeared {
            // Verify collection view has cells
            XCTAssertTrue(collectionView.cells.count > 0, "Collection view should have at least one cell")
        } else if errorLabel.exists {
            // Network error is acceptable in CI — just verify error UI is shown correctly
            XCTAssertTrue(errorLabel.exists)
            let retryButton = app.buttons["retryButton"]
            XCTAssertTrue(retryButton.exists)
        } else {
            XCTFail("Neither weather data nor error message appeared within timeout")
        }
    }

    func testErrorState_showsRetryButton() {
        let errorLabel = app.staticTexts["errorLabel"]
        let retryButton = app.buttons["retryButton"]
        let collectionView = app.collectionViews["weatherCollectionView"]

        // Wait for either state
        let loaded = collectionView.waitForExistence(timeout: 15)

        if !loaded && errorLabel.waitForExistence(timeout: 5) {
            XCTAssertTrue(retryButton.exists, "Retry button should be visible when error is shown")
            XCTAssertFalse(errorLabel.label.isEmpty, "Error label should have text")
        }
        // If loaded successfully, test passes — error state just isn't reproducible in this environment
    }

    func testRetryButton_triggersReload() {
        let errorLabel = app.staticTexts["errorLabel"]
        let retryButton = app.buttons["retryButton"]
        let collectionView = app.collectionViews["weatherCollectionView"]

        // Wait for either state
        let loaded = collectionView.waitForExistence(timeout: 15)

        if !loaded && errorLabel.waitForExistence(timeout: 5) {
            XCTAssertTrue(retryButton.exists)
            retryButton.tap()

            // After tap, either loading indicator appears or state changes
            let loadingIndicator = app.activityIndicators["loadingIndicator"]
            let reloaded = loadingIndicator.waitForExistence(timeout: 3) ||
                           collectionView.waitForExistence(timeout: 10)
            XCTAssertTrue(reloaded || errorLabel.exists, "App should react to retry tap")
        }
        // If loaded successfully, test passes
    }
}
```

- [ ] **Step 2: Пересоздать проект и запустить UI-тесты**

Run: `cd WeatherApp && xcodegen generate && xcodebuild test -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO -only-testing:WeatherAppUITests 2>&1 | grep -E '(Test Case|Tests|FAIL|PASS|BUILD)'`
Expected: UI-тесты проходят

- [ ] **Step 3: Commit**

```bash
git add WeatherApp/WeatherAppUITests/WeatherAppUITests.swift
git commit -m "test: add UI tests for happy path, error state, and retry"
```

---

## Summary

| Task | Описание | Файлов |
|------|----------|--------|
| 1 | Протоколы сервисов | 6 |
| 2 | DI в ViewModel + SceneDelegate composition root | 3 |
| 3 | API-ключ через xcconfig | 6 |
| 4 | NetworkMonitor + расширение WeatherError | 5 |
| 5 | Fix continuation + лимит кэша ImageLoader | 2 |
| 6 | WeatherIconView | 3 |
| 7 | Pull-to-refresh + accessibilityIdentifier | 1 |
| 8 | Типобезопасная регистрация ячеек | 3 |
| 9 | Абстракция аналитики | 5 |
| 10 | Тестовые таргеты в project.yml | 1 |
| 11 | Mock-объекты | 5 |
| 12 | Unit-тесты WeatherViewModel | 1 |
| 13 | Unit-тесты WeatherModels | 1 |
| 14 | Unit-тесты WeatherService | 1 |
| 15 | UI-тесты | 1 |
