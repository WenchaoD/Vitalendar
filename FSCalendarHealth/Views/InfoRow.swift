import UIKit

/// A row on one of the sheets: a symbol, a title with an optional value beside it, and a sentence of detail.
final class InfoRow: UIStackView {

    init(symbol: UIView, title: String, value: String? = nil, valueColor: UIColor = Theme.text, detail: String) {
        super.init(frame: .zero)
        let titleLabel = UILabel(title, font: Theme.font(16, .semibold))
        let titleRow = AdaptiveRow([titleLabel], spacing: 8, alignment: .firstBaseline)
        if let value {
            let valueLabel = UILabel(value, font: Theme.numberFont(16, .bold), color: valueColor)
            valueLabel.setContentHuggingPriority(.required, for: .horizontal)
            valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
            titleRow.addArrangedSubview(valueLabel)
        }
        let detailLabel = UILabel(detail, font: Theme.font(14, .regular), color: Theme.secondaryText)

        // Symbols of different widths share one column, so every title starts at the same place.
        let symbolColumn = UIView.column([symbol], spacing: 0, alignment: .center)
        symbolColumn.widthAnchor.constraint(equalToConstant: 34).isActive = true

        [symbolColumn, UIView.column([titleRow, detailLabel], spacing: 2)].forEach(addArrangedSubview)
        spacing = 12
        alignment = .center
        isLayoutMarginsRelativeArrangement = true
        insetsLayoutMarginsFromSafeArea = false
        directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 16)

        isAccessibilityElement = true
        accessibilityLabel = [title, value, detail].compactMap { $0 }.joined(separator: ". ")
    }

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}
