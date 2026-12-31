import Foundation

extension Calendar {
    /// Formats dates in this calendar's time zone, which also decides the day a reading counts toward.
    var dateFormat: Date.FormatStyle {
        Date.FormatStyle(calendar: self, timeZone: timeZone)
    }
}

extension Int {
    /// "1 day", "3 days", "7,545 steps".
    func counted(_ noun: String) -> String {
        "\(formatted()) \(noun)\(self == 1 ? "" : "s")"
    }
}
