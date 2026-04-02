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
