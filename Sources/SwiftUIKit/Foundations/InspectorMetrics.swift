import SwiftUI

/// Inspector column metrics. One place, so a custom row lines up with the library's rows.
///
/// The column is one grid: a section's rows are two equal field columns and a narrow trailing
/// accessory column (``FieldMetrics``), and the section header's icon buttons sit in that same
/// trailing column.
public enum InspectorMetrics {
    /// A section's leading inset, and the leading inset of the bars pinned over the column.
    public static let sectionPadding: CGFloat = Spacing.large
    /// A section's trailing inset: smaller than the leading one, since the accessory column's
    /// icon buttons carry their own room around their glyphs.
    public static let sectionTrailingPadding: CGFloat = Spacing.small
    /// A section's top inset, above its header. An empty addable section is this, its header
    /// row and this again: 48 pt, as a design tool's Fill or Effects before one is added.
    public static let sectionTopPadding: CGFloat = Spacing.small + Spacing.xxSmall
    /// A section's bottom inset, below its last row or footer: 18 pt, as the reference panel
    /// leaves below its last field.
    public static let sectionBottomPadding: CGFloat = Spacing.large + Spacing.xxSmall
    /// Above an inspector or sidebar empty state's glyph, under the bar: the column's empty state
    /// is top-aligned, as the sections it stands for would be.
    public static let emptyStateTopPadding: CGFloat = Spacing.xLarge * 2
    /// A section's top inset when it has no header, so its first row sits as far from the
    /// divider above as the last row of a section sits from the divider below.
    public static let untitledSectionTopPadding: CGFloat = sectionBottomPadding
    /// Between a section's header row and its first row: more than between rows, so the title
    /// reads as the section's and the rows breathe under it.
    public static let sectionSpacing: CGFloat = Spacing.medium + Spacing.xxSmall
    /// Between rows inside a section.
    public static let rowSpacing: CGFloat = FieldMetrics.rowGap
    /// Between a section's rows and its footer.
    public static let footerSpacing: CGFloat = Spacing.small + Spacing.xxSmall
    /// How far text that runs the full column (footers, messages) stops short of the column's
    /// trailing edge: the leading inset's measure, so text lines end where they begin.
    public static let textTrailingInset: CGFloat = sectionPadding
    /// A fact row's least height (``InspectorValueRow``), so a run of facts reads as one table.
    public static let valueRowHeight: CGFloat = 22
    /// The height of the page bar and the header bar, so a column keeps its top edge when it
    /// switches between them.
    public static let barHeight: CGFloat = FieldMetrics.height + Spacing.small * 2
    /// The slot a message's symbol takes, so the text of an info, a warning and an error
    /// starts on one x whatever the symbol's width.
    public static let messageSymbolWidth: CGFloat = 16
    /// An item row's glyph slot (``InspectorItemRow``): wide enough for the widest kind glyph
    /// (a video camera), so every item's name starts on one x.
    public static let itemGlyphWidth: CGFloat = Spacing.large + Spacing.xxSmall
    /// The least width of one page's segment in the page bar. Fewer than this and the bar becomes
    /// a dropdown of pages.
    public static let minimumPageTabWidth: CGFloat = 32

