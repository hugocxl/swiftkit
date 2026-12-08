import SwiftUI

/// The short mark at a field's leading edge that says what the value is: a letter ("X", "W")
/// or a glyph (rotation, corner radius), secondary. A glyph is the control glyph
/// (`controlGlyph()`), the same size and weight as icon buttons and segments. Write a letter as
/// a string literal (`prefix: "X"`) and a glyph as `.symbol("angle")`.
///
/// In a ``NumberField`` the prefix is also the scrub handle: drag it sideways to change the value.
public struct FieldPrefix: View, ExpressibleByStringLiteral {
    private enum Mark {
        case text(Text)
        case symbol(String)
        case corner
    }

    private let mark: Mark

    /// A letter or a short word, localized.
    public init(_ text: LocalizedStringKey) {
        mark = .text(Text(text))
    }

    /// A letter or a short word shown as is.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ text: S) {
        mark = .text(Text(text))
    }

    /// An SF Symbol.
    public init(systemImage: String) {
        mark = .symbol(systemImage)
    }

    /// A letter written as a string literal.
    nonisolated public init(stringLiteral value: String) {
        mark = .text(Text(LocalizedStringKey(value)))
    }

    /// An SF Symbol prefix: `prefix: .symbol("angle")`.
    public static func symbol(_ systemImage: String) -> FieldPrefix {
        FieldPrefix(systemImage: systemImage)
    }

    /// A corner radius's prefix: one rounded corner, as a design tool marks it. SF Symbols has
    /// no single corner (its rounded rectangles read as a shape, not a radius), so the kit draws
    /// this one mark at a symbol's size and stroke.
    public static var cornerRadius: FieldPrefix {
        FieldPrefix(mark: .corner)
    }

    private init(mark: Mark) {
        self.mark = mark
    }

    public var body: some View {
        Group {
            switch mark {
            case .text(let text):
                KitText(text, role: .label)
                    .lineLimit(1)
                    .fixedSize()
            case .symbol(let name):
                Image(systemName: name)
                    .controlGlyph()
                    .foregroundStyle(FieldColors.glyph(.quiet))
            case .corner:
                CornerMark()
                    .stroke(FieldColors.glyph(.quiet), style: StrokeStyle(lineWidth: Stroke.glyph, lineCap: .round))
                    .frame(width: FieldMetrics.cornerMarkSize, height: FieldMetrics.cornerMarkSize)
                    .flipsForRightToLeftLayoutDirection(true)
            }
        }
        .frame(minWidth: FieldMetrics.prefixWidth)
        .accessibilityHidden(true)
    }
}

/// One rounded corner, top leading: an edge up the leading side turning into the top edge.
private struct CornerMark: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = rect.width * FieldMetrics.cornerMarkRadiusRatio
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: rect.minY), tangent2End: CGPoint(x: rect.minX + radius, y: rect.minY),
            radius: radius)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

/// A control glyph the kit draws because SF Symbols has no close match to the design reference
/// (Figma UI3's properties panel): four arrows collapsing to the centre, the flip pair, and the
/// alignment actions as solid bars against a line. Each draws at a body-size symbol's box
/// (``GlyphMetrics/size``) and stroke (``Stroke/glyph``) in the foreground style, so it takes
/// ``FieldColors/glyph(_:isEnabled:)`` exactly as the SF Symbols beside it do. Pass one to
/// ``IconButton/init(_:glyph:role:emphasis:action:)``; use it as a view anywhere else.
public enum KitGlyph: Hashable, Sendable, CaseIterable {
    /// Four arrows pointing in to the centre (collapse, as auto layout's).
    case collapse
    /// Two outline triangles facing a vertical centre line (▷|◁).
    case flipHorizontal
    /// The horizontal flip turned a quarter: the exact mirrored pair, at the same weight.
    case flipVertical
    /// Two solid bars against a line on their leading (left) edge.
    case alignLeft
    /// Two solid bars centred on a vertical line.
    case alignHorizontalCenter
    /// Two solid bars against a line on their right edge.
    case alignRight
    /// Two solid bars hanging from a line on top.
    case alignTop
    /// Two solid bars centred on a horizontal line.
    case alignVerticalCenter
    /// Two solid bars standing on a line at the bottom.
    case alignBottom
    /// One square corner, top leading (a corner style: sharp).
    case cornerSquare
    /// One rounded corner, top leading: a circular arc (a corner style: rounded).
    case cornerRounded
    /// One continuous corner, top leading: a long curve with no straight run (a corner style:
    /// squircle).
    case cornerSquircle
}

