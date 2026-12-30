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
}
