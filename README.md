# WeatherApp

iOS-приложение для отображения текущей погоды, почасового и 3-дневного прогноза с использованием [WeatherAPI.com](https://www.weatherapi.com/).

## Скриншот

Приложение отображает текущую погоду, почасовой прогноз с горизонтальной прокруткой и прогноз на 3 дня.

## Архитектура

**MVVM** с UIKit и программной вёрсткой (без Storyboards/XIBs).

```
SceneDelegate (Composition Root)
    └── WeatherViewController
            └── WeatherViewModel
                    ├── WeatherService (API)
                    ├── LocationService (CoreLocation)
                    ├── NetworkMonitor (NWPathMonitor)
                    └── ConsoleAnalyticsService
```

### Ключевые решения

- **Dependency Injection** через протоколы и инициализаторы — все сервисы подменяемы для тестирования
- **Swift Concurrency** — async/await, @MainActor, Actor (ImageLoader)
- **UICollectionViewCompositionalLayout** + **DiffableDataSource** — три секции с разными layouts
- **Абстракция аналитики** — протокол `AnalyticsServiceProtocol`, готов к подключению любого провайдера

## Стек

| Компонент | Технология |
|-----------|------------|
| UI | UIKit, CompositionalLayout, DiffableDataSource |
| Архитектура | MVVM |
| Сеть | URLSession, async/await |
| Геолокация | CoreLocation |
| Мониторинг сети | Network (NWPathMonitor) |
| Кэширование изображений | Actor-based ImageLoader с LRU (50 записей) |
| Сборка | XcodeGen |
| Тесты | XCTest, XCUITest |

## Требования

- iOS 15.0+
- Xcode 15.0+
- Swift 5.0

## Установка

1. Клонируйте репозиторий:
   ```bash
   git clone https://github.com/storm86forever/WeatherApp.git
   cd WeatherApp
   ```

2. Настройте API-ключ:
   ```bash
   cp WeatherApp/WeatherApp/Configuration/Secrets.xcconfig.example WeatherApp/WeatherApp/Configuration/Secrets.xcconfig
   ```
   Откройте `Secrets.xcconfig` и замените `YOUR_API_KEY_HERE` на ваш ключ от [WeatherAPI.com](https://www.weatherapi.com/).

3. Сгенерируйте Xcode-проект:
   ```bash
   cd WeatherApp
   xcodegen generate
   ```

4. Откройте `WeatherApp.xcodeproj` и запустите на симуляторе.

## Структура проекта

```
WeatherApp/
├── App/                    # AppDelegate, SceneDelegate (composition root)
├── Models/                 # Decodable-модели API (ForecastResponse, etc.)
├── Protocols/              # Протоколы сервисов для DI
├── Services/               # WeatherService, LocationService, ImageLoader, NetworkMonitor, Analytics
├── ViewModels/             # WeatherViewModel (состояние, бизнес-логика)
├── ViewControllers/        # WeatherViewController (CompositionalLayout, DiffableDataSource)
├── Views/                  # Ячейки (Current, Hourly, Daily), WeatherIconView, GradientView
├── Extensions/             # UICollectionView+Dequeue
└── Configuration/          # Secrets.xcconfig
```

## Тестирование

```bash
# Unit-тесты (16 тестов)
xcodebuild test -project WeatherApp.xcodeproj -scheme WeatherApp \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:WeatherAppTests CODE_SIGNING_ALLOWED=NO

# UI-тесты
xcodebuild test -project WeatherApp.xcodeproj -scheme WeatherApp \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:WeatherAppUITests CODE_SIGNING_ALLOWED=NO
```

### Покрытие тестами

- **WeatherViewModelTests** (7) — загрузка, ошибки, отсутствие сети, отказ геолокации, аналитика, retry
- **WeatherServiceTests** (4) — успешный ответ, HTTP 500, HTTP 429, невалидный JSON
- **WeatherModelsTests** (5) — декодирование JSON, iconURL (https, 128x128), hourString
- **WeatherAppUITests** (3) — happy path, error state, retry

## Особенности

- **Pull-to-refresh** — обновление данных жестом
- **Автоопределение геолокации** — с fallback на Москву при отказе
- **Проверка сети** — мгновенное сообщение "Нет подключения к интернету" без ожидания таймаута
- **Безопасный API-ключ** — хранится в xcconfig, не попадает в git
- **Кэш изображений** — actor-based с дедупликацией in-flight запросов и LRU-вытеснением
