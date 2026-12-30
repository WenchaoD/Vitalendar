import XCTest
@testable import FSCalendarHealth

final class SimulatedStepDataTests: XCTestCase {

    private let stepData = SimulatedStepData()

    func testDaysWithoutDataAreMissing() {
        for day in [5, 6, 17, 24] {
            XCTAssertEqual(stepData.entry(on: date(2026, 11, day)), .missing, "November \(day)")
        }
    }

    func testRecordedZeroIsNotMissing() {
        for day in [9, 21] {
            XCTAssertEqual(stepData.entry(on: date(2026, 11, day)), .steps(0), "November \(day)")
        }
    }

    func testFirstAndLastDaysAreInsideTheRange() {
        XCTAssertEqual(stepData.entry(on: date(2026, 11, 1)), .steps(6240))
        XCTAssertEqual(stepData.entry(on: date(2026, 11, 30)), .steps(7196))
    }

    func testDaysNextToTheRangeAreOutsideIt() {
        XCTAssertEqual(stepData.entry(on: date(2026, 10, 31)), .outsideRange)
        XCTAssertEqual(stepData.entry(on: date(2026, 12, 1)), .outsideRange)
    }

    func testSameMonthInAnotherYearIsOutsideTheRange() {
        XCTAssertEqual(stepData.entry(on: date(2025, 11, 5)), .outsideRange)
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        return calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }
}
