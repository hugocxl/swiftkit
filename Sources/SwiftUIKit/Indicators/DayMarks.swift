import SwiftUI

/// How a habit (or anything scheduled per day) stands on one day. Shared by `WeekDots` and
/// `HeatStrip` so a week and a month read the same way.
public enum DayState: Sendable, Hashable {
    /// Fully done.
    case done
    /// Partly done, 0...1 of the day's target.
    case partial(Double)
    /// Due, and gone by without being done.
    case missed
    /// Due today or later.
    case open
    /// Not a scheduled day.
    case off

    /// The state for a day from its tally: `count` of `target` done, whether it was due, and
    /// whether the day is over.
    public init(count: Int, target: Int, isScheduled: Bool, isPast: Bool) {
        let target = max(target, 1)
        if count >= target {
            self = .done
        } else if count > 0 {
            self = .partial(Double(count) / Double(target))
        } else if !isScheduled {
            self = .off
        } else {
            self = isPast ? .missed : .open
        }
    }

    /// The state for a fraction done: nil is an unscheduled day, 0 a miss, 1 or more done.
    public init(fraction: Double?) {
        guard let fraction else { self = .off; return }
        let clamped = ProgressValue.clamped(fraction)
        if clamped >= 1 {
            self = .done
        } else if clamped > 0 {
            self = .partial(clamped)
        } else {
            self = .missed
        }
    }

    /// How much of the day is done.
    var fraction: Double {
        switch self {
        case .done: 1
        case let .partial(value): ProgressValue.clamped(value)
        case .missed, .open, .off: 0
        }
    }

    /// The cell it draws: one of three fills, or a quiet dot on a day off.
    var mark: DayMark {
        switch self {
        case .off: .rest
        case .done: .full
        case .partial: fraction >= 1 ? .full : (fraction > 0 ? .partial : .empty)
        case .missed, .open: .empty
        }
    }
}

/// The one language of a day's cell in week dots and heat strips: three fills and a quiet dot.
/// Missed and still-open days both show the bare track; the dots before them say which is
/// which. A day off keeps its place with a small track dot, so every row reads as a week while
/// the scheduled days still read as the rhythm.
enum DayMark: Sendable, Hashable {
    /// Done: the tint.
    case full
    /// Partly done: one step below the tint, whatever the fraction.
    case partial
    /// Not done (missed, or still ahead): the track.
    case empty
    /// Not a scheduled day: a small track dot centred in the cell.
    case rest

    /// Draws the cell `rect` (corner `corner`) with `context`, in `tint`. A partly done day
    /// always reads as less than done and more than the track: in light the tint at
    /// ``IndicatorMetrics/partialDayOpacity(_:)`` on the column (paler); in dark a deeper shade of
    /// the tint (``IndicatorMetrics/partialDayDarkening``), toward the dark track, its hue kept so
    /// orange turns rust, never a muddy brown or a pale tint brighter than done.
    func draw(_ rect: CGRect, corner: CGFloat, in context: GraphicsContext, tint: AnyShapeStyle, colorScheme: ColorScheme) {
        let cell = Path(roundedRect: rect, cornerRadius: corner, style: .continuous)
        switch self {
        case .full:
            context.fill(cell, with: .style(tint))
        case .partial where colorScheme == .dark:
            var deeper = context
            deeper.addFilter(.brightness(-IndicatorMetrics.partialDayDarkening))
            deeper.addFilter(.saturation(IndicatorMetrics.partialDaySaturation))
            deeper.fill(cell, with: .style(tint))
        case .partial:
            var tinted = context
            tinted.opacity = IndicatorMetrics.partialDayOpacity(colorScheme)
            tinted.fill(cell, with: .style(tint))
        case .empty:
            context.fill(cell, with: .style(FieldColors.track()))
        case .rest:
            let side = min(rect.width, rect.height) * IndicatorMetrics.dayOffDotRatio
            let dot = CGRect(x: rect.midX - side / 2, y: rect.midY - side / 2, width: side, height: side)
            context.fill(Path(ellipseIn: dot), with: .style(FieldColors.track()))
        }
    }
}

extension Sequence where Element == DayState {
    /// "3 of 5 days done", counting only scheduled days.
    var daysDoneText: Text {
        let done = self.count { $0 == .done }
        let scheduled = self.count { $0 != .off }
        return Text("\(done) of \(scheduled) days done")
    }
}

/// A week as a row of square day cells at a fixed size, oldest at the leading end: the same
/// cells as ``HeatStrip`` (the tint when done, one step below it when partly done, the track when
/// not done, a small track dot on a day off), for a row that has no column to stretch a strip across. In a
/// field row's column, use a ``HeatStrip``: one habit mark, in every column.
public struct WeekDots: View {
    private let title: Text?
    private let states: [DayState]
    private let tint: Color?
    private let size: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    /// One cell per state, `size` points square, oldest first. `title` ("Morning run") names the
    /// week for VoiceOver.
    public init(_ title: LocalizedStringKey? = nil, states: [DayState], tint: Color? = nil, size: CGFloat = IndicatorMetrics.weekDot) {
        self.init(title: title.map { Text($0) }, states: states, tint: tint, size: size)
    }

