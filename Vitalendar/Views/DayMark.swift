import UIKit

/// The shape that stands for one day. Every case differs in shape, so none of them relies on color.
enum DayMark: Equatable {
    /// The day is outside the data.
    case none
    /// No readings arrived: a dashed outline.
    case missing
    /// Readings arrived: a column that is `height` times as tall as the tallest one. For 0 steps it is a line.
    case steps(height: CGFloat, isLate: Bool)

    init(_ entry: DayEntry, isLate: Bool, highestCount: Int) {
        switch entry {
        case .outsideRange: self = .none
        case .missing: self = .missing
        case .steps(let count): self = .steps(height: CGFloat(count) / CGFloat(max(highestCount, 1)), isLate: isLate)
        }
    }
}

final class DayMarkView: UIView {

    var mark: DayMark {
        didSet { setNeedsDisplay() }
    }

    init(_ mark: DayMark = .none) {
        self.mark = mark
        super.init(frame: .zero)
        backgroundColor = .clear
        contentMode = .redraw
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func draw(_ rect: CGRect) {
        switch mark {
        case .none:
            break
        case .missing:
            let outline = UIBezierPath(roundedRect: bounds.insetBy(dx: 0.75, dy: 0.75), cornerRadius: min(bounds.width, bounds.height) / 4)
            outline.lineWidth = 1.25
            outline.setLineDash([3, 2.5], count: 2, phase: 0)
            Theme.outline.setStroke()
            outline.stroke()
        case .steps(let height, let isLate):
            (isLate ? Theme.late : Theme.accent).setFill()
            // A small count still gets a column that is clearly taller than the line for 0.
            let columnHeight = height == 0 ? 2 : max(bounds.height * height, 6)
            let column = CGRect(x: 0, y: bounds.height - columnHeight, width: bounds.width, height: columnHeight)
            let radius = min(bounds.width / 5, columnHeight / 2)
            UIBezierPath(
                roundedRect: column,
                byRoundingCorners: height == 0 ? .allCorners : [.topLeft, .topRight],
                cornerRadii: CGSize(width: radius, height: radius)
            ).fill()
        }
    }
}

extension UIView {
    /// The clock that marks late readings everywhere in the app.
    static func clock(size: CGFloat) -> UIImageView {
        let view = UIImageView(image: UIImage(systemName: "clock"))
        view.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: size, weight: .bold)
        view.tintColor = Theme.late
        view.setContentHuggingPriority(.required, for: .horizontal)
        return view
    }
}
