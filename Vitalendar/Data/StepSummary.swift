/// Totals for all the days a store covers.
struct StepSummary: Equatable {
    /// Days whose readings all arrived on the day they were measured.
    var onTimeDays = 0
    /// Days with at least one reading that arrived on a later day.
    var lateDays = 0
    /// Days with no readings.
    var missingDays = 0
    var totalSteps = 0
    /// The most steps on any one day. The calendar scales its columns to this.
    var highestCount = 0

    var daysWithData: Int { onTimeDays + lateDays }

    /// Steps per day over the days that have data. `nil` when no day has any.
    var average: Int? { average(over: daysWithData) }

    /// The misleading average that results from counting a missing day as 0 steps.
    var averageCountingMissingAsZero: Int? { average(over: daysWithData + missingDays) }

    private func average(over days: Int) -> Int? {
        days == 0 ? nil : Int((Double(totalSteps) / Double(days)).rounded())
    }
}
