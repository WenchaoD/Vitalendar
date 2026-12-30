import XCTest
@testable import FSCalendarHealth

final class StepStoreTests: XCTestCase {

    private let calendar = Calendar.gregorian(in: "America/Los_Angeles")
    private lazy var store = makeStore(calendar: calendar)

    // MARK: - Missing and zero

    func testDayWithNoReadingsIsMissing() {
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 10)), .missing)
    }

    func testDayWhoseReadingsTotalZeroIsZero() {
        store.add([
            reading("a", measuredAt: calendar.date(2026, 11, 10, 9), steps: 0),
            reading("b", measuredAt: calendar.date(2026, 11, 10, 18), steps: 0)
        ])
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 10)), .steps(0))
    }

    // MARK: - Late data

    func testLateReadingFillsTheDayItWasMeasured() {
        let measuredDay = calendar.date(2026, 11, 10)
        let receivedDay = calendar.date(2026, 11, 14)
        XCTAssertEqual(store.entry(on: measuredDay), .missing)

        store.add([
            StepReading(
                id: "late",
                measuredAt: calendar.date(2026, 11, 10, 15),
                receivedAt: calendar.date(2026, 11, 14, 8),
                steps: 4200
            )
        ])

        XCTAssertEqual(store.entry(on: measuredDay), .steps(4200))
        XCTAssertEqual(store.entry(on: receivedDay), .missing)
    }

    // MARK: - Duplicate data

    func testRepeatedReadingCountsOnce() {
        let repeated = reading("a", measuredAt: calendar.date(2026, 11, 10, 9), steps: 1000)
        store.add([repeated, repeated])
        store.add([repeated])
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 10)), .steps(1000))
    }

    func testDifferentReadingsOnOneDayAddUp() {
        // The same step count twice is not a duplicate when the ids differ.
        store.add([
            reading("a", measuredAt: calendar.date(2026, 11, 10, 9), steps: 1000),
            reading("b", measuredAt: calendar.date(2026, 11, 10, 18), steps: 1000)
        ])
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 10)), .steps(2000))
    }

    func testLateBatchDeliveredTwiceCountsOnce() {
        let batch = [
            StepReading(
                id: "late-1",
                measuredAt: calendar.date(2026, 11, 10, 9),
                receivedAt: calendar.date(2026, 11, 14, 8),
                steps: 3000
            ),
            StepReading(
                id: "late-2",
                measuredAt: calendar.date(2026, 11, 10, 18),
                receivedAt: calendar.date(2026, 11, 14, 8),
                steps: 1200
            )
        ]
        store.add(batch)
        store.add(batch)
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 10)), .steps(4200))
    }

    // MARK: - Day boundaries

    func testReadingsAroundMidnightGoToTheirOwnDays() {
        store.add([
            reading("before", measuredAt: calendar.date(2026, 11, 10, 23, 59), steps: 100),
            reading("after", measuredAt: calendar.date(2026, 11, 11, 0, 0), steps: 20)
        ])
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 10)), .steps(100))
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 11)), .steps(20))
    }

    func testTimeZoneDecidesTheDay() {
        // 11 PM on November 10 in Los Angeles is 7 AM on November 11 in London.
        let lateEvening = reading("a", measuredAt: calendar.date(2026, 11, 10, 23), steps: 500)
        let londonCalendar = Calendar.gregorian(in: "Europe/London")
        var londonStore = makeStore(calendar: londonCalendar)

        store.add([lateEvening])
        londonStore.add([lateEvening])

        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 10)), .steps(500))
        XCTAssertEqual(londonStore.entry(on: londonCalendar.date(2026, 11, 10)), .missing)
        XCTAssertEqual(londonStore.entry(on: londonCalendar.date(2026, 11, 11)), .steps(500))
    }

    func testDayWithAnExtraHourKeepsItsLastHour() {
        // Daylight saving time ends on November 1, 2026 in Los Angeles, so that day has 25 hours.
        store.add([reading("a", measuredAt: calendar.date(2026, 11, 1, 23, 30), steps: 300)])
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 1)), .steps(300))
        XCTAssertEqual(store.entry(on: calendar.date(2026, 11, 2)), .missing)
    }

    // MARK: - Helpers

    private func makeStore(calendar: Calendar) -> StepStore {
        StepStore(calendar: calendar, range: calendar.date(2026, 11, 1)..<calendar.date(2026, 12, 1))
    }

    private func reading(_ id: String, measuredAt: Date, steps: Int) -> StepReading {
        StepReading(id: id, measuredAt: measuredAt, receivedAt: measuredAt, steps: steps)
    }
}
