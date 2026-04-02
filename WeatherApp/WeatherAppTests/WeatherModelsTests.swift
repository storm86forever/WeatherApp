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
