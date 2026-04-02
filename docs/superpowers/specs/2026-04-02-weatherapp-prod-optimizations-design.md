# WeatherApp — Production Optimizations Design Spec

## Overview

Оптимизация WeatherApp для production-ready состояния. Инкрементальный рефакторинг существующего MVVM + UIKit приложения без добавления внешних зависимостей.

**Scope:** один экран, без офлайн-режима, без accessibility/локализации, без CI/CD.

---

## 1. Dependency Injection через протоколы

### Цель
Развязать компоненты для тестируемости и подменяемости зависимостей.

### Протоколы

```swift
protocol WeatherServiceProtocol {
    func fetchForecast(lat: Double, lon: Double) async throws -> ForecastResponse
}

protocol LocationServiceProtocol {
    func requestLocation() async -> CLLocation?
    func reverseGeocode(_ location: CLLocation) async -> String?
}

protocol ImageLoaderProtocol {
    func loadImage(from url: URL) async -> UIImage?
}
```

### Изменения

- `WeatherService`, `LocationService`, `ImageLoader` подписываются на соответствующие протоколы без изменения логики.
- `WeatherViewModel` принимает зависимости через `init(weatherService:locationService:)`.
- `ImageLoaderProtocol` инжектируется в ячейки через метод `configure()`.
- `SceneDelegate` — composition root: создаёт сервисы и передаёт в ViewModel/ViewController.

### Что не меняется
Вся бизнес-логика, UI, структура файлов остаются прежними.

---

## 2. Безопасность API-ключа через xcconfig

### Цель
Убрать захардкоженный API-ключ из исходного кода и git-истории.

### Решение

1. Файл `WeatherApp/Configuration/Secrets.xcconfig`:
   ```
   WEATHER_API_KEY = fa8b3df74d4042b9aa7135114252304
   ```

2. Файл `WeatherApp/Configuration/Secrets.xcconfig.example`:
   ```
   WEATHER_API_KEY = YOUR_API_KEY_HERE
   ```

3. `Secrets.xcconfig` добавляется в `.gitignore`.

4. В `Info.plist` добавляется ключ:
   ```xml
   <key>WeatherAPIKey</key>
   <string>$(WEATHER_API_KEY)</string>
   ```

5. `WeatherService` читает ключ из Bundle:
   ```swift
   private let apiKey: String = {
       guard let key = Bundle.main.infoDictionary?["WeatherAPIKey"] as? String,
             !key.isEmpty, key != "YOUR_API_KEY_HERE" else {
           fatalError("WeatherAPIKey not configured in Secrets.xcconfig")
       }
       return key
   }()
   ```

6. `project.yml` обновляется для подключения xcconfig.

---

## 3. Абстракция аналитики

### Цель
Подготовить инфраструктуру для аналитики без привязки к конкретному провайдеру.

### Протокол и события

```swift
protocol AnalyticsServiceProtocol {
    func track(event: AnalyticsEvent)
}

enum AnalyticsEvent {
    case weatherLoaded(city: String)
    case weatherFailed(error: String)
    case retryTapped
    case locationPermissionGranted
    case locationPermissionDenied
}
```

### Реализация

- `ConsoleAnalyticsService` — логирует события через `os_log` (для дебага/разработки).
- В проде заменяется на Firebase/Amplitude/свой бэкенд без изменения остального кода.

### Интеграция

- `AnalyticsServiceProtocol` инжектируется в `WeatherViewModel` через `init`.
- Вызовы `track()` в ключевых точках ViewModel: успешная загрузка, ошибка, retry, результат запроса геолокации.

---

## 4. Тестирование — Unit + UI тесты

### Цель
Покрыть тестами критичные пути приложения.

### Unit-тесты (таргет `WeatherAppTests`)

**WeatherViewModel тесты:**
- Mock-сервис возвращает данные → состояние `.loaded` с корректными данными
- Mock-сервис бросает ошибку → состояние `.error` с сообщением
- Отказ геолокации (mock возвращает `nil`) → используются координаты Москвы
- Проверка что нужные аналитические события трекаются

