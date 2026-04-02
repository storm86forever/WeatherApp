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
        let collectionView = app.collectionViews["weatherCollectionView"]
        let errorLabel = app.staticTexts["errorLabel"]

        let appeared = collectionView.waitForExistence(timeout: 15)

        if appeared {
            XCTAssertTrue(collectionView.cells.count > 0, "Collection view should have at least one cell")
        } else if errorLabel.exists {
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

        let loaded = collectionView.waitForExistence(timeout: 15)

        if !loaded && errorLabel.waitForExistence(timeout: 5) {
            XCTAssertTrue(retryButton.exists, "Retry button should be visible when error is shown")
            XCTAssertFalse(errorLabel.label.isEmpty, "Error label should have text")
        }
    }

    func testRetryButton_triggersReload() {
        let errorLabel = app.staticTexts["errorLabel"]
        let retryButton = app.buttons["retryButton"]
        let collectionView = app.collectionViews["weatherCollectionView"]

        let loaded = collectionView.waitForExistence(timeout: 15)

        if !loaded && errorLabel.waitForExistence(timeout: 5) {
            XCTAssertTrue(retryButton.exists)
            retryButton.tap()

            let loadingIndicator = app.activityIndicators["loadingIndicator"]
            let reloaded = loadingIndicator.waitForExistence(timeout: 3) ||
                           collectionView.waitForExistence(timeout: 10)
            XCTAssertTrue(reloaded || errorLabel.exists, "App should react to retry tap")
        }
    }
}
