import XCTest
@testable import FSCalendarHealth

final class StepReadingTests: XCTestCase {

    private let calendar = Calendar.gregorian(in: "America/Los_Angeles")

    func testReadingReceivedTheSameDayIsOnTime() {
        XCTAssertEqual(daysLate(from: calendar.date(2026, 11, 10, 0, 0), to: calendar.date(2026, 11, 10, 23, 59)), 0)
    }

    func testReadingReceivedAfterMidnightIsOneDayLate() {
        XCTAssertEqual(daysLate(from: calendar.date(2026, 11, 10, 23, 59), to: calendar.date(2026, 11, 11, 0, 0)), 1)
    }

    func testDaysAreCountedByCalendarDayNotBy24Hours() {
        // 63 hours, which is less than three full days.
        XCTAssertEqual(daysLate(from: calendar.date(2026, 11, 17, 17), to: calendar.date(2026, 11, 20, 8)), 3)
    }

    func testDayThatStartsAtOneInTheMorningStillCounts() {
        // In Cairo, clocks go from midnight straight to 1 AM on April 24, 2026.
        let cairo = Calendar.gregorian(in: "Africa/Cairo")
        let reading = StepReading(
            id: "a",
            measuredAt: cairo.date(2026, 4, 24, 12),
            receivedAt: cairo.date(2026, 4, 25, 0, 30),
            steps: 100
        )
        XCTAssertEqual(reading.daysLate(in: cairo), 1)
    }

    private func daysLate(from measuredAt: Date, to receivedAt: Date) -> Int {
        StepReading(id: "a", measuredAt: measuredAt, receivedAt: receivedAt, steps: 100).daysLate(in: calendar)
    }
}
