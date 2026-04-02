# Weather iOS App Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a single-screen weather iOS app showing current conditions, hourly forecast, and 3-day forecast using WeatherAPI.com.

**Architecture:** MVVM with UIKit. UICollectionView with CompositionalLayout for three sections (current, hourly, daily). LocationService wraps CLLocationManager, WeatherService handles API calls, WeatherViewModel coordinates data flow and exposes view state.

**Tech Stack:** Swift, UIKit (programmatic), UICollectionViewCompositionalLayout, URLSession, CLLocationManager, XcodeGen for project generation.

---

## File Structure

```
WeatherApp/
├── project.yml                          # XcodeGen project spec
├── WeatherApp/
│   ├── Info.plist
│   ├── App/
│   │   ├── AppDelegate.swift
│   │   └── SceneDelegate.swift
│   ├── Models/
│   │   └── WeatherModels.swift
│   ├── Services/
│   │   ├── LocationService.swift
│   │   └── WeatherService.swift
│   ├── ViewModels/
│   │   └── WeatherViewModel.swift
│   ├── Views/
│   │   ├── CurrentWeatherCell.swift
│   │   ├── HourlyForecastCell.swift
│   │   ├── DailyForecastCell.swift
│   │   ├── SectionHeaderView.swift
│   │   └── GradientView.swift
│   └── ViewControllers/
│       └── WeatherViewController.swift
└── Assets.xcassets/
    └── (empty, icons loaded from API)
```

---

### Task 1: Project Scaffolding with XcodeGen

**Files:**
- Create: `WeatherApp/project.yml`
- Create: `WeatherApp/WeatherApp/Info.plist`
- Create: `WeatherApp/WeatherApp/Assets.xcassets/Contents.json`
- Create: `WeatherApp/WeatherApp/Assets.xcassets/AccentColor.colorset/Contents.json`

- [ ] **Step 1: Create project.yml**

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

- [ ] **Step 2: Create Info.plist**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$(PRODUCT_NAME)</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>UIApplicationSceneManifest</key>
    <dict>
        <key>UIApplicationSupportsMultipleScenes</key>
        <false/>
        <key>UISceneConfigurations</key>
        <dict>
            <key>UIWindowSceneSessionRoleApplication</key>
            <array>
                <dict>
                    <key>UISceneConfigurationName</key>
                    <string>Default Configuration</string>
                    <key>UISceneDelegateClassName</key>
                    <string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
                </dict>
            </array>
        </dict>
    </dict>
    <key>UILaunchScreen</key>
    <dict/>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
    </array>
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>Для отображения погоды в вашем текущем местоположении</string>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
</dict>
</plist>
```

- [ ] **Step 3: Create Assets.xcassets**

`WeatherApp/WeatherApp/Assets.xcassets/Contents.json`:
```json
{
  "info": { "version": 1, "author": "xcode" }
}
```

`WeatherApp/WeatherApp/Assets.xcassets/AccentColor.colorset/Contents.json`:
```json
{
  "colors": [{ "idiom": "universal" }],
  "info": { "version": 1, "author": "xcode" }
}
```

- [ ] **Step 4: Commit**

```bash
git add project.yml WeatherApp/Info.plist WeatherApp/Assets.xcassets
git commit -m "chore: scaffold Xcode project with XcodeGen"
```

---

### Task 2: App Entry Points (AppDelegate + SceneDelegate)

**Files:**
- Create: `WeatherApp/WeatherApp/App/AppDelegate.swift`
- Create: `WeatherApp/WeatherApp/App/SceneDelegate.swift`

- [ ] **Step 1: Create AppDelegate.swift**

```swift
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}
```

- [ ] **Step 2: Create SceneDelegate.swift**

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
        let window = UIWindow(windowScene: windowScene)
        let weatherVC = WeatherViewController()
        window.rootViewController = weatherVC
        window.makeKeyAndVisible()
        self.window = window
    }
}
```

- [ ] **Step 3: Generate Xcode project and verify it builds**

```bash
cd WeatherApp && xcodegen generate
xcodebuild -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 15' build 2>&1 | tail -5
```

Expected: Build may fail because `WeatherViewController` doesn't exist yet. That's OK — we verify project generation works.

- [ ] **Step 4: Commit**