extension KitGlyph: View {
    public var body: some View {
        mark
            .frame(width: GlyphMetrics.size, height: GlyphMetrics.size)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var mark: some View {
        let stroke = StrokeStyle(lineWidth: Stroke.glyph, lineCap: .round, lineJoin: .round)
        switch self {
        case .collapse:
            CollapseMark().stroke(style: StrokeStyle(lineWidth: Stroke.glyph, lineCap: .round, lineJoin: .miter))
        case .flipHorizontal:
            FlipMark(isVertical: false).stroke(style: stroke)
        case .flipVertical:
            FlipMark(isVertical: true).stroke(style: stroke)
        case .alignLeft:
            AlignGlyph(position: .leading, isVertical: false)
        case .alignHorizontalCenter:
            AlignGlyph(position: .center, isVertical: false)
        case .alignRight:
            AlignGlyph(position: .trailing, isVertical: false)
        case .alignTop:
            AlignGlyph(position: .leading, isVertical: true)
        case .alignVerticalCenter:
            AlignGlyph(position: .center, isVertical: true)
        case .alignBottom:
            AlignGlyph(position: .trailing, isVertical: true)
        case .cornerSquare:
            CornerStyleMark(style: .square).stroke(style: stroke)
        case .cornerRounded:
            CornerStyleMark(style: .rounded).stroke(style: stroke)
        case .cornerSquircle:
            CornerStyleMark(style: .squircle).stroke(style: stroke)
        }
    }
}

/// Maps a point drawn for the horizontal glyph to the vertical one: a transpose about the box's
/// diagonal, so the vertical glyph is the horizontal one exactly, its bars in reading order.
private func transposed(_ point: CGPoint, in rect: CGRect, _ isVertical: Bool) -> CGPoint {
    guard isVertical else { return point }
    return CGPoint(x: rect.minX + (point.y - rect.minY), y: rect.minY + (point.x - rect.minX))
}

/// Two solid bars (long above short) against a hairline: on the left (`leading`), through their
/// centres, or on the right; `isVertical` turns it into top, middle or bottom (long on the left).
/// Drawn as strokes, as the other drawn glyphs are: the bars round-capped at their thickness,
/// the line at a hairline.
private struct AlignGlyph: View {
    let position: AlignMark.Position
    let isVertical: Bool

    var body: some View {
        ZStack {
            AlignMark(part: .line, position: position, isVertical: isVertical)
                .stroke(style: StrokeStyle(lineWidth: GlyphMetrics.alignLineWidth, lineCap: .butt))
            AlignMark(part: .bars, position: position, isVertical: isVertical)
                .stroke(style: StrokeStyle(lineWidth: GlyphMetrics.alignBarThickness, lineCap: .round))
        }
    }
}

/// One part of an alignment glyph, as centre lines to stroke.
private struct AlignMark: Shape {
    enum Part { case line, bars }
    enum Position { case leading, center, trailing }
    let part: Part
    let position: Position
    let isVertical: Bool

    func path(in rect: CGRect) -> Path {
        let g = GlyphMetrics.self
        let mid = CGPoint(x: rect.midX, y: rect.midY)
        // The group's width: the line, the gap and the long bar (centred: the long bar alone).
        let width = g.alignLineWidth + g.alignBarGap + g.alignLongBar
        var path = Path()
        func segment(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) {
            path.move(to: transposed(CGPoint(x: x0, y: y0), in: rect, isVertical))
            path.addLine(to: transposed(CGPoint(x: x1, y: y1), in: rect, isVertical))
        }
        let lineX: CGFloat
        let barStart: (CGFloat) -> CGFloat
        switch position {
        case .leading:
            lineX = mid.x - width / 2 + g.alignLineWidth / 2
            barStart = { _ in lineX + g.alignLineWidth / 2 + g.alignBarGap }
        case .center:
            lineX = mid.x
            barStart = { length in mid.x - length / 2 }
        case .trailing:
            lineX = mid.x + width / 2 - g.alignLineWidth / 2
            barStart = { length in lineX - g.alignLineWidth / 2 - g.alignBarGap - length }
        }
        switch part {
        case .line:
            segment(lineX, mid.y - g.alignLineLength / 2, lineX, mid.y + g.alignLineLength / 2)
        case .bars:
            // Round caps add half the thickness at each end: inset the centre line by it.
            let cap = g.alignBarThickness / 2
            for (length, centreY) in [(g.alignLongBar, mid.y - g.alignBarPitch / 2), (g.alignShortBar, mid.y + g.alignBarPitch / 2)] {
                let start = barStart(length)
                segment(start + cap, centreY, start + length - cap, centreY)
            }
        }
        return path
    }
}

/// ▷|◁: two outline triangles pointing at a centre line; `isVertical` turns it a quarter.
private struct FlipMark: Shape {
    let isVertical: Bool

