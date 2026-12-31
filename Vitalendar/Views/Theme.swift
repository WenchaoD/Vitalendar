import UIKit

/// The colors and fonts used on every screen.
///
/// There is no red, amber or green, because the app describes data and not anyone's health.
enum Theme {

    // MARK: - Colors

    static let background = color(light: 0xF0F4F6, dark: 0x0A0F11)
    static let card = color(light: 0xFFFFFF, dark: 0x151C1F)
    static let line = color(light: 0xDCE4E7, dark: 0x29343A, highContrast: (0x8FA0A6, 0x64757B))
    static let text = color(light: 0x10252B, dark: 0xEEF4F6, highContrast: (0x000000, 0xFFFFFF))
    static let secondaryText = color(light: 0x51646A, dark: 0xA2B1B6, highContrast: (0x33454B, 0xC9D4D8))

    /// Buttons, and readings that arrived on time.
    static let accent = color(light: 0x0B6B7A, dark: 0x54C2D3, highContrast: (0x07505C, 0x84DCEA))
    static let accentFill = color(light: 0xE3F0F2, dark: 0x17333A)
    static let onAccent = color(light: 0xFFFFFF, dark: 0x06262C)

    /// Readings that arrived late.
    static let late = color(light: 0x5A48B8, dark: 0xB0A3F7, highContrast: (0x3F2F96, 0xCBC2FF))
    static let lateFill = color(light: 0xECE9F9, dark: 0x2A2550)

    /// The dashed outline of a day with no data, and the number of a day outside the data.
    static let outline = color(light: 0x76878C, dark: 0x87979D, highContrast: (0x4A5B61, 0xB4C2C7))

    private static func color(
        light: UInt32,
        dark: UInt32,
        highContrast: (light: UInt32, dark: UInt32)? = nil
    ) -> UIColor {
        UIColor { traits in
            let isDark = traits.userInterfaceStyle == .dark
            if traits.accessibilityContrast == .high, let highContrast {
                return UIColor(hex: isDark ? highContrast.dark : highContrast.light)
            }
            return UIColor(hex: isDark ? dark : light)
        }
    }

    // MARK: - Fonts

    /// The system font, for words. It follows the reader's text size up to `maximum`.
    static func font(_ size: CGFloat, _ weight: UIFont.Weight, maximum: CGFloat = 56) -> UIFont {
        scaled(.systemFont(ofSize: size, weight: weight), maximum: maximum)
    }

    /// The rounded system font, for numbers.
    static func numberFont(_ size: CGFloat, _ weight: UIFont.Weight, maximum: CGFloat = 56) -> UIFont {
        let descriptor = UIFont.systemFont(ofSize: size, weight: weight).fontDescriptor
        return scaled(UIFont(descriptor: descriptor.withDesign(.rounded) ?? descriptor, size: size), maximum: maximum)
    }

    private static func scaled(_ font: UIFont, maximum: CGFloat) -> UIFont {
        UIFontMetrics.default.scaledFont(for: font, maximumPointSize: maximum)
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat(hex >> 16 & 0xFF) / 255,
            green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

extension UILabel {
    convenience init(_ text: String? = nil, font: UIFont, color: UIColor = Theme.text) {
        self.init()
        self.text = text
        self.font = font
        textColor = color
        numberOfLines = 0
        adjustsFontForContentSizeCategory = true
    }
}