```bash
git add WeatherApp/App/
git commit -m "feat: add AppDelegate and SceneDelegate entry points"
```

---

### Task 3: Weather API Models

**Files:**
- Create: `WeatherApp/WeatherApp/Models/WeatherModels.swift`

- [ ] **Step 1: Create WeatherModels.swift**

These structs decode both `/current.json` and `/forecast.json` responses from weatherapi.com.

```swift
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
```

- [ ] **Step 2: Verify build**

```bash
cd WeatherApp && xcodegen generate
xcodebuild -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 15' build 2>&1 | tail -5
```

Expected: may still fail due to missing WeatherViewController, but Models should compile.

- [ ] **Step 3: Commit**

```bash
git add WeatherApp/Models/
git commit -m "feat: add Codable weather API models"
```

---

### Task 4: Location Service

**Files:**
- Create: `WeatherApp/WeatherApp/Services/LocationService.swift`

- [ ] **Step 1: Create LocationService.swift**

```swift
import CoreLocation

final class LocationService: NSObject {

    /// Moscow coordinates as fallback.
    static let defaultLatitude: Double = 55.7558
    static let defaultLongitude: Double = 37.6173

    private let manager = CLLocationManager()
    private var completion: ((Double, Double) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Requests location. Calls completion with coordinates (user's or Moscow fallback).
    func requestLocation(completion: @escaping (Double, Double) -> Void) {
        self.completion = completion

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            completion(Self.defaultLatitude, Self.defaultLongitude)
        }
    }
}

extension LocationService: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else {
            completion?(Self.defaultLatitude, Self.defaultLongitude)
            return
        }
        completion?(location.coordinate.latitude, location.coordinate.longitude)
        completion = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        completion?(Self.defaultLatitude, Self.defaultLongitude)
        completion = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            completion?(Self.defaultLatitude, Self.defaultLongitude)
            completion = nil
        default:
            break
        }
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/Services/LocationService.swift
git commit -m "feat: add location service with fallback to Moscow"
```

---

### Task 5: Weather Service (Networking)

**Files:**
- Create: `WeatherApp/WeatherApp/Services/WeatherService.swift`

- [ ] **Step 1: Create WeatherService.swift**

```swift
import Foundation

enum WeatherError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL запроса"
        case .networkError(let error):
            return "Ошибка сети: \(error.localizedDescription)"
        case .decodingError:
            return "Ошибка обработки данных"
        case .httpError(let code):
            return "Ошибка сервера: \(code)"
        }
    }
}

final class WeatherService {

    private let apiKey = "fa8b3df74d4042b9aa7135114252304"
    private let baseURL = "http://api.weatherapi.com/v1"
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    /// Fetches current weather for given coordinates.
    func fetchCurrentWeather(lat: Double, lon: Double, completion: @escaping (Result<CurrentWeatherResponse, WeatherError>) -> Void) {
        let urlString = "\(baseURL)/current.json?key=\(apiKey)&q=\(lat),\(lon)"
        fetch(urlString: urlString, completion: completion)
    }

    /// Fetches 3-day forecast for given coordinates.
    func fetchForecast(lat: Double, lon: Double, completion: @escaping (Result<ForecastResponse, WeatherError>) -> Void) {
        let urlString = "\(baseURL)/forecast.json?key=\(apiKey)&q=\(lat),\(lon)&days=3"
        fetch(urlString: urlString, completion: completion)
    }

    private func fetch<T: Decodable>(urlString: String, completion: @escaping (Result<T, WeatherError>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            return
        }

        session.dataTask(with: url) { [decoder] data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(.networkError(error))) }
                return
            }

            if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                DispatchQueue.main.async { completion(.failure(.httpError(httpResponse.statusCode))) }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async { completion(.failure(.networkError(URLError(.badServerResponse)))) }
                return
            }

            do {
                let result = try decoder.decode(T.self, from: data)
                DispatchQueue.main.async { completion(.success(result)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(.decodingError(error))) }
            }
        }.resume()
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/Services/WeatherService.swift
git commit -m "feat: add weather API service with current and forecast endpoints"
```

---

### Task 6: WeatherViewModel

**Files:**
- Create: `WeatherApp/WeatherApp/ViewModels/WeatherViewModel.swift`

- [ ] **Step 1: Create WeatherViewModel.swift**