    func path(in rect: CGRect) -> Path {
        let g = GlyphMetrics.self
        let mid = CGPoint(x: rect.midX, y: rect.midY)
        var path = Path()
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { transposed(CGPoint(x: x, y: y), in: rect, isVertical) }
        path.move(to: point(mid.x, mid.y - g.flipLineLength / 2))
        path.addLine(to: point(mid.x, mid.y + g.flipLineLength / 2))
        for side in [CGFloat(-1), 1] {
            let tip = mid.x + side * g.flipGap
            let base = tip + side * g.flipTriangleDepth
            path.move(to: point(tip, mid.y))
            path.addLine(to: point(base, mid.y - g.flipTriangleHeight / 2))
            path.addLine(to: point(base, mid.y + g.flipTriangleHeight / 2))
            path.closeSubpath()
        }
        return path
    }
}

/// One top leading corner of a shape, centred in the glyph box: square, a circular arc, or a
/// continuous curve as long as the corner's side.
private struct CornerStyleMark: Shape {
    enum Style { case square, rounded, squircle }
    let style: Style

    func path(in rect: CGRect) -> Path {
        let side = GlyphMetrics.cornerSide
        let box = CGRect(x: rect.midX - side / 2, y: rect.midY - side / 2, width: side, height: side)
        var path = Path()
        path.move(to: CGPoint(x: box.minX, y: box.maxY))
        switch style {
        case .square:
            path.addLine(to: CGPoint(x: box.minX, y: box.minY))
        case .rounded:
            let radius = side * GlyphMetrics.cornerRoundedRatio
            path.addLine(to: CGPoint(x: box.minX, y: box.minY + radius))
            path.addArc(
                tangent1End: CGPoint(x: box.minX, y: box.minY), tangent2End: CGPoint(x: box.minX + radius, y: box.minY),
                radius: radius)
        case .squircle:
            // Control points pulled into the corner: squarer than a circle's quarter, no straight run.
            let pull = side * GlyphMetrics.cornerSquircleHandle
            path.addCurve(
                to: CGPoint(x: box.maxX, y: box.minY),
                control1: CGPoint(x: box.minX, y: box.minY + pull),
                control2: CGPoint(x: box.minX + pull, y: box.minY))
        }
        path.addLine(to: CGPoint(x: box.maxX, y: box.minY))
        return path
    }
}

/// Four arrows pointing in to the centre from the corners, each a diagonal shaft with an
/// L-shaped head along its square's inner edges.
private struct CollapseMark: Shape {
    func path(in rect: CGRect) -> Path {
        let g = GlyphMetrics.self
        let mid = CGPoint(x: rect.midX, y: rect.midY)
        let inner = g.collapseGap / 2
        let outer = inner + g.collapseArrow
        var path = Path()
        for (sx, sy) in [(CGFloat(-1), CGFloat(-1)), (1, -1), (-1, 1), (1, 1)] {
            let tip = CGPoint(x: mid.x + sx * inner, y: mid.y + sy * inner)
            path.move(to: CGPoint(x: mid.x + sx * outer, y: mid.y + sy * outer))
            path.addLine(to: tip)
            // The head: along the square's inner edges, from the tip outwards.
            path.move(to: CGPoint(x: tip.x, y: mid.y + sy * outer))
            path.addLine(to: tip)
            path.addLine(to: CGPoint(x: mid.x + sx * outer, y: tip.y))
        }
        return path
    }
}

/// The inspector's control grid outside an inspector section (a popover, a sheet): rows of
/// ``FieldRow``s on one grid. When any row has an accessory (an icon button at its end), the grid
/// reserves the accessory column on every row, so the two field columns line up down the grid and
/// the accessories stand in one column; when none has, every row runs to the trailing edge, where
/// the section header's last icon ends. An ``InspectorSection`` is already a grid; a `FieldGrid`
/// inside one only stacks its rows.
///
///     FieldGrid {
///         FieldRow { NumberField("X", prefix: "X", value: $x); NumberField("Y", prefix: "Y", value: $y) }
///         FieldRow("Blend") { DropdownField("Blend", selection: $blend) { … } }
///     }
public struct FieldGrid<Content: View>: View {
    private let content: Content
    @Environment(\.isFieldGrid) private var isInsideGrid
    @State private var reservesColumn = false

