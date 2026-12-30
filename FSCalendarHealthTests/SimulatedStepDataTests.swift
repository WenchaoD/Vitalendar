import XCTest
@testable import FSCalendarHealth

final class SimulatedStepDataTests: XCTestCase {

    private let calendar = Calendar.gregorian(in: "America/Los_Angeles")
    private lazy var store = SimulatedStepData(calendar: calendar).makeStore()

    func testStoreKeepsEveryDailyValue() {
        for (index, steps) in SimulatedStepData.dailySteps.enumerated() {
            let expected = steps.map(DayEntry.steps) ?? .missing
            XCTAssertEqual(store.entry(on: date(2026, 11, index + 1)), expected, "November \(index + 1)")
        }
    }

    func testDaysWithoutDataAreMissing() {
        for day in [5, 6, 17, 24] {
            XCTAssertEqual(store.entry(on: date(2026, 11, day)), .missing, "November \(day)")
        }
    }

    func testRecordedZeroIsNotMissing() {
        for day in [9, 21] {
            XCTAssertEqual(store.entry(on: date(2026, 11, day)), .steps(0), "November \(day)")
        }
    }

    func testFirstAndLastDaysAreInsideTheRange() {
        XCTAssertEqual(store.entry(on: date(2026, 11, 1)), .steps(6240))
        XCTAssertEqual(store.entry(on: date(2026, 11, 30)), .steps(7196))
    }

    func testDaysNextToTheRangeAreOutsideIt() {
        XCTAssertEqual(store.entry(on: date(2026, 10, 31)), .outsideRange)
        XCTAssertEqual(store.entry(on: date(2026, 12, 1)), .outsideRange)
    }

    func testSameMonthInAnotherYearIsOutsideTheRange() {
        XCTAssertEqual(store.entry(on: date(2025, 11, 5)), .outsideRange)
    }

    func testLateBatchFillsNovember17AndCountsOnce() {
        let stepData = SimulatedStepData(calendar: calendar)
        store.add(stepData.lateBatch)
        XCTAssertEqual(store.entry(on: date(2026, 11, 17)), .steps(7545))
        store.add(stepData.lateBatch)
        XCTAssertEqual(store.entry(on: date(2026, 11, 17)), .steps(7545))
        XCTAssertEqual(store.entry(on: date(2026, 11, 20)), .steps(6128))
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(year, month, day)
    }
}
