import Foundation

/// The words for one upload, in the sync history and next to the sync button.
struct UploadText: Equatable {

    enum Kind {
        case daily, late, repeated
    }

    let kind: Kind
    let title: String
    /// "+7,545" or "No change".
    let change: String
    let detail: String
    /// Two short lines that sum up the upload next to the sync button.
    let status: String
    let statusDetail: String

    /// A late upload in this app covers a single day, so its first reading gives the dates.
    init(_ upload: UploadResult, in store: StepStore) {
        guard let first = upload.added.first else {
            kind = .repeated
            title = "Same upload again"
            change = "No change"
            detail = "\(upload.repeatCount.counted("reading")) already saved. Nothing was counted twice."
            status = "Nothing new"
            statusDetail = "\(upload.repeatCount.counted("repeat")) ignored"
            return
        }

        let calendar = store.calendar
        let readingCount = upload.added.count.counted("reading")
        let daysLate = first.daysLate(in: calendar)
        change = "+\(upload.added.map(\.steps).reduce(0, +).formatted())"

        if daysLate > 0 {
            let fullDay = calendar.dateFormat.month(.wide).day()
            let measuredDay = first.measuredAt.formatted(fullDay)
            let late = "\(daysLate.counted("day")) late"
            kind = .late
            title = "Late upload"
            detail = "\(readingCount) for \(measuredDay), received \(late) on "
                + "\(first.receivedAt.formatted(fullDay)). The steps count toward \(measuredDay)."
            status = "\(readingCount) added"
            statusDetail = "To \(first.measuredAt.formatted(calendar.dateFormat.month().day())), \(late)"
        } else {
            let coveredDays = Set(upload.added.map { calendar.startOfDay(for: $0.measuredAt) }).count
            let emptyDays = store.days.count - coveredDays
            kind = .daily
            title = "Daily uploads"
            detail = "\(readingCount), each received on the day it was measured. "
                + "\(emptyDays.counted("day")) sent nothing."
            status = "Not synced yet"
            statusDetail = "\(readingCount) so far"
        }
    }
}
