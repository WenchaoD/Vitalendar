import UIKit

/// The selected day: its steps, whether they were on time, and the readings they come from.
final class DayCard: CardView {

    private let dateLabel = UILabel(font: Theme.font(14, .semibold), color: Theme.secondaryText)
    private let arrivalTag = ArrivalTag()
    private let valueLabel = UILabel(font: Theme.numberFont(24, .heavy))
    private let unitLabel = UILabel(font: Theme.font(14, .semibold), color: Theme.secondaryText)
    private let valueRow: AdaptiveRow
    private let noteLabel = UILabel(font: Theme.font(14, .regular), color: Theme.secondaryText)
    private let readingsColumn = UIView.column([], spacing: 6)

    init() {
        valueLabel.setContentHuggingPriority(.required, for: .horizontal)
        valueRow = AdaptiveRow([valueLabel, unitLabel], spacing: 4, alignment: .firstBaseline)
        valueRow.isAccessibilityElement = true
        let dateRow = AdaptiveRow([dateLabel, arrivalTag], spacing: 8)
        // Keeps the count in the same place on days that have no tag.
        dateRow.heightAnchor.constraint(greaterThanOrEqualToConstant: 24).isActive = true
        let content = UIView.column([
            dateRow,
            valueRow,
            noteLabel,
            readingsColumn
        ], spacing: 4)
        content.setCustomSpacing(8, after: noteLabel)
        super.init(content, insets: NSDirectionalEdgeInsets(top: 14, leading: 18, bottom: 16, trailing: 18))
        updateReadingSpacing()
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (card: DayCard, _: UITraitCollection) in
            card.updateReadingSpacing()
        }
    }

    /// Large text gives each reading three lines, so the readings need more space between them.
    private func updateReadingSpacing() {
        readingsColumn.spacing = traitCollection.preferredContentSizeCategory.isAccessibilityCategory ? 18 : 6
    }

    func show(_ text: DayText, isLate: Bool) {
        dateLabel.text = text.date
        arrivalTag.show(text.arrival, isLate: isLate)
        valueLabel.text = text.value
        valueLabel.font = text.unit == nil ? Theme.font(24, .heavy) : Theme.numberFont(24, .heavy)
        unitLabel.text = text.unit
        unitLabel.isHidden = text.unit == nil
        valueRow.accessibilityLabel = [text.value, text.unit].compactMap { $0 }.joined(separator: " ")
        noteLabel.text = text.note
        noteLabel.isHidden = text.note == nil
        showReadings(text.readings)
    }

    private func showReadings(_ readings: [DayText.Reading]) {
        readingsColumn.isHidden = readings.isEmpty
        readingsColumn.arrangedSubviews.forEach { $0.removeFromSuperview() }
        var firstRow: (time: UILabel, steps: UILabel)?
        for reading in readings {
            let time = UILabel(reading.time, font: Theme.numberFont(14, .semibold))
            let steps = UILabel(reading.steps, font: Theme.numberFont(14, .semibold))
            let received = UILabel(reading.received, font: Theme.font(14, .regular), color: Theme.secondaryText)
            [time, steps].forEach {
                $0.numberOfLines = 1
                // Not required, so that the narrower of two labels can grow to the width they share.
                $0.setContentHuggingPriority(.defaultHigh, for: .horizontal)
                $0.setContentCompressionResistancePriority(.required, for: .horizontal)
            }
            let row = AdaptiveRow([time, steps, received], spacing: 16, columnSpacing: 0, alignment: .firstBaseline)
            row.isAccessibilityElement = true
            row.accessibilityLabel = "\(reading.steps) steps at \(reading.time). \(reading.received)."
            readingsColumn.addArrangedSubview(row)
            // Lines up the times and the counts like the columns of a table.
            if let firstRow {
                time.widthAnchor.constraint(equalTo: firstRow.time.widthAnchor).isActive = true
                steps.widthAnchor.constraint(equalTo: firstRow.steps.widthAnchor).isActive = true
            } else {
                firstRow = (time, steps)
            }
        }
    }
}

/// A small capsule that says "On time", or how late the data was next to a clock.
private final class ArrivalTag: UIView {

    private let clockView = UIView.clock(size: 11)
    private let label = UILabel(font: Theme.font(12, .semibold, maximum: 32))

    init() {
        super.init(frame: .zero)
        // The capsule is as wide as its text. The date beside it takes the rest of the row.
        label.numberOfLines = 1
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        addFilling(
            UIView.row([clockView, label], spacing: 4),
            insets: NSDirectionalEdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 9)
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func show(_ text: String?, isLate: Bool) {
        isHidden = text == nil
        label.text = text
        label.textColor = isLate ? Theme.late : Theme.accent
        clockView.isHidden = !isLate
        backgroundColor = isLate ? Theme.lateFill : Theme.accentFill
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
    }
}
