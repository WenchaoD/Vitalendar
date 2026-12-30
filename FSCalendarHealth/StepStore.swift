import Foundation

/// Totals step readings by the day they were measured, not the day they were received.
struct StepStore {

    /// Its time zone decides where one day ends and the next begins.
    let calendar: Calendar
    /// The dates the store covers. The upper bound is not included.
    let range: Range<Date>

    /// Keyed by the start of the measured day. A day with no readings has no key.
    private var totals: [Date: Int] = [:]

    init(calendar: Calendar, range: Range<Date>) {
        self.calendar = calendar
        self.range = range
    }

    mutating func add(_ readings: [StepReading]) {
        for reading in readings {
            totals[calendar.startOfDay(for: reading.measuredAt), default: 0] += reading.steps
        }
    }

    func entry(on date: Date) -> DayEntry {
        guard range.contains(date) else { return .outsideRange }
        return totals[calendar.startOfDay(for: date)].map(DayEntry.steps) ?? .missing
    }
}
