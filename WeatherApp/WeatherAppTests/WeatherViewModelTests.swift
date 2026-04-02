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