```swift
import Foundation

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

        locationService.requestLocation { [weak self] lat, lon in
            self?.fetchWeatherData(lat: lat, lon: lon)
        }
    }

    private func fetchWeatherData(lat: Double, lon: Double) {
        weatherService.fetchForecast(lat: lat, lon: lon) { [weak self] result in
            switch result {
            case .success(let response):
                let hourly = self?.buildHourlyForecast(from: response.forecast.forecastday) ?? []
                let data = WeatherData(
                    location: response.location,
                    current: response.current,
                    hourlyForecast: hourly,
                    dailyForecast: response.forecast.forecastday
                )
                self?.state = .loaded(data)

            case .failure(let error):
                self?.state = .error(error.localizedDescription)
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
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/ViewModels/
git commit -m "feat: add WeatherViewModel with state management and hourly filtering"
```

---

### Task 7: GradientView (Background)

**Files:**
- Create: `WeatherApp/WeatherApp/Views/GradientView.swift`

- [ ] **Step 1: Create GradientView.swift**

```swift
import UIKit

final class GradientView: UIView {

    override class var layerClass: AnyClass { CAGradientLayer.self }

    private var gradientLayer: CAGradientLayer { layer as! CAGradientLayer }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGradient()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGradient() {
        gradientLayer.colors = [
            UIColor(red: 0.10, green: 0.15, blue: 0.35, alpha: 1.0).cgColor,
            UIColor(red: 0.20, green: 0.30, blue: 0.55, alpha: 1.0).cgColor,
            UIColor(red: 0.30, green: 0.45, blue: 0.70, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/Views/GradientView.swift
git commit -m "feat: add gradient background view"
```

---

### Task 8: CurrentWeatherCell

**Files:**
- Create: `WeatherApp/WeatherApp/Views/CurrentWeatherCell.swift`

- [ ] **Step 1: Create CurrentWeatherCell.swift**

```swift
import UIKit

final class CurrentWeatherCell: UICollectionViewCell {

    static let reuseID = "CurrentWeatherCell"

    private let cityLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 32, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let temperatureLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 72, weight: .thin)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let conditionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.9)
        label.textAlignment = .center
        return label
    }()

    private let detailsLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.7)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [cityLabel, temperatureLabel, conditionLabel, detailsLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 4
        stack.setCustomSpacing(8, after: conditionLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -20)
        ])
    }

    func configure(location: WeatherLocation, current: CurrentWeather) {
        cityLabel.text = location.name
        temperatureLabel.text = "\(Int(current.tempC))°"
        conditionLabel.text = current.condition.text
        detailsLabel.text = "Ощущается как \(Int(current.feelslikeC))°  |  Влажность \(current.humidity)%  |  Ветер \(Int(current.windKph)) км/ч"
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/Views/CurrentWeatherCell.swift
git commit -m "feat: add current weather cell"
```

---

### Task 9: HourlyForecastCell

**Files:**
- Create: `WeatherApp/WeatherApp/Views/HourlyForecastCell.swift`

- [ ] **Step 1: Create HourlyForecastCell.swift**

```swift
import UIKit

final class HourlyForecastCell: UICollectionViewCell {

    static let reuseID = "HourlyForecastCell"

    private let hourLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iv.widthAnchor.constraint(equalToConstant: 32),
            iv.heightAnchor.constraint(equalToConstant: 32)
        ])
        return iv
    }()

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
        iconImageView.image = nil
    }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [hourLabel, iconImageView, tempLabel])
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

    func configure(hour: HourWeather, isNow: Bool) {
        hourLabel.text = isNow ? "Сейчас" : hour.hourString
        tempLabel.text = "\(Int(hour.tempC))°"
        loadIcon(from: hour.condition.iconURL)
    }

    private func loadIcon(from url: URL?) {
        guard let url = url else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self?.iconImageView.image = image
            }
        }.resume()
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/Views/HourlyForecastCell.swift
git commit -m "feat: add hourly forecast cell with icon loading"
```

---

### Task 10: DailyForecastCell

**Files:**
- Create: `WeatherApp/WeatherApp/Views/DailyForecastCell.swift`

- [ ] **Step 1: Create DailyForecastCell.swift**

