import FSCalendar
import UIKit

/// The month: its average, the calendar, and a key that also counts the days of each kind.
final class MonthCard: CardView {

    let previousButton = MonthCard.arrowButton(symbol: "chevron.left", label: "Previous month")
    let nextButton = MonthCard.arrowButton(symbol: "chevron.right", label: "Next month")
    /// Leads back to the data from a month that has none.
    let returnButton = UIButton(configuration: .plain())

    private let monthLabel = UILabel(font: Theme.font(14, .semibold), color: Theme.secondaryText)
    private let averageLabel = UILabel(font: Theme.numberFont(32, .heavy))
    private let unitLabel = UILabel("steps a day", font: Theme.font(16, .semibold), color: Theme.secondaryText)
    private let averageRow: AdaptiveRow
    private let captionLabel = UILabel(font: Theme.font(13, .regular), color: Theme.secondaryText)

    private let onTimeItem = KeyItem("On time", symbol: DayMarkView(.steps(height: 1, isLate: false)).sized(11, 14))
    private let lateItem = KeyItem("Late", symbol: .clock(size: 12))
    private let missingItem = KeyItem("No data", symbol: DayMarkView(.missing).sized(11, 14))
    private let key: AdaptiveRow

    init(calendarView: FSCalendar) {
        averageLabel.setContentHuggingPriority(.required, for: .horizontal)
        averageRow = AdaptiveRow([averageLabel, unitLabel], spacing: 5, alignment: .firstBaseline)
        averageRow.isAccessibilityElement = true
        let top = UIView.row(
            [.column([monthLabel, averageRow], spacing: 0), .row([previousButton, nextButton], spacing: 0)],
            spacing: 8,
            alignment: .top
        )
        let header = UIView.column([top, captionLabel], spacing: 2)
        header.isLayoutMarginsRelativeArrangement = true
        header.insetsLayoutMarginsFromSafeArea = false
        header.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 0)

        key = AdaptiveRow([onTimeItem, lateItem, missingItem], spacing: 8)
        key.distribution = .equalSpacing
        key.isLayoutMarginsRelativeArrangement = true
        key.insetsLayoutMarginsFromSafeArea = false
        key.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 10, bottom: 14, trailing: 10)

        let content = UIView.column([header, calendarView, Hairline(), key, returnButton], spacing: 0)
        content.setCustomSpacing(8, after: header)
        returnButton.configuration?.contentInsets = NSDirectionalEdgeInsets(top: 13, leading: 10, bottom: 15, trailing: 10)
        super.init(content, insets: NSDirectionalEdgeInsets(top: 14, leading: 10, bottom: 0, trailing: 10))
    }

    /// Shows a month that the data covers.
    func show(month: String, summary: StepSummary) {
        monthLabel.text = month
        showAverage(summary.average, orElse: "No data")
        captionLabel.text = "Average of the \(summary.daysWithData.counted("day")) that have data"
        onTimeItem.show(summary.onTimeDays)
        lateItem.show(summary.lateDays)
        missingItem.show(summary.missingDays)
        key.isHidden = false
        returnButton.isHidden = true
    }

    /// Shows a month outside the data. It has no average and no missing days, because nothing was expected.
    func showNotCovered(month: String, coveredMonth: String) {
        monthLabel.text = month
        showAverage(nil, orElse: "Not covered")
        captionLabel.text = "The simulated data is for \(coveredMonth) only."
        returnButton.configuration?.title = "Go to \(coveredMonth)"
        key.isHidden = true
        returnButton.isHidden = false
    }

    private func showAverage(_ average: Int?, orElse words: String) {
        averageLabel.text = average?.formatted() ?? words
        averageLabel.font = average == nil ? Theme.font(32, .heavy) : Theme.numberFont(32, .heavy)
        unitLabel.isHidden = average == nil
        averageRow.accessibilityLabel = average.map { "\($0.formatted()) steps a day" } ?? words
    }

    private static func arrowButton(symbol: String, label: String) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.image = UIImage(systemName: symbol)
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)
        configuration.baseForegroundColor = Theme.accent
        configuration.baseBackgroundColor = Theme.accentFill
        configuration.cornerStyle = .capsule
        // The circle is 36 points wide, inside a 44-point area that is easy to tap.
        configuration.background.backgroundInsets = NSDirectionalEdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4)
        let button = UIButton(configuration: configuration).sized(44, 44)
        button.accessibilityLabel = label
        return button
    }
}

/// One entry of the key: a mark, its name, and how many days have it.
private final class KeyItem: UIStackView {

    private let name: String
    private let countLabel = UILabel(font: Theme.numberFont(14, .bold, maximum: 34))

    init(_ name: String, symbol: UIView) {
        self.name = name
        super.init(frame: .zero)
        let nameLabel = UILabel(name, font: Theme.font(13, .medium, maximum: 32), color: Theme.secondaryText)
        // Keeps each entry on one line and as wide as its text, so the space between entries is even.
        [nameLabel, countLabel].forEach {
            $0.numberOfLines = 1
            $0.setContentHuggingPriority(.required, for: .horizontal)
            $0.setContentCompressionResistancePriority(.required, for: .horizontal)
        }
        [symbol, nameLabel, countLabel].forEach(addArrangedSubview)
        spacing = 5
        alignment = .center
        isAccessibilityElement = true
    }

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func show(_ count: Int) {
        countLabel.text = count.formatted()
        accessibilityLabel = "\(name), \(count.counted("day"))"
    }
}