    /// Sizes of the picture controls, so tiles, swatches and grids match wherever they appear.
    public enum Control {
        /// How far a selection ring reaches outside the item it marks. Grids leave at least this
        /// much around and between their items so the ring is never clipped or touching.
        public static let selectionRingReach: CGFloat = Stroke.selection + Stroke.selectionGap
        /// How far a choice grid's focus border sits outside its items: past their selection
        /// rings, with a gap.
        public static let focusBorderOutset: CGFloat = selectionRingReach + Stroke.selectionGap
        /// A palette color circle's diameter.
        public static let swatchDiameter: CGFloat = 16
        /// A gallery button's preview slot: a field's prefix slot, so its value starts where
        /// every other field's value starts.
        public static let galleryPreviewSize = CGSize(width: FieldMetrics.prefixWidth, height: FieldMetrics.prefixWidth)
        /// An alignment grid's dot at rest.
        public static let alignmentDot: CGFloat = 3
        /// The bars that mark the chosen point of an alignment grid: three lines, the middle
        /// one shorter, as stacked content.
        public static let alignmentBarLengths: [CGFloat] = [10, 6, 8]
        /// An alignment bar's thickness.
        public static let alignmentBarThickness: CGFloat = 2
        /// Between alignment bars.
        public static let alignmentBarSpacing: CGFloat = 2
        /// A constraints box's inner rectangle, the layer: landscape, as a design tool draws it.
        public static let constraintsLayerSize = CGSize(width: 55, height: 38)
        /// A pinned edge's bar, measured along the edge it pins (left and right bars lie flat,
        /// top and bottom bars stand).
        public static let constraintsPinnedLength: CGFloat = 14
        /// A pinned edge's bar across: bolder than an unpinned line, so pins read at a glance.
        public static let constraintsPinnedThickness: CGFloat = 2.5
        /// An unpinned edge's line, along the edge.
        public static let constraintsLineLength: CGFloat = 12
        /// How long a top or bottom mark is beside a left or right one: shorter, since the box
        /// has less room above and below the layer than beside it.
        public static let constraintsStandingRatio: CGFloat = 0.65
        /// An unpinned edge's line across: a hairline.
        public static let constraintsLineThickness: CGFloat = Stroke.hairline
    }
}

/// Field and control-grid metrics: every field, segmented control and icon button is one height,
/// one radius and sits on one grid of two equal columns plus a trailing accessory column.
public enum FieldMetrics {
    /// A field's height: number, text and dropdown fields, segmented controls, icon buttons and
    /// slider rows.
    public static let height: CGFloat = 28
    /// A field button's height inside a list row (`.controlSize(.small)`): a field less 4 pt above
    /// and below, so it fits a 28 pt sidebar row (``SidebarMetrics/rowHeight``) without growing it,
    /// the height of a ``Chip``. The one control off the field height.
    public static let compactHeight: CGFloat = height - Spacing.xSmall * 2
    /// A field's corner radius.
    public static let radius: CGFloat = Radius.tile
    /// Room between a field's edge and its content.
    public static let padding: CGFloat = Spacing.small
    /// The slot a prefix (a letter or a glyph) takes, so values start on one x in every field.
    public static let prefixWidth: CGFloat = 14
    /// The corner radius prefix's mark (``FieldPrefix/cornerRadius``): a symbol's cap height.
    public static let cornerMarkSize: CGFloat = 10
    /// How much of the corner mark's side its curve takes.
    public static let cornerMarkRadiusRatio: CGFloat = 0.5
    /// Between a prefix and the value.
    public static let prefixSpacing: CGFloat = Spacing.xSmall + Spacing.xxSmall
    /// Room above and below a multi-line field's text.
    public static let textVerticalPadding: CGFloat = Spacing.xSmall + Spacing.xxSmall
    /// Between field columns.
    public static let columnGap: CGFloat = Spacing.small
    /// Between field rows.
    public static let rowGap: CGFloat = Spacing.small