```swift
import UIKit

final class DailyForecastCell: UICollectionViewCell {

    static let reuseID = "DailyForecastCell"

    private let dayLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        return label
    }()

    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iv.widthAnchor.constraint(equalToConstant: 28),
            iv.heightAnchor.constraint(equalToConstant: 28)
        ])
        return iv
    }()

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
        iconImageView.image = nil
    }

    private func setupUI() {
        dayLabel.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        minTempLabel.translatesAutoresizingMaskIntoConstraints = false
        maxTempLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(dayLabel)
        contentView.addSubview(iconImageView)
        contentView.addSubview(minTempLabel)
        contentView.addSubview(maxTempLabel)
        contentView.addSubview(separatorView)

        NSLayoutConstraint.activate([
            dayLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            dayLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            dayLabel.widthAnchor.constraint(equalToConstant: 120),

            iconImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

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

    func configure(forecastDay: ForecastDay, isToday: Bool) {
        if isToday {
            dayLabel.text = "Сегодня"
        } else {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "ru_RU")
            formatter.dateFormat = "yyyy-MM-dd"
            if let date = formatter.date(from: forecastDay.date) {
                formatter.dateFormat = "EEEE"
                dayLabel.text = formatter.string(from: date).capitalized
            } else {
                dayLabel.text = forecastDay.date
            }
        }

        minTempLabel.text = "\(Int(forecastDay.day.mintempC))°"
        maxTempLabel.text = "\(Int(forecastDay.day.maxtempC))°"
        loadIcon(from: forecastDay.day.condition.iconURL)
    }

    private func loadIcon(from url: URL?) {
        guard let url = url else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self?.iconImageView.image = image
            }
        }.resume()
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/Views/DailyForecastCell.swift
git commit -m "feat: add daily forecast cell with day name formatting"
```

---

### Task 11: SectionHeaderView

**Files:**
- Create: `WeatherApp/WeatherApp/Views/SectionHeaderView.swift`

- [ ] **Step 1: Create SectionHeaderView.swift**

```swift
import UIKit

final class SectionHeaderView: UICollectionReusableView {

    static let reuseID = "SectionHeaderView"

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .white.withAlphaComponent(0.6)
        return label
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        return view
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        separatorView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(separatorView)
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            separatorView.topAnchor.constraint(equalTo: topAnchor),
            separatorView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            separatorView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5),

            titleLabel.topAnchor.constraint(equalTo: separatorView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])
    }

    func configure(title: String) {
        titleLabel.text = title.uppercased()
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add WeatherApp/Views/SectionHeaderView.swift
git commit -m "feat: add section header view"
```

---

### Task 12: WeatherViewController

**Files:**
- Create: `WeatherApp/WeatherApp/ViewControllers/WeatherViewController.swift`

- [ ] **Step 1: Create WeatherViewController.swift**

