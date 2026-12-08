import SwiftUI

/// Sizes of the small read-only marks, so a dot, a tag or a bar matches wherever it appears.
public enum IndicatorMetrics {
    /// A status dot. One size: the apps drew 5, 6 and 7 pt dots for the same meaning.
    public static let statusDot: CGFloat = 6
    /// How much larger a dashed status dot draws than a filled one, so its dashes stay legible.
    /// It keeps the filled dot's layout size.
    public static let dashedStatusDotOutset: CGFloat = 2
    /// The dash and gap of a dashed status dot.
    public static let statusDotDash: [CGFloat] = [1.5, 1.5]

    /// A progress bar's height: a thin line, by the radius rule a pill.
    public static let barHeight: CGFloat = 4
    /// The width of the moving segment of a bar whose progress is unknown, as a fraction of the bar.
    public static let indeterminateSegment: CGFloat = 0.3
    /// One sweep of a bar whose progress is unknown, in seconds.
    public static let indeterminatePeriod: Double = 1.4

    /// A progress ring's default stroke for a ring `side` points across: a tenth of it, never
    /// thinner than 2 pt, so a 16 pt ring and an 80 pt ring look like the same mark.
    public static func ringLineWidth(forSide side: CGFloat) -> CGFloat {
        max(ringMinimumLineWidth, side * ringLineWidthRatio)
    }
    /// The thinnest default ring stroke.
    public static let ringMinimumLineWidth: CGFloat = 2
    /// A ring's default stroke as a fraction of its side.
    public static let ringLineWidthRatio: CGFloat = 0.1
    /// The least side at which a ring's center text takes the heading style; smaller rings use
    /// the caption style, so a figure never runs into the ring.
    public static let ringHeadingMinimumSide: CGFloat = 48
    /// The least room between a ring's stroke and its center content, on each side, from
    /// ``ringHeadingMinimumSide`` up: a heading figure ("100%") never touches the stroke.
    public static let ringCenterInset: CGFloat = Spacing.xSmall
    /// The same room in a smaller ring, whose caption figure needs the space: "40%" fits whole
    /// in a 32 pt ring.
    public static let ringCaptionCenterInset: CGFloat = Spacing.xxSmall
    /// How much of the ring's inner diameter its center content may take. Kept for source
    /// compatibility: the center now keeps ``ringCenterInset`` from the stroke instead.
    public static let ringCenterRatio: CGFloat = 0.8
    /// How far a ring's center text may shrink before it truncates.
    public static let ringCenterMinimumScale: CGFloat = 0.75

    /// A week cell's side (``WeekDots``): a small mark, so its corner is ``Radius/mark``.
    public static let weekDot: CGFloat = 8
    /// Between week cells, as a fraction of their side. Kept for source compatibility: week
    /// cells now sit ``heatStripGap`` apart, as a heat strip's do.
    public static let weekDotSpacingRatio: CGFloat = heatStripGap / weekDot
    /// How strongly a partly done day shows its tint in light: one step between empty and done
    /// (paler than done), the same in week cells and heat strips. The tint alone, never over the
    /// track. Dark deepens the tint with ``partialDayDarkening`` instead; this value is used there
    /// only by callers.
    public static func partialDayOpacity(_ colorScheme: ColorScheme) -> Double {
        colorScheme == .dark ? 0.6 : 0.45
    }
    /// How far a partly done day's tint drops in brightness in dark: a deeper shade of the hue,
    /// between done and the dark track, so it reads as less than done (a paler tint would read as
    /// more on a dark column) without the grey of a see-through tint (orange to muddy brown).
    public static let partialDayDarkening: Double = 0.22
    /// The saturation a partly done day keeps in dark, with ``partialDayDarkening``: a touch
    /// quieter than done, the hue still clear.
    public static let partialDaySaturation: Double = 0.9
    /// No longer used: dark used to pale a partly done day with white, which read as more than
    /// done. Kept for source compatibility; see ``partialDayDarkening``.
    public static let partialDayLift: Double = 0.45
    /// A day off's dot, as a fraction of its cell's side: a small track dot that keeps the day's
    /// place, so a row with days off still reads as a week.
    public static let dayOffDotRatio: CGFloat = 1.0 / 3.0

    /// A heat strip's cell height.
    public static let heatStripHeight: CGFloat = 12
    /// Between heat strip cells.
    public static let heatStripGap: CGFloat = 2
    /// The narrowest heat strip cell as drawn: never narrower than the strip is tall (a strip
    /// too narrow for every day shows its newest whole weeks). Kept for source compatibility.
    public static let heatStripMinimumCell: CGFloat = heatStripHeight

    /// A level meter's height.
    public static let levelMeterHeight: CGFloat = 6
    /// Segments in a level meter, like the hardware meters it imitates.
    public static let levelMeterSegments = 24
    /// Between level meter segments.
    public static let levelMeterGap: CGFloat = 1.5

    /// A chip's height: a small mark, so its corner is ``Radius/small``.
    public static let chipHeight: CGFloat = 20
    /// A chip's corner, by the radius rule for its height.
    public static let chipRadius: CGFloat = Radius.forHeight(chipHeight)
    /// Room between a chip's edge and its text.
    public static let chipPadding: CGFloat = Spacing.xSmall + Spacing.xxSmall
    /// Between a chip's glyph and its text.
    public static let chipGlyphSpacing: CGFloat = Spacing.xxSmall
}
