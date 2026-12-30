import Foundation

/// Groups step readings by the day they were measured, not the day they were received.
struct StepStore {

    /// Its time zone decides where one day ends and the next begins.
    let calendar: Calendar
    /// The dates the store covers. The upper bound is not included.
    let range: Range<Date>

    /// Keyed by the start of the measured day. A day with no readings has no key.
    private var readingsByDay: [Date: [StepReading]] = [:]
    private var storedIDs: Set<String> = []

    init(calendar: Calendar, range: Range<Date>) {
        self.calendar = calendar
        self.range = range
    }

    /// Adds new readings. A reading whose id is already stored is ignored, so it counts once.
    @discardableResult
    mutating func add(_ readings: [StepReading]) -> UploadResult {
        var added: [StepReading] = []
        for reading in readings where storedIDs.insert(reading.id).inserted {
            readingsByDay[calendar.startOfDay(for: reading.measuredAt), default: []].append(reading)
            added.append(reading)
        }
        return UploadResult(added: added, repeatCount: readings.count - added.count)
    }

    func entry(on date: Date) -> DayEntry {
        guard range.contains(date) else { return .outsideRange }
        let readings = readings(on: date)
        return readings.isEmpty ? .missing : .steps(readings.map(\.steps).reduce(0, +))
    }

    /// The readings that count toward a day, in the order they were measured.
    func readings(on date: Date) -> [StepReading] {
        let readings = readingsByDay[calendar.startOfDay(for: date)] ?? []
        return readings.sorted { $0.measuredAt < $1.measuredAt }
    }

    /// How late the day's data arrived, going by its latest reading. 0 means all of it was on time.
    func daysLate(on date: Date) -> Int {
        readings(on: date).map { $0.daysLate(in: calendar) }.max() ?? 0
    }

    /// Every day in the range, as the start of that day.
    var days: [Date] {
        var days: [Date] = []
        var day = range.lowerBound
        while day < range.upperBound {
            days.append(calendar.startOfDay(for: day))
            day = calendar.date(byAdding: .day, value: 1, to: day)!
        }
        return days
    }

    func summary() -> StepSummary {
        var summary = StepSummary()
        for day in days {
            guard case .steps(let count) = entry(on: day) else {
                summary.missingDays += 1
                continue
            }
            if daysLate(on: day) > 0 {
                summary.lateDays += 1
            } else {
                summary.onTimeDays += 1
            }
            summary.totalSteps += count
            summary.highestCount = max(summary.highestCount, count)
        }
        return summary
    }
}
