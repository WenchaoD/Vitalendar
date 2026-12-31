import XCTest

/// Drives the running app, to check that the screen says what the data says.
final class CalendarUITests: XCTestCase {

    private let app = XCUIApplication()

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app.launch()
    }

    func testMissingZeroAndCountedDaysReadDifferently() {
        XCTAssertEqual(value(of: "Thursday, November 5"), "No data")
        XCTAssertEqual(value(of: "Monday, November 9"), "0 steps")
        XCTAssertEqual(value(of: "Saturday, November 7"), "10,452 steps")
    }

    func testLateUploadFillsTheMissingDayAndCountsOnce() {
        XCTAssertEqual(value(of: "Tuesday, November 17"), "No data")
        XCTAssertTrue(element("7,336 steps a day").exists, "average of 26 days")

        app.buttons["Sync late data"].tap()
        XCTAssertEqual(value(of: "Tuesday, November 17"), "7,545 steps, 3 days late")
        XCTAssertEqual(value(of: "Friday, November 20"), "6,128 steps", "the day the upload arrived")
        XCTAssertTrue(element("7,343 steps a day").exists, "average of 27 days")

        app.buttons["Sync late data"].tap()
        XCTAssertEqual(value(of: "Tuesday, November 17"), "7,545 steps, 3 days late")
        XCTAssertTrue(element("7,343 steps a day").exists, "average of 27 days")
    }

    func testTappingADayShowsItsReadings() {
        day("Monday, November 9").tap()
        XCTAssertTrue(app.staticTexts["A reading arrived, and it says 0. This day counts toward the average."].exists)
        day("Thursday, November 5").tap()
        XCTAssertTrue(element("No data").exists)
    }

    func testMonthOutsideTheDataIsNotShownAsMissing() {
        app.buttons["Previous month"].tap()
        XCTAssertTrue(element("Not covered").waitForExistence(timeout: 2))
        XCTAssertFalse(app.buttons["Previous month"].isEnabled)
        XCTAssertTrue(app.buttons["Simulated data"].exists)

        app.buttons["Go to November 2026"].tap()
        XCTAssertTrue(element("7,336 steps a day").waitForExistence(timeout: 2))
    }

    func testBothSheetsSayTheDataIsSimulated() {
        app.buttons["Simulated data"].tap()
        XCTAssertTrue(app.staticTexts["Every number here is simulated"].waitForExistence(timeout: 2))
        // The label of the system close button starts with a small letter on iOS 27.
        app.buttons.matching(NSPredicate(format: "label ==[c] 'close'")).firstMatch.tap()

        app.buttons["Not synced yet. 26 readings so far."].tap()
        XCTAssertTrue(app.staticTexts["Simulated uploads for November 2026, newest first."].waitForExistence(timeout: 2))
    }

    private func element(_ label: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    private func day(_ label: String) -> XCUIElement {
        app.collectionViews.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    private func value(of label: String) -> String? {
        day(label).value as? String
    }
}