    /// A grid of the rows `content` builds.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        let rows = VStack(alignment: .leading, spacing: FieldMetrics.rowGap) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
        if isInsideGrid {
            rows
        } else {
            rows.fieldGridColumns(reserving: $reservesColumn)
        }
    }
}

/// The grid's columns: the rows report whether any of them puts an accessory in the trailing
/// column; only then is the column reserved, on every row, so the field columns line up.
private struct FieldGridColumns: ViewModifier {
    @Binding var reservesColumn: Bool

    func body(content: Content) -> some View {
        content
            .padding(.trailing, reservesColumn ? FieldMetrics.accessoryGutter : 0)
            .environment(\.reservesAccessoryColumn, reservesColumn)
            .environment(\.isFieldGrid, true)
            .onPreferenceChange(UsesAccessoryColumnKey.self) { uses in
                reservesColumn = uses
            }
            // The grid answers for its rows; a grid around it has its own.
            .transformPreference(UsesAccessoryColumnKey.self) { $0 = false }
    }
}

extension View {
    /// Lays the rows inside out on the field grid: one accessory column, reserved only when a
    /// row uses it (a ``FieldGrid``'s and an ``InspectorSection``'s rows). `reserving` holds
    /// whether it is, for the grid's owner (a section's header lines its figure up with it).
    func fieldGridColumns(reserving: Binding<Bool>) -> some View {
        modifier(FieldGridColumns(reservesColumn: reserving))
    }

    /// Tells the grid around that this row puts an accessory in the trailing column, so the grid
    /// reserves it on every row.
    func usesAccessoryColumn(_ uses: Bool = true) -> some View {
        preference(key: UsesAccessoryColumnKey.self, value: uses)
    }
}

/// Whether any row of a grid puts an accessory in the trailing column.
struct UsesAccessoryColumnKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

/// One row of the inspector's control grid: controls in equal columns (one spans the row, two
/// share it), and an optional accessory (an ``IconToggle`` or ``IconButton``) in the narrow
/// trailing column. A row with an accessory (or one that is only sometimes there, an `if`)
/// makes its section keep the accessory column on every row, so the columns line up down the
/// section; in a section where no row has one, every row runs to the trailing edge.
///
///     FieldRow {
///         NumberField("Width", prefix: "W", value: $width)
///         NumberField("Height", prefix: "H", value: $height)
///     } accessory: {
///         IconToggle("Constrain Proportions", systemImage: "link", isOn: $constrains)
///     }
///
/// A title is the one way words label controls in a column: a caption-sized secondary line above
/// the row. Rows of prefixed fields need none. To leave the second column empty, pass `Spacer()`.
public struct FieldRow<Content: View, Accessory: View>: View {
    private let title: Text?
    private let content: Content
    private let accessory: Accessory
    private var spansAccessoryColumn = false

    /// A row with an optional localized title above it.
    public init(
        _ title: LocalizedStringKey? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() }
    ) {
        self.title = title.map { Text($0) }
        self.content = content()
        self.accessory = accessory()
    }

    /// A row titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        @ViewBuilder content: () -> Content,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() }
    ) {
        self.title = Text(title)
        self.content = content()
        self.accessory = accessory()
    }

    init(title: Text?, spansAccessoryColumn: Bool = false, content: Content, accessory: Accessory) {
        self.title = title
        self.spansAccessoryColumn = spansAccessoryColumn
        self.content = content
        self.accessory = accessory
    }

    public var body: some View {
        FieldRowBody(title: title, spansAccessoryColumn: spansAccessoryColumn) {
            content
        } accessory: {
            accessory
        }
    }
}

/// A word label above a field row: caption size, secondary, dimmer while disabled.
struct FieldLabel: View {
    let text: Text
    @Environment(\.isEnabled) private var isEnabled

    init(_ text: Text) {
        self.text = text
    }

    var body: some View {
        KitText(text, role: .caption)
            .foregroundStyle(isEnabled ? .secondary : .tertiary)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityHidden(true)
    }
}