```swift
import UIKit

final class WeatherViewController: UIViewController {

    // MARK: - Sections

    private enum Section: Int, CaseIterable {
        case current, hourly, daily
    }

    // MARK: - Properties

    private let viewModel = WeatherViewModel()
    private var weatherData: WeatherData?

    // MARK: - UI

    private let gradientView = GradientView()

    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: createLayout())
        cv.backgroundColor = .clear
        cv.dataSource = self
        cv.showsVerticalScrollIndicator = false
        cv.register(CurrentWeatherCell.self, forCellWithReuseIdentifier: CurrentWeatherCell.reuseID)
        cv.register(HourlyForecastCell.self, forCellWithReuseIdentifier: HourlyForecastCell.reuseID)
        cv.register(DailyForecastCell.self, forCellWithReuseIdentifier: DailyForecastCell.reuseID)
        cv.register(
            SectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: SectionHeaderView.reuseID
        )
        return cv
    }()

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Повторить", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        button.layer.cornerRadius = 12
        button.isHidden = true
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        viewModel.loadWeather()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Setup

    private func setupUI() {
        [gradientView, collectionView, loadingIndicator, errorLabel, retryButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            gradientView.topAnchor.constraint(equalTo: view.topAnchor),
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gradientView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            retryButton.widthAnchor.constraint(equalToConstant: 160),
            retryButton.heightAnchor.constraint(equalToConstant: 44)
        ])

        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.applyState(state)
        }
    }

    // MARK: - State

    private func applyState(_ state: ViewState) {
        switch state {
        case .loading:
            loadingIndicator.startAnimating()
            collectionView.isHidden = true
            errorLabel.isHidden = true
            retryButton.isHidden = true

        case .loaded(let data):
            loadingIndicator.stopAnimating()
            collectionView.isHidden = false
            errorLabel.isHidden = true
            retryButton.isHidden = true
            weatherData = data
            collectionView.reloadData()

        case .error(let message):
            loadingIndicator.stopAnimating()
            collectionView.isHidden = true
            errorLabel.isHidden = false
            errorLabel.text = message
            retryButton.isHidden = false
        }
    }

    @objc private func retryTapped() {
        viewModel.loadWeather()
    }

    // MARK: - Layout

    private func createLayout() -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { [weak self] sectionIndex, environment in
            guard let section = Section(rawValue: sectionIndex) else { return nil }
            switch section {
            case .current:
                return self?.createCurrentSection()
            case .hourly:
                return self?.createHourlySection()
            case .daily:
                return self?.createDailySection()
            }
        }
    }

    private func createCurrentSection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(180)
        ))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(180)
        ), subitems: [item])
        return NSCollectionLayoutSection(group: group)
    }

    private func createHourlySection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(
            widthDimension: .absolute(64),
            heightDimension: .estimated(100)
        ))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: .init(
            widthDimension: .absolute(64),
            heightDimension: .estimated(100)
        ), subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuous
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 8, trailing: 12)
        section.interGroupSpacing = 4

        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(32))
        let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
        section.boundarySupplementaryItems = [header]

        return section
    }

    private func createDailySection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(48)
        ))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: .init(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(48)
        ), subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 16, trailing: 0)

        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(32))
        let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
        section.boundarySupplementaryItems = [header]

        return section
    }
}

// MARK: - UICollectionViewDataSource

extension WeatherViewController: UICollectionViewDataSource {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        weatherData == nil ? 0 : Section.allCases.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guard let data = weatherData, let s = Section(rawValue: section) else { return 0 }
        switch s {
        case .current: return 1
        case .hourly: return data.hourlyForecast.count
        case .daily: return data.dailyForecast.count
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let data = weatherData, let section = Section(rawValue: indexPath.section) else {
            return UICollectionViewCell()
        }

        switch section {
        case .current:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CurrentWeatherCell.reuseID, for: indexPath) as! CurrentWeatherCell
            cell.configure(location: data.location, current: data.current)
            return cell

        case .hourly:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: HourlyForecastCell.reuseID, for: indexPath) as! HourlyForecastCell
            let hour = data.hourlyForecast[indexPath.item]
            cell.configure(hour: hour, isNow: indexPath.item == 0)
            return cell

        case .daily:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DailyForecastCell.reuseID, for: indexPath) as! DailyForecastCell
            let day = data.dailyForecast[indexPath.item]
            cell.configure(forecastDay: day, isToday: indexPath.item == 0)
            return cell
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: SectionHeaderView.reuseID,
            for: indexPath
        ) as! SectionHeaderView

        if let section = Section(rawValue: indexPath.section) {
            switch section {
            case .current: break
            case .hourly: header.configure(title: "Почасовой прогноз")
            case .daily: header.configure(title: "Прогноз на 3 дня")
            }
        }
        return header
    }
}
```

- [ ] **Step 2: Generate project and verify full build**

```bash
cd WeatherApp && xcodegen generate
xcodebuild -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 15' build 2>&1 | tail -10
```

Expected: BUILD SUCCEEDED

- [ ] **Step 3: Commit**

```bash
git add WeatherApp/ViewControllers/
git commit -m "feat: add WeatherViewController with compositional layout and state handling"
```

---

### Task 13: Final Build Verification & Cleanup

- [ ] **Step 1: Full clean build**

```bash
cd WeatherApp && xcodegen generate
xcodebuild clean build -project WeatherApp.xcodeproj -scheme WeatherApp -destination 'platform=iOS Simulator,name=iPhone 15' 2>&1 | tail -10
```

Expected: BUILD SUCCEEDED with zero warnings ideally.

- [ ] **Step 2: Final commit**

```bash
git add -A
git commit -m "chore: finalize weather app project"
```