    /// A week named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, states: [DayState], tint: Color? = nil, size: CGFloat = IndicatorMetrics.weekDot) {
        self.init(title: Text(title), states: states, tint: tint, size: size)
    }

    private init(title: Text?, states: [DayState], tint: Color?, size: CGFloat) {
        self.title = title
        self.states = states
        self.tint = tint
        self.size = size
    }

    public var body: some View {
        let spacing = IndicatorMetrics.heatStripGap
        let count = CGFloat(states.count)
        let style = tint.resolvedStyle
        Canvas { context, canvas in
            for (index, state) in states.enumerated() {
                let rect = CGRect(x: CGFloat(index) * (size + spacing), y: 0, width: size, height: size)
                state.mark.draw(rect, corner: Radius.forHeight(size), in: context, tint: style, colorScheme: colorScheme)
            }
        }
        .frame(width: max(0, count * size + max(0, count - 1) * spacing), height: size)
        // Oldest on the leading end in either direction, as HeatStrip does.
        .flipsForRightToLeftLayoutDirection(true)
        .indicatorAccessibility(title, fallback: KitStrings.week, value: states.daysDoneText)
    }
}

/// A period as a strip of rounded day cells stretched across the row, oldest at the leading end:
/// the tint when done, one step below it when partly done, the track when not done, a small
/// track dot on a day off. The one habit mark: a week in a field row's column (its tally after
/// it), two weeks or a month under a row.
///
/// A cell is never narrower than it is tall. When the row is too narrow for every day, the
/// strip shows the newest whole weeks that fit, so it never draws slivers or a cut week; a
/// single week always shows whole, its cells shrunk to smaller squares (centred in the strip's
/// height) rather than pills.
public struct HeatStrip: View {
    private let title: Text?
    private let states: [DayState]
    private let tint: Color?
    private let height: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    /// One cell per state, oldest first. `title` names the strip for VoiceOver.
    public init(_ title: LocalizedStringKey? = nil, states: [DayState], tint: Color? = nil, height: CGFloat = IndicatorMetrics.heatStripHeight) {
        self.init(title: title.map { Text($0) }, states: states, tint: tint, height: height)
    }

    /// One cell per state, named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, states: [DayState], tint: Color? = nil, height: CGFloat = IndicatorMetrics.heatStripHeight) {
        self.init(title: Text(title), states: states, tint: tint, height: height)
    }

    /// One cell per value (0...1 done, nil for a day off), oldest first.
    public init(_ title: LocalizedStringKey? = nil, values: [Double?], tint: Color? = nil, height: CGFloat = IndicatorMetrics.heatStripHeight) {
        self.init(title: title.map { Text($0) }, states: values.map(DayState.init(fraction:)), tint: tint, height: height)
    }

    /// One cell per value, named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, values: [Double?], tint: Color? = nil, height: CGFloat = IndicatorMetrics.heatStripHeight) {
        self.init(title: Text(title), states: values.map(DayState.init(fraction:)), tint: tint, height: height)
    }

    private init(title: Text?, states: [DayState], tint: Color?, height: CGFloat) {
        self.title = title
        self.states = states
        self.tint = tint
        self.height = height
    }

    public var body: some View {
        let style = tint.resolvedStyle
        Canvas { context, size in
            let gap = IndicatorMetrics.heatStripGap
            let shown = Self.visibleStates(states, width: size.width, cellHeight: size.height, gap: gap)
            let cell = Self.cellSize(count: shown.count, width: size.width, height: size.height, gap: gap)
            let top = (size.height - cell.height) / 2
            let corner = Radius.forHeight(cell.height)
            for (index, state) in shown.enumerated() {
                let rect = CGRect(x: CGFloat(index) * (cell.width + gap), y: top, width: cell.width, height: cell.height)
                state.mark.draw(rect, corner: corner, in: context, tint: style, colorScheme: colorScheme)
            }
        }
        .frame(height: height)
        .flipsForRightToLeftLayoutDirection(true)
        .indicatorAccessibility(title, fallback: KitStrings.days, value: states.daysDoneText)
    }

    /// A cell's size for `count` cells across `width`, `height` tall, `gap` apart: as wide as the
    /// width allows, never narrower than tall; when even that doesn't fit, a smaller square.
    static func cellSize(count: Int, width: CGFloat, height: CGFloat, gap: CGFloat) -> CGSize {
        let count = max(count, 1)
        let across = max(0, (width - gap * CGFloat(count - 1)) / CGFloat(count))
        return across >= height ? CGSize(width: across, height: height) : CGSize(width: across, height: across)
    }

    /// The newest states that fit `width` with cells at least `cellHeight` wide: all of them
    /// when they fit, else the newest whole weeks that do. A week is never cut: one that doesn't
    /// fit at `cellHeight` draws smaller square cells (``cellSize(count:width:height:gap:)``).
    static func visibleStates(_ states: [DayState], width: CGFloat, cellHeight: CGFloat, gap: CGFloat) -> [DayState] {
        let week = 7
        let fitting = Int(((width + gap) / (max(cellHeight, 1) + gap)).rounded(.down))
        guard fitting < states.count, states.count > week else { return states }
        return Array(states.suffix(max(fitting - fitting % week, week)))
    }
}