/// The layout every field row shares: an optional label line, then the field columns, and the
/// accessory column when the row has an accessory, reaching into the grid's reserved gutter.
/// A row that `spansAccessoryColumn` (a slider's) runs to the trailing edge even in a grid that
/// reserves the column, as the reference panel's slider does.
struct FieldRowBody<Content: View, Accessory: View>: View {
    var title: Text?
    var spansAccessoryColumn = false
    @ViewBuilder var content: Content
    @ViewBuilder var accessory: Accessory

    /// Whether the row has an accessory slot: any accessory but none at all. A conditional one
    /// (an `if` that is false now) keeps its slot, so nothing moves when it shows.
    private var hasAccessory: Bool { Accessory.self != EmptyView.self }

    var body: some View {
        VStack(alignment: .leading, spacing: FieldMetrics.labelSpacing) {
            if let title { FieldLabel(title) }
            if hasAccessory {
                HStack(alignment: .top, spacing: FieldMetrics.columnGap) {
                    columns
                    ZStack(alignment: .top) {
                        Color.clear.frame(height: FieldMetrics.height)
                        accessory
                    }
                    .frame(width: FieldMetrics.accessoryWidth)
                }
                .reachingAccessoryColumn()
                .usesAccessoryColumn()
            } else if spansAccessoryColumn {
                columns.reachingAccessoryColumn()
            } else {
                columns
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var columns: some View {
        FieldColumnsLayout(spacing: FieldMetrics.columnGap) { content }
            .environment(\.fieldButtonFillsWidth, true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .contain)
            .modifier(OptionalAccessibilityLabel(title: title))
    }
}

/// Names a row's controls for VoiceOver by the row's title, when it has one.
private struct OptionalAccessibilityLabel: ViewModifier {
    let title: Text?

    func body(content: Content) -> some View {
        if let title {
            content.accessibilityLabel(title)
        } else {
            content
        }
    }
}

/// Equal columns across the proposed width, one per subview: one control spans the row, two
/// share it. Each column gets the row's height; controls sit at its top.
struct FieldColumnsLayout: Layout {
    var spacing: CGFloat

    private func columnWidth(_ width: CGFloat, count: Int) -> CGFloat {
        max(0, (width - spacing * CGFloat(count - 1)) / CGFloat(count))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let width =
            proposal.width
            ?? subviews.map { $0.sizeThatFits(.unspecified).width }.reduce(0, +)
            + spacing * CGFloat(subviews.count - 1)
        let column = columnWidth(width, count: subviews.count)
        let height = subviews.map { $0.sizeThatFits(ProposedViewSize(width: column, height: nil)).height }.max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let column = columnWidth(bounds.width, count: subviews.count)
        for (index, subview) in subviews.enumerated() {
            subview.place(
                at: CGPoint(x: bounds.minX + CGFloat(index) * (column + spacing), y: bounds.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: column, height: nil))
        }
    }
}

extension EnvironmentValues {
    /// Set by a section or a field grid while one of its rows uses the accessory column: the grid
    /// insets its rows by the column so the field columns line up; rows that use it reach back.
    @Entry var reservesAccessoryColumn = false
    /// Set inside a field grid or a section, so a ``FieldGrid`` there only stacks its rows.
    @Entry var isFieldGrid = false
    /// Set inside an ``InspectorSection``: rows shared with sidebar lists keep the section's
    /// rhythm instead of a list row's height.
    @Entry var isInInspectorSection = false
}

extension View {
    /// Lets a row's accessory column, reserved by the section around it, take its place at the
    /// trailing edge.
    func reachingAccessoryColumn() -> some View {
        modifier(AccessoryColumnReach(forText: false))
    }

    /// Lets text (a footer, a message) run on past the field columns, to the column's text
    /// measure.
    func reachingTextMeasure() -> some View {
        modifier(AccessoryColumnReach(forText: true))
    }
}

private struct AccessoryColumnReach: ViewModifier {
    let forText: Bool
    @Environment(\.reservesAccessoryColumn) private var reserves
    @Environment(\.isFieldGrid) private var isInGrid

    func body(content: Content) -> some View {
        let gutter = reserves ? FieldMetrics.accessoryGutter : 0
        // In a grid, text ends at the column's text measure (inside the section's trailing
        // inset by the difference); controls end at the section's trailing edge.
        let textInset = isInGrid ? InspectorMetrics.textTrailingInset - InspectorMetrics.sectionTrailingPadding : 0
        content.padding(.trailing, forText ? textInset - gutter : -gutter)
    }
}
