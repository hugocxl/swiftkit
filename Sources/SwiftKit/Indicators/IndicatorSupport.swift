import SwiftUI

// Shared by the sidebar and indicator families: a glyph's color on a filled tint, the ink of an
// optional tint, the VoiceOver label every indicator takes, and the built-in strings.

/// The one glyph color on a filled tint (a done check): a deep shade of the same hue, on every
/// hue. One rule, so a column of done items reads as one set (white on blue beside dark on green
/// read as two marks), and contrast-safe: deep enough for WCAG's 3:1 for graphics on the
/// lightest and the deepest system hues alike.
enum GlyphContrast {
    /// The least contrast the glyph needs against its fill: WCAG's minimum for graphics (1.4.11).
    static let minimumContrast: Double = 3
    /// How much black the glyph mixes into the fill: a shade of the same hue, not a black hole
    /// in it, yet deep enough to clear ``minimumContrast`` on indigo and purple.
    static let darkShadeMix: Double = 0.8

    /// WCAG relative luminance of a resolved color.
    static func luminance(_ color: Color.Resolved) -> Double {
        0.2126 * Double(color.linearRed) + 0.7152 * Double(color.linearGreen) + 0.0722 * Double(color.linearBlue)
    }

    /// WCAG contrast ratio between two luminances.
    static func contrast(_ first: Double, _ second: Double) -> Double {
        (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    static func glyph(on fill: Color.Resolved) -> Color {
        Color(fill).mix(with: .black, by: darkShadeMix)
    }
}

extension View {
    /// Colors a glyph (a check, a selected day's number) drawn on a fill of `tint`. With no tint
    /// the fill is the environment's `.tint`, which a component can't read; the app's accent
    /// color stands in for it, so pass `tint:` when an ancestor sets a light `.tint(_:)`.
    func glyphStyle(onFill tint: Color?) -> some View {
        modifier(GlyphOnFill(tint: tint))
    }
}

private struct GlyphOnFill: ViewModifier {
    let tint: Color?
    @Environment(\.self) private var environment

    func body(content: Content) -> some View {
        content.foregroundStyle(GlyphContrast.glyph(on: (tint ?? .accentColor).resolve(in: environment)))
    }
}

extension Optional where Wrapped == Color {
    /// Text and glyphs on the tint's own wash: the tint's ink, or the environment's tint.
    var inkStyle: AnyShapeStyle {
        if let self { AnyShapeStyle(self.ink) } else { AnyShapeStyle(.tint) }
    }
}

extension View {
    /// One accessibility element for a read-only mark: its title (or `fallback`) and value, and
    /// the title with the value as a tooltip when the caller named it.
    func indicatorAccessibility(_ title: Text?, fallback: LocalizedStringResource, value: Text) -> some View {
        modifier(IndicatorAccessibility(title: title, fallback: fallback, value: value))
    }
}

private struct IndicatorAccessibility: ViewModifier {
    let title: Text?
    let fallback: LocalizedStringResource
    let value: Text

    func body(content: Content) -> some View {
        let labelled = content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title ?? Text(fallback))
            .accessibilityValue(value)
        if let title {
            labelled.help(Text("\(title): \(value)"))
        } else {
            labelled
        }
    }
}

/// Strings the kit writes itself.
enum KitStrings {
    static let progress: LocalizedStringResource = "Progress"
    static let week: LocalizedStringResource = "Week"
    static let days: LocalizedStringResource = "Days"
    static let inputLevel: LocalizedStringResource = "Input level"
    static let done: LocalizedStringResource = "Done"
    static let notDone: LocalizedStringResource = "Not done"
    static let busy: LocalizedStringResource = "Has events"
    static let removeOne: LocalizedStringResource = "Remove One"
    static let analyzing: LocalizedStringResource = "Analyzing…"
    static let previousMonth: LocalizedStringResource = "Previous Month"
    static let nextMonth: LocalizedStringResource = "Next Month"
}
