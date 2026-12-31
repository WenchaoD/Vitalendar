import Foundation

/// The words for one day. The calendar, the day card and VoiceOver all use these, so they always agree.
struct DayText: Equatable {

    struct Reading: Equatable {
        let time: String
        let steps: String
        let received: String
    }

    /// "Tuesday, November 17"
    let date: String
    /// "7,545", or "No data" when nothing arrived.
    let value: String
    /// "steps" after a number.
    let unit: String?
    /// "On time" or "3 days late". `nil` when nothing arrived.
    let arrival: String?
    /// Explains "No data" and 0 steps, the two cases that are easy to mix up.
    let note: String?
    let readings: [Reading]
    /// What VoiceOver says for the day in the calendar, such as "7,545 steps, 3 days late".
    let spokenValue: String

    init(date: Date, in store: StepStore) {
        let format = store.calendar.dateFormat
        self.date = date.formatted(format.weekday(.wide).month(.wide).day())
        readings = store.readings(on: date).map { reading in
            Reading(
                time: reading.measuredAt.formatted(format.hour().minute()),
                steps: reading.steps.formatted(),
                received: "Received \(reading.receivedAt.formatted(format.month().day().hour().minute()))"
            )
        }
        switch store.entry(on: date) {
        case .outsideRange:
            value = "Not covered"
            unit = nil
            arrival = nil
            note = nil
            spokenValue = value
        case .missing:
            value = "No data"
            unit = nil
            arrival = nil
            note = "No readings have arrived for this day. It is not counted as 0 steps, "
                + "and it is left out of the average."
            spokenValue = value
        case .steps(let count):
            let daysLate = store.daysLate(on: date)
            value = count.formatted()
            unit = count == 1 ? "step" : "steps"
            arrival = daysLate > 0 ? "\(daysLate.counted("day")) late" : "On time"
            note = count == 0 ? "A reading arrived, and it says 0. This day counts toward the average." : nil
            spokenValue = count.counted("step") + (daysLate > 0 ? ", \(daysLate.counted("day")) late" : "")
        }
    }
}
