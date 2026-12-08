import SwiftUI

/// The spacing scale every component uses: the system's own steps. Anything else is a smell.
public enum Spacing {
    public static let xxSmall: CGFloat = 2
    public static let xSmall: CGFloat = 4
    public static let small: CGFloat = 8
    public static let medium: CGFloat = 12
    public static let large: CGFloat = 16
    public static let xLarge: CGFloat = 20
}

/// Corner radii, named by what they round so every container of a kind matches.
///
/// The rule for marks and controls is set by height (``forHeight(_:)``): up to 8 pt tall
/// (meter segments, heat cells) ``mark``; up to 20 pt (tags, small tiles, swatch squares)
/// ``small``; field-sized (28 pt: fields, tiles, icon buttons) ``tile``. Larger containers take
/// ``container`` or ``card``. Tracks and thumbs (a slider's, a progress bar's) are pills.
public enum Radius {
    /// Tiny marks up to 8 pt tall: a level meter's segments, a heat strip's cells.
    public static let mark: CGFloat = 1
    /// Small marks up to 20 pt tall: tags, timeline-like clips, tiny thumbnails.
    public static let small: CGFloat = 4
    /// Swatches, tiles and selection rings.
    public static let tile: CGFloat = 6
    /// Grouped containers, thumbnails, buttons that hold previews.
    public static let container: CGFloat = 8
    /// Cards inside a column (widgets, inset cards).
    public static let card: CGFloat = 12

    /// The radius of a mark or control `height` points tall: ``mark`` up to 8 pt, ``small`` up
    /// to 20 pt, ``tile`` above.
    public static func forHeight(_ height: CGFloat) -> CGFloat {
        if height <= 8 { return mark }
        if height <= 20 { return small }
        return tile
    }
}

/// Line widths, so every hairline, ring and stroke of a kind matches.
public enum Stroke {
    /// Edges of tiles, swatches and grouped containers.
    public static let hairline: CGFloat = 1
    /// A raised tile's top highlight in dark.
    public static let highlight: CGFloat = 0.5
    /// The accent ring around a selected tile, swatch or day.
    public static let selection: CGFloat = 2
    /// Room between a selected item and its ring.
    public static let selectionGap: CGFloat = 2
    /// A checkbox's outline.
    public static let checkbox: CGFloat = 1.5
    /// A mark the kit draws beside SF Symbols (the corner radius prefix): a regular body-size
    /// symbol's stroke, so it reads as one of them.
    public static let glyph: CGFloat = 1.25
}

/// Opacities, named by what they do, so a wash or a dimmed row reads the same everywhere.
public enum Opacity {
    /// A tint's wash (``FieldColors/onWash(_:)``), the one tinted fill: behind an on mode toggle,
    /// a tag in a state, a selected day. Strong enough to read the hue in light mode, faint
    /// enough that the label stays the figure.
    public static let wash: Double = 0.15
    /// How much `.primary` is mixed into a tint for text on its own wash.
    public static let inkMix: Double = 0.45
    /// A completed or inactive row.
    public static let dimmed: Double = 0.6
    /// Faint marks: out-of-month days, a group's edge, an unfilled track.
    public static let faint: Double = 0.5
}

/// Column widths for `NavigationSplitView` sidebars and `.inspector` columns.
public enum ColumnWidth {
    public static let sidebar: (min: CGFloat, ideal: CGFloat, max: CGFloat) = (200, 260, 400)
    public static let inspector: (min: CGFloat, ideal: CGFloat, max: CGFloat) = (260, 320, 480)
}

extension Animation {
    /// Interface changes: panes opening, rows appearing, selections moving.
    public static let interface = Animation.snappy(duration: 0.25)
}

/// The least size of a control's hit area, so a small mark (a checkbox, a swatch) is easy to hit
/// without changing how it looks.
public enum HitArea {
    /// The least width and height of a hit area.
    public static let minimum: CGFloat = 20
}