**WeatherService тесты:**
- Подмена `URLSession` через кастомный `URLProtocol` — мок HTTP-ответов
- Успешный ответ → корректный `ForecastResponse`
- Ошибка сети → `WeatherError.networkError`
- Невалидный JSON → `WeatherError.decodingError`
- HTTP 4xx/5xx → `WeatherError.serverError`

**Модели тесты:**
- Декодирование JSON → корректные значения полей
- `WeatherCondition.iconURL`: проверка схемы https и замены 64→128
- `HourWeather.hourString`: извлечение часа из строки времени

### UI-тесты (таргет `WeatherAppUITests`)

**Сценарии:**
1. Happy path — приложение запускается, отображаются город, температура, секции прогнозов
2. Ошибка — отображается сообщение об ошибке и кнопка "Повторить"
3. Retry — нажатие на "Повторить" инициирует повторную загрузку

**Требование:** добавить `accessibilityIdentifier` на коллекцию, лейбл ошибки, кнопку retry, индикатор загрузки.

---

## 5. Улучшения сервисного слоя

### 5.1 NetworkMonitor

Обёртка над `NWPathMonitor` для проверки доступности сети.

```swift
protocol NetworkMonitorProtocol {
    var isConnected: Bool { get }
}
```

- Инжектируется в `WeatherViewModel`.
- Перед запросом проверяется `isConnected` — при отсутствии сети сразу показывается "Нет подключения к интернету" без ожидания таймаута URLSession.

### 5.2 Расширение WeatherError

Добавить кейсы:
- `.noConnection` — нет сети (из NetworkMonitor)
- `.apiLimitExceeded` — HTTP 429

Все кейсы имеют локализованные описания на русском.

### 5.3 LocationService — fix continuation

Устранить потенциальную утечку `CheckedContinuation` при edge-cases (например, `didFailWithError` до сохранения continuation). Гарантировать единоразовый resume.

### 5.4 ImageLoader — лимит кэша

Ограничить размер in-memory кэша (лимит ~50 записей). При превышении вытеснять самые старые записи. Предотвращает неограниченный рост потребления памяти.

---

## 6. Улучшения UI-слоя

### 6.1 WeatherIconView

Переиспользуемый `UIView`-подкласс, инкапсулирующий:
- Загрузку иконки через `ImageLoaderProtocol`
- Управление и отмену `Task` при reuse
- Placeholder на время загрузки

Используется в `HourlyForecastCell` и `DailyForecastCell` вместо дублирования кода.

### 6.2 DateFormatter кэширование

В `DailyForecastCell` вынести `DateFormatter` в `static let` свойство. DateFormatter — дорогой объект, не должен создаваться при каждом вызове `configure()`.

### 6.3 Pull-to-refresh

Добавить `UIRefreshControl` на `UICollectionView`. При pull-down вызывается `viewModel.loadWeather()`. Позволяет обновить данные жестом.

### 6.4 Типобезопасная регистрация ячеек

Расширение `UICollectionView`:
```swift
extension UICollectionView {
    func register<T: UICollectionViewCell>(_ cellType: T.Type) {
        register(cellType, forCellWithReuseIdentifier: String(describing: cellType))
    }
    
    func dequeue<T: UICollectionViewCell>(_ cellType: T.Type, for indexPath: IndexPath) -> T {
        dequeueReusableCell(withReuseIdentifier: String(describing: cellType), for: indexPath) as! T
    }
}
```

Убирает строковые `reuseIdentifier` из кода.

---

## Порядок реализации (инкрементальный)

1. DI через протоколы (фундамент для всего остального)
2. API-ключ через xcconfig (безопасность)
3. Улучшения сервисов (NetworkMonitor, ошибки, fix continuation, кэш)
4. Улучшения UI (WeatherIconView, DateFormatter, pull-to-refresh, типобезопасные ячейки)
5. Абстракция аналитики
6. Unit-тесты (используют DI-протоколы для мокирования)
7. UI-тесты (accessibilityIdentifier уже добавлены в п.4)

Каждый шаг оставляет приложение в рабочем состоянии.
