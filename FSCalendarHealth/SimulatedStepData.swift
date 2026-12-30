import Foundation

/// Made-up daily step counts for November 2026. These are not real health records.
struct SimulatedStepData {

    static let year = 2026
    static let month = 11

    /// One entry per day, starting on the 1st.
    /// `nil` means no data was recorded. `0` is a recorded value of zero steps.
    static let dailySteps: [Int?] = [
        6240, 8815, 7302, 9120, nil, nil, 10452,
        5630, 0, 7788, 8204, 6915, 11037, 4980,
        7421, 8666, nil, 9310, 7054, 6128, 0,
        8973, 7640, nil, 5247, 12384, 6702, 9508,
        8011, 7196
    ]

    let calendar: Calendar

    var firstDay: Date {
        calendar.date(from: DateComponents(year: Self.year, month: Self.month, day: 1))!
    }

    /// One reading at noon for each day that has data, received an hour later.
    var readings: [StepReading] {
        Self.dailySteps.enumerated().compactMap { index, steps in
            guard let steps else { return nil }
            let day = index + 1
            return StepReading(
                id: "november-\(day)",
                measuredAt: date(day: day, hour: 12),
                receivedAt: date(day: day, hour: 13),
                steps: steps
            )
        }
    }

    /// Two readings measured on November 17, which has no data at first, and received on November 20.
    var lateBatch: [StepReading] {
        [
            StepReading(
                id: "november-17-late-morning",
                measuredAt: date(day: 17, hour: 9),
                receivedAt: date(day: 20, hour: 8),
                steps: 3180
            ),
            StepReading(
                id: "november-17-late-evening",
                measuredAt: date(day: 17, hour: 18),
                receivedAt: date(day: 20, hour: 8),
                steps: 4365
            )
        ]
    }

    /// A store that covers the simulated month and holds its readings.
    func makeStore() -> StepStore {
        let nextMonth = calendar.date(byAdding: .month, value: 1, to: firstDay)!
        var store = StepStore(calendar: calendar, range: firstDay..<nextMonth)
        store.add(readings)
        return store
    }

    private func date(day: Int, hour: Int) -> Date {
        calendar.date(from: DateComponents(year: Self.year, month: Self.month, day: day, hour: hour))!
    }
}
