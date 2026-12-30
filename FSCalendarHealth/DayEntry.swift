/// What the app knows about one calendar day.
enum DayEntry: Equatable {
    /// The day is not covered by the data set, so nothing is shown.
    case outsideRange
    /// The day is covered, but no data was recorded. This is not the same as zero steps.
    case missing
    /// Steps were recorded. The count can be 0.
    case steps(Int)
}
