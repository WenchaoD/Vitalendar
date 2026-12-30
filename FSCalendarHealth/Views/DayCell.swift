import FSCalendar
import UIKit

/// One day in the calendar: its number, its mark, and its step count or the words "No data".
final class DayCell: FSCalendarCell {

    static let reuseIdentifier = "day"

    private let selectionView = UIView()
    private let clockView = UIView.clock(size: 10)
    private let markView = DayMarkView()
    private let countLabel = UILabel()

    private var isLate: Bool {
        if case .steps(_, isLate: true) = markView.mark { true } else { false }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        // The day number stays in FSCalendar's own title label. Its round selection shape is replaced.
        shapeLayer.isHidden = true
        selectionView.layer.cornerRadius = 12
        selectionView.layer.cornerCurve = .continuous
        selectionView.layer.borderWidth = 1.25
        countLabel.textAlignment = .center
        countLabel.adjustsFontSizeToFitWidth = true
        countLabel.minimumScaleFactor = 0.7
        contentView.insertSubview(selectionView, at: 0)
        [clockView, markView, countLabel].forEach(contentView.addSubview)
        isAccessibilityElement = true
        // Layer colors do not follow the appearance on their own.
        registerForTraitChanges(
            [UITraitUserInterfaceStyle.self, UITraitAccessibilityContrast.self]
        ) { (cell: DayCell, _: UITraitCollection) in
            cell.configureAppearance()
        }
    }

    @available(*, unavailable)
    required init!(coder aDecoder: NSCoder!) {
        fatalError("init(coder:) is not supported")
    }

    func configure(with text: DayText, mark: DayMark) {
        let hasCount = text.unit != nil
        markView.mark = mark
        countLabel.text = mark == .none ? nil : text.value
        countLabel.font = hasCount ? Theme.numberFont(12, .bold, maximum: 14) : Theme.font(10, .medium, maximum: 12)
        countLabel.textColor = hasCount ? Theme.text : Theme.secondaryText
        clockView.isHidden = !isLate
        accessibilityLabel = text.date
        accessibilityValue = text.spokenValue
        setNeedsLayout()
    }

    /// Lets the column rise from the baseline, to show which day just changed.
    func animateMark() {
        markView.transform = CGAffineTransform(translationX: 0, y: markView.bounds.height / 2).scaledBy(x: 1, y: 0.01)
        UIView.animate(withDuration: 0.6, delay: 0.1, usingSpringWithDamping: 0.75, initialSpringVelocity: 0) {
            self.markView.transform = .identity
        }
    }

    override func configureAppearance() {
        super.configureAppearance()
        let color = isLate ? Theme.late : Theme.accent
        selectionView.isHidden = !isSelected
        selectionView.backgroundColor = isLate ? Theme.lateFill : Theme.accentFill
        selectionView.layer.borderColor = color.resolvedColor(with: traitCollection).cgColor
        if markView.mark == .none {
            titleLabel.textColor = Theme.outline
        } else if isLate {
            titleLabel.textColor = Theme.late
        } else {
            titleLabel.textColor = isSelected ? Theme.text : Theme.secondaryText
        }
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let bounds = contentView.bounds
        selectionView.frame = bounds.insetBy(dx: 0.5, dy: 1)

        let titleSize = titleLabel.intrinsicContentSize
        let clockSize = isLate ? clockView.intrinsicContentSize : .zero
        let gap: CGFloat = isLate ? 3 : 0
        titleLabel.frame = CGRect(
            x: bounds.midX - (titleSize.width + gap + clockSize.width) / 2,
            y: 5,
            width: titleSize.width,
            height: titleSize.height
        )
        clockView.frame = CGRect(
            x: titleLabel.frame.maxX + gap,
            y: titleLabel.frame.midY - clockSize.height / 2,
            width: clockSize.width,
            height: clockSize.height
        )

        // Every count sits on the same line, so "No data" uses the height of a count as well.
        let countHeight = Theme.numberFont(12, .bold, maximum: 14).lineHeight.rounded(.up)
        countLabel.frame = CGRect(x: 4, y: bounds.maxY - 4 - countHeight, width: bounds.width - 8, height: countHeight)
        let markTop = titleLabel.frame.maxY + 1
        let markSize = CGSize(width: 22, height: countLabel.frame.minY - 2 - markTop)
        markView.bounds.size = markSize
        markView.center = CGPoint(x: bounds.midX, y: markTop + markSize.height / 2)
    }
}
