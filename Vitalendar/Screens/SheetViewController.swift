import UIKit

/// A sheet with a title, a close button and a scrolling column of cards.
class SheetViewController: UIViewController {

    private let cards: [UIView]

    init(title: String, cards: [UIView]) {
        self.cards = cards
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        view.addFilling(CardScrollView(cards))
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .close,
            primaryAction: UIAction { [weak self] _ in self?.dismiss(animated: true) }
        )
    }

    /// A card with one row under another and a thin line between them.
    static func list(_ rows: [UIView]) -> CardView {
        let views = rows.enumerated().flatMap { index, row in index == 0 ? [row] : [Hairline(), row] }
        return CardView(.column(views, spacing: 0), insets: .zero)
    }

    static func heading(_ text: String) -> UILabel {
        let label = UILabel(text, font: Theme.font(14, .semibold), color: Theme.secondaryText)
        label.accessibilityTraits = .header
        return label
    }
}
