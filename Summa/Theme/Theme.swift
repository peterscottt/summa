import SwiftUI

/// Colors and type from docs/summa-app-visual-direction.md.
enum Theme {
    static let eggshell = Color(hex: 0xF0EAD6)
    static let lightEggshell = Color(hex: 0xFBF8EE)
    static let green = Color(hex: 0x1E4D3B)
    static let text = Color(hex: 0x2A2020)
    static let quiet = Color(hex: 0x6B5D55)
    static let hairline = Color(hex: 0xD3CBB0)

    /// Empty part of a progress line.
    static let track = Color(hex: 0xD9D2BA)
    /// Border of quiz options that were neither picked nor right.
    static let faint = Color(hex: 0xA3978B)
    /// The dark edge under the green main button.
    static let greenEdge = Color(hex: 0x0F2A20)
    /// The darker edge under the eggshell main button on green screens.
    static let eggshellEdge = Color(hex: 0xB3AA8E)

    /// Gloock, for titles, big numbers and buttons.
    static func display(_ size: CGFloat) -> Font {
        return .custom("Gloock", size: size)
    }

    /// Source Serif 4, for reading text and labels.
    static func serif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        return .custom("Source Serif 4", size: size).weight(weight)
    }

    /// Small uppercase label style: 12pt semibold with wide tracking.
    static let labelFont = serif(12, weight: .semibold)
    static let labelTracking: CGFloat = 1.9

    static let readingFont = serif(18)
    static let readingLineSpacing: CGFloat = 5
    static let pagePadding: CGFloat = 24
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension View {
    /// The small green uppercase label used all over the app.
    func summaLabel(color: Color = Theme.green, tracking: CGFloat = Theme.labelTracking) -> some View {
        return font(Theme.labelFont)
            .tracking(tracking)
            .textCase(.uppercase)
            .foregroundStyle(color)
    }
}
