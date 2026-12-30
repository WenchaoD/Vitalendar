import XCTest
@testable import FSCalendarHealth

final class DayTextTests: XCTestCase {

    private let calendar = Calendar.gregorian(in: "America/Los_Angeles")
    private lazy var stepData = SimulatedStepData(calendar: calendar)
    private lazy var store = stepData.makeStore()

    func testMissingDayHasWordsAndNoNumber() {
        for day in [5, 6, 17, 24] {
            let text = text(day)
            XCTAssertEqual(text.value, "No data")
            XCTAssertEqual(text.spokenValue, "No data")
            XCTAssertNil(text.unit)
            XCTAssertNil(text.arrival)
            XCTAssertEqual(text.readings, [])
        }
    }

    func testZeroDaySaysZeroSteps() {
        for day in [9, 21] {
            let text = text(day)
            XCTAssertEqual(text.value, "0")
            XCTAssertEqual(text.spokenValue, "0 steps")
            XCTAssertEqual(text.arrival, "On time")
            XCTAssertEqual(text.readings.count, 1)
        }
    }

    func testMissingAndZeroDaysAreExplained() {
        XCTAssertNotNil(text(5).note)
        XCTAssertNotNil(text(9).note)
        XCTAssertNotEqual(text(5).note, text(9).note)
        XCTAssertNil(text(1).note)
    }

    func testLateDaySaysHowLateAndListsItsReadings() {
        store.add(stepData.lateBatch)
        let text = text(17)
        XCTAssertEqual(text.date, "Tuesday, November 17")
        XCTAssertEqual(text.value, "7,545")
        XCTAssertEqual(text.unit, "steps")
        XCTAssertEqual(text.arrival, "3 days late")
        XCTAssertEqual(text.spokenValue, "7,545 steps, 3 days late")
        XCTAssertEqual(text.readings.map(\.steps), ["3,180", "4,365"])
    }

    func testDayOutsideTheDataIsNotCalledMissing() {
        XCTAssertEqual(DayText(date: calendar.date(2026, 10, 31), in: store).value, "Not covered")
    }

    private func text(_ day: Int) -> DayText {
        DayText(date: calendar.date(2026, 11, day), in: store)
    }
}
