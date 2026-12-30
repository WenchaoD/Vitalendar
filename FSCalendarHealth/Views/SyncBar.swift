import UIKit

/// Stays at the bottom of the screen: what the latest upload changed, and the button that sends the late upload.
final class SyncBar: UIView {

    let statusButton = UIButton(configuration: .capsule())
    let syncButton = UIButton(configuration: .capsule(isMain: true))

    /// The space between the buttons and the line above them.
    static let topPadding: CGFloat = 12

    init() {
        super.init(frame: .zero)
        addBackdrop()
        statusButton.configuration?.image = UIImage(systemName: "chevron.right")
        statusButton.configuration?.imagePlacement = .trailing
        statusButton.configuration?.titleAlignment = .leading
        statusButton.contentHorizontalAlignment = .fill
        statusButton.accessibilityHint = "Opens the sync history"

        syncButton.configuration?.title = "Sync late data"
        syncButton.configuration?.image = UIImage(systemName: "arrow.triangle.2.circlepath")
        syncButton.setContentHuggingPriority(.required, for: .horizontal)
        syncButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        addFilling(AdaptiveRow([statusButton, syncButton], spacing: 10, alignment: .fill, columnAlignment: .fill))
        syncButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    /// Hides the cards that scroll behind the buttons, so no text shows through or between them.
    private func addBackdrop() {
        let backdrop = UIView()
        backdrop.backgroundColor = Theme.background
        let line = Hairline()
        line.translatesAutoresizingMaskIntoConstraints = false
        backdrop.addSubview(line)
        NSLayoutConstraint.activate([
            line.topAnchor.constraint(equalTo: backdrop.topAnchor),
            line.leadingAnchor.constraint(equalTo: backdrop.leadingAnchor),
            line.trailingAnchor.constraint(equalTo: backdrop.trailingAnchor)
        ])
        // It reaches past the sides and the bottom of the screen.
        addFilling(
            backdrop,
            insets: NSDirectionalEdgeInsets(top: -Self.topPadding, leading: -16, bottom: -60, trailing: -16)
        )
    }

    func show(_ upload: UploadText) {
        statusButton.configuration?.title = upload.status
        statusButton.configuration?.subtitle = upload.statusDetail
        statusButton.accessibilityLabel = "\(upload.status). \(upload.statusDetail)."
    }
}

private extension UIButton.Configuration {
    /// Solid, so the text keeps its contrast in dark mode.
    static func capsule(isMain: Bool = false) -> UIButton.Configuration {
        var configuration = UIButton.Configuration.filled()
        configuration.baseBackgroundColor = isMain ? Theme.accent : Theme.card
        configuration.baseForegroundColor = isMain ? Theme.onAccent : Theme.text
        configuration.cornerStyle = .capsule
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16)
        configuration.imagePadding = 7
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(
            font: Theme.font(isMain ? 15 : 12, .semibold, maximum: 28)
        )
        configuration.titleTextAttributesTransformer = .font { Theme.font(isMain ? 16 : 14, .semibold, maximum: 30) }
        configuration.subtitleTextAttributesTransformer = .font { Theme.font(12, .regular, maximum: 26) }
        return configuration
    }
}

private extension UIConfigurationTextAttributesTransformer {
    /// Asks for the font each time, so the text follows the reader's text size.
    static func font(_ font: @escaping @Sendable () -> UIFont) -> Self {
        Self { attributes in
            var attributes = attributes
            attributes.font = font()
            return attributes
        }
    }
}
