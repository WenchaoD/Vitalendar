import UIKit

extension UIView {
    /// Adds a subview that fills this view, less the insets.
    func addFilling(_ subview: UIView, insets: NSDirectionalEdgeInsets = .zero) {
        subview.translatesAutoresizingMaskIntoConstraints = false
        addSubview(subview)
        NSLayoutConstraint.activate([
            subview.topAnchor.constraint(equalTo: topAnchor, constant: insets.top),
            subview.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.leading),
            subview.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -insets.trailing),
            subview.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -insets.bottom)
        ])
    }

    /// Fixes the size of a view that has no size of its own.
    func sized(_ width: CGFloat, _ height: CGFloat) -> Self {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: width),
            heightAnchor.constraint(equalToConstant: height)
        ])
        return self
    }
}

extension UIView {
    static func column(
        _ views: [UIView],
        spacing: CGFloat,
        alignment: UIStackView.Alignment = .fill
    ) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: views)
        stack.axis = .vertical
        stack.spacing = spacing
        stack.alignment = alignment
        return stack
    }

    static func row(
        _ views: [UIView],
        spacing: CGFloat,
        alignment: UIStackView.Alignment = .center
    ) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: views)
        stack.spacing = spacing
        stack.alignment = alignment
        return stack
    }
}

/// A thin line between two parts of a card.
final class Hairline: UIView {

    init() {
        super.init(frame: .zero)
        backgroundColor = Theme.line
        heightAnchor.constraint(equalToConstant: 1).isActive = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}

/// A row that turns into a column when the reader picks one of the large accessibility text sizes.
final class AdaptiveRow: UIStackView {

    private let rowSpacing: CGFloat
    private let columnSpacing: CGFloat
    private let rowAlignment: Alignment
    private let columnAlignment: Alignment

    init(
        _ views: [UIView],
        spacing: CGFloat,
        columnSpacing: CGFloat? = nil,
        alignment: Alignment = .center,
        columnAlignment: Alignment = .leading
    ) {
        rowSpacing = spacing
        self.columnSpacing = columnSpacing ?? spacing
        rowAlignment = alignment
        self.columnAlignment = columnAlignment
        super.init(frame: .zero)
        views.forEach(addArrangedSubview)
        updateAxis()
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (row: AdaptiveRow, _: UITraitCollection) in
            row.updateAxis()
        }
    }

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    private func updateAxis() {
        let isColumn = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
        axis = isColumn ? .vertical : .horizontal
        spacing = isColumn ? columnSpacing : rowSpacing
        alignment = isColumn ? columnAlignment : rowAlignment
    }
}

/// A rounded panel. Its content is stacked from top to bottom.
class CardView: UIView {

    init(_ content: UIView, insets: NSDirectionalEdgeInsets) {
        super.init(frame: .zero)
        backgroundColor = Theme.card
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        addFilling(content, insets: insets)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}

/// A scrolling column of cards, 16 points from the sides of the screen.
final class CardScrollView: UIScrollView {

    init(_ cards: [UIView], spacing: CGFloat = 12) {
        super.init(frame: .zero)
        alwaysBounceVertical = true
        let column = UIView.column(cards, spacing: spacing)
        column.translatesAutoresizingMaskIntoConstraints = false
        addSubview(column)
        NSLayoutConstraint.activate([
            column.topAnchor.constraint(equalTo: contentLayoutGuide.topAnchor, constant: 4),
            column.leadingAnchor.constraint(equalTo: contentLayoutGuide.leadingAnchor, constant: 16),
            column.trailingAnchor.constraint(equalTo: contentLayoutGuide.trailingAnchor, constant: -16),
            column.bottomAnchor.constraint(equalTo: contentLayoutGuide.bottomAnchor, constant: -8),
            column.widthAnchor.constraint(equalTo: frameLayoutGuide.widthAnchor, constant: -32)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}