    /// The height of a control that spans `rows` field rows and the gaps between them, so a
    /// multi-row control (an alignment grid, a constraints box, a note field) stays on the grid:
    /// 28, 64, 100 pt.
    public static func height(rows: Int) -> CGFloat {
        let rows = CGFloat(max(1, rows))
        return height * rows + rowGap * (rows - 1)
    }
    /// Between a word label and the field under it.
    public static let labelSpacing: CGFloat = Spacing.xSmall
    /// The trailing accessory column's width: one icon button.
    public static let accessoryWidth: CGFloat = height
    /// The room the accessory column takes beside the field columns, gap included.
    public static let accessoryGutter: CGFloat = accessoryWidth + columnGap
    /// An icon button's side, the same as a field's height so it lines up with a row.
    public static let iconButtonSize: CGFloat = height
    /// How far a segment's raised tile sits inside the segmented control's edge.
    public static let segmentInset: CGFloat = Spacing.xxSmall
    /// A segment tile's corner: the field's radius less the inset, so the corners run parallel.
    public static let segmentRadius: CGFloat = radius - segmentInset
    /// A raised tile's shadow blur and its drop.
    public static let tileShadowRadius: CGFloat = 1
    /// How far a raised tile's shadow falls below it.
    public static let tileShadowOffset: CGFloat = 0.5
    /// The chevron tile of a split field (a number with a menu of presets): square, a field's
    /// height wide.
    public static let menuButtonWidth: CGFloat = height
    /// The gap between tiles that belong together (a split field's two parts, an action
    /// group's buttons): the column showing through, never a drawn line.
    public static let tileGap: CGFloat = Spacing.xxSmall
    /// The corner of an edge where a tile joins its neighbour: nearly square.
    public static let joinedRadius: CGFloat = 2
    /// A color field's swatch.
    public static let colorSwatchSize: CGFloat = 14
    /// The one compact number width: a color field's opacity and a slider's value field, wide
    /// enough for "100%" or "−12.5 dB".
    public static let compactFieldWidth: CGFloat = 64
    /// A color field's popover.
    public static let colorPopoverWidth: CGFloat = 240
    /// A color swatch's corner.
    public static let colorSwatchRadius: CGFloat = 3
    /// A checkbox's side: the prefix slot's, so a checkbox reads at the size of a field's glyph.
    public static let checkboxSize: CGFloat = 14
    /// A checkbox's corner.
    public static let checkboxRadius: CGFloat = 3
    /// A slider's track: a capsule in a field's fill with a hairline edge, centred in the
    /// field-high row; two thirds of a field, as the reference's 16 pt track beside 24 pt fields.
    public static let sliderTrackHeight: CGFloat = 18
    /// A slider's thumb: a white disc exactly the track's height, so it sits inside the capsule.
    public static let sliderThumbDiameter: CGFloat = sliderTrackHeight
    /// The dot that marks a slider's detent (zero on a range through it, or a given value).
    public static let sliderDetentDot: CGFloat = 4
    /// How much a slider's thumb grows while it is dragged.
    public static let sliderThumbPressedScale: CGFloat = 1.1
    /// A slider thumb's shadow blur.
    public static let thumbShadowRadius: CGFloat = 1.5
    /// How close to zero a dragged bipolar slider snaps onto it, in points.
    public static let sliderDetentSnap: CGFloat = 4
    /// Points of horizontal drag on a field's prefix per step of its value.
    public static let scrubPointsPerStep: CGFloat = 2
    /// How many steps one arrow key press or one scrub step takes with Shift held.
    public static let largeStepMultiplier: Double = 10
}

/// The geometry of the glyphs the kit draws where SF Symbols has no close match (``KitGlyph``),
/// measured from Figma UI3's properties panel and drawn at a body-size symbol's box and stroke.
public enum GlyphMetrics {
    /// The box a drawn glyph takes: a body-size, medium-scale SF Symbol's.
    public static let size: CGFloat = 16
    /// An alignment glyph's line (the edge or centre aligned to): a hairline.
    public static let alignLineWidth: CGFloat = Stroke.hairline
    /// An alignment glyph's line length, across its bars.
    public static let alignLineLength: CGFloat = 15
    /// An alignment glyph's solid bars: their thickness, rounded ends.
    public static let alignBarThickness: CGFloat = 2.25
    /// The long and the short bar of an alignment glyph.
    public static let alignLongBar: CGFloat = 11
    public static let alignShortBar: CGFloat = 7
    /// From one bar's centre to the other's.
    public static let alignBarPitch: CGFloat = 6
    /// Between an edge line and the bars' ends.
    public static let alignBarGap: CGFloat = 2.5
    /// A flip glyph: each outline triangle's depth (towards the centre line) and height.
    public static let flipTriangleDepth: CGFloat = 4.5
    public static let flipTriangleHeight: CGFloat = 8
    /// Between the centre line and a triangle's tip.
    public static let flipGap: CGFloat = 2
    /// A flip glyph's centre line length.
    public static let flipLineLength: CGFloat = 13.5
    /// A corner style glyph's side: the corner drawn from its leading edge to its top edge.
    public static let cornerSide: CGFloat = 12
    /// A rounded corner glyph's radius, as a fraction of its side.
    public static let cornerRoundedRatio: CGFloat = 0.45
    /// A squircle corner glyph's curve handles, as a fraction of its side from the corner: closer
    /// than a circle's (0.45), so the curve is squarer and runs the whole side.
    public static let cornerSquircleHandle: CGFloat = 0.2
    /// A collapse glyph: each of its four arrows' square, and the room between them at the centre.
    public static let collapseArrow: CGFloat = 4.5
    public static let collapseGap: CGFloat = 5
}
