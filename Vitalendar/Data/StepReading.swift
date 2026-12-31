import Foundation

/// One step count, as delivered by a data source.
struct StepReading: Equatable {
    /// Unique per reading. A reading that is delivered again keeps the same id.
    let id: String
    /// When the steps were taken. This decides which day they count toward.
    let measuredAt: Date
    /// When the app got the reading. This can be days after `measuredAt`.
    let receivedAt: Date
    let steps: Int

    /// How many calendar days passed between measuring and receiving. 0 means the same day.
    func daysLate(in calendar: Calendar) -> Int {
        // Counting to noon keeps the answer right on days that start or end an hour early or late.
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: receivedAt)!
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: measuredAt), to: noon).day!
    }
}
