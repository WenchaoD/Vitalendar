import UIKit

/// Says that the data is simulated, what each mark means, and how the average is worked out.
final class AboutDataViewController: SheetViewController {

    init(summary: StepSummary, month: String) {
        super.init(title: "About this data", cards: [
            Self.notice(month: month),
            Self.heading("What the marks mean"),
            Self.list(Self.markRows),
            Self.heading("How the average works"),
            Self.averages(summary),
            Self.credit
        ])
    }

    private static func notice(month: String) -> UIView {
        let title = UILabel("Every number here is simulated", font: Theme.font(17, .semibold))
        let detail = UILabel(
            "The step counts for \(month) are made up. Vitalendar does not read, store or send real health data, "
                + "and it does not give medical advice.",
            font: Theme.font(14, .regular),
            color: Theme.secondaryText
        )
        return CardView(
            .column([title, detail], spacing: 4),
            insets: NSDirectionalEdgeInsets(top: 14, leading: 18, bottom: 16, trailing: 18)
        )
    }

    private static var markRows: [UIView] {
        let lateMark = UIView.column(
            [.clock(size: 11), DayMarkView(.steps(height: 1, isLate: true)).sized(22, 18)],
            spacing: 3,
            alignment: .center
        )
        return [
            InfoRow(
                symbol: DayMarkView(.steps(height: 1, isLate: false)).sized(22, 30),
                title: "On time",
                detail: "The readings arrived on the day they were measured."
            ),
            InfoRow(
                symbol: lateMark,
                title: "Late",
                detail: "A reading arrived on a later day. It still counts toward the day it was measured."
            ),
            InfoRow(
                symbol: DayMarkView(.missing).sized(22, 30),
                title: "No data",
                detail: "Nothing has arrived for this day. That is not the same as 0 steps."
            ),
            InfoRow(
                symbol: DayMarkView(.steps(height: 0, isLate: false)).sized(22, 30),
                title: "0 steps",
                detail: "A reading arrived, and it says 0."
            )
        ]
    }

    /// Puts the average next to what it would be if missing days were counted as 0.
    private static func averages(_ summary: StepSummary) -> UIView {
        let used = figure(
            summary.average,
            "Average of the \(summary.daysWithData.counted("day")) that have data",
            color: Theme.text
        )
        let misleading = figure(
            summary.averageCountingMissingAsZero,
            "If the \(summary.missingDays.counted("day")) with no data were counted as 0",
            color: Theme.secondaryText
        )
        let row = AdaptiveRow([used, misleading], spacing: 20, alignment: .top)
        used.widthAnchor.constraint(equalTo: misleading.widthAnchor).isActive = true
        return CardView(row, insets: NSDirectionalEdgeInsets(top: 14, leading: 18, bottom: 16, trailing: 18))
    }

    private static var credit: UILabel {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let label = UILabel(
            "Vitalendar \(version), built on FSCalendar",
            font: Theme.font(13, .regular),
            color: Theme.secondaryText
        )
        label.textAlignment = .center
        return label
    }

    private static func figure(_ value: Int?, _ caption: String, color: UIColor) -> UIStackView {
        .column([
            UILabel(value?.formatted() ?? "No data", font: Theme.numberFont(26, .heavy), color: color),
            UILabel(caption, font: Theme.font(13, .regular), color: Theme.secondaryText)
        ], spacing: 1)
    }
}
