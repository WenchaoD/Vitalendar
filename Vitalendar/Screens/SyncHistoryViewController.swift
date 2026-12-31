import UIKit

/// Lists the uploads, newest first, and says what each one changed.
final class SyncHistoryViewController: SheetViewController {

    /// - Parameter uploads: Oldest first.
    init(uploads: [UploadText], month: String) {
        let note = UILabel(
            "Simulated uploads for \(month), newest first.",
            font: Theme.font(13, .regular),
            color: Theme.secondaryText
        )
        super.init(title: "Sync history", cards: [note, Self.list(uploads.reversed().map(Self.row))])
    }

    private static func row(for upload: UploadText) -> UIView {
        let (symbol, color, fill): (String, UIColor, UIColor) = switch upload.kind {
        case .daily: ("arrow.down.to.line", Theme.accent, Theme.accentFill)
        case .late: ("clock", Theme.late, Theme.lateFill)
        case .repeated: ("equal", Theme.secondaryText, Theme.background)
        }
        let imageView = UIImageView(image: UIImage(systemName: symbol))
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)
        imageView.contentMode = .center
        imageView.tintColor = color
        imageView.backgroundColor = fill
        imageView.layer.cornerRadius = 16
        return InfoRow(
            symbol: imageView.sized(32, 32),
            title: upload.title,
            value: upload.change,
            valueColor: color,
            detail: upload.detail
        )
    }
}
