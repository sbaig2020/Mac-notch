import AppKit
import Defaults
import SwiftUI

/// Open-notch colours that follow the system appearance. Resolved by AppKit at draw
/// time, so there is no per-frame cost and no view state. The closed notch stays black.
enum NotchTheme {
    private static func dynamic(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isLight = appearance.bestMatch(from: [.darkAqua, .aqua]) == .aqua
            return (isLight && Defaults[.followSystemTheme]) ? light : dark
        })
    }

    /// Text, icons and fills that are white on the dark panel.
    static let primary = dynamic(light: NSColor(white: 0.08, alpha: 1), dark: .white)
    /// Colour for content drawn on top of `primary`-filled shapes (e.g. play button glyph).
    static let onPrimary = dynamic(light: .white, dark: .black)
    /// Open panel background.
    static let background = dynamic(light: NSColor(white: 0.96, alpha: 1), dark: .black)
}
