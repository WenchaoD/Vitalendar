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

    private let calendar = Calendar(identifier: .gregorian)

    var firstDay: Date {
        calendar.date(from: DateComponents(year: Self.year, month: Self.month, day: 1))!
    }

    /// Returns the step count for a date, or `nil` if there is no data for it.
    func steps(on date: Date) -> Int? {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        guard parts.year == Self.year, parts.month == Self.month,
              let day = parts.day, Self.dailySteps.indices.contains(day - 1) else {
            return nil
        }
        return Self.dailySteps[day - 1]
    }
}
