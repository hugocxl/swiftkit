import SwiftUI

// Progress marks draw with Canvas and shapes only: no AppKit or UIKit views, so a column full
// of them never adds constraint work to a split view while it resizes.

/// A thin capsule filled to `value` (0...1) in the tint, from the leading edge.
public struct ProgressBar: View {
    private let title: Text?
    private let value: Double
    private let tint: Color?
    private let height: CGFloat

    /// A bar filled to `value`, clamped to 0...1. `title` ("Steps") names it for VoiceOver and
    /// its tooltip; `tint` nil follows the environment's `.tint`.
    public init(_ title: LocalizedStringKey? = nil, value: Double, tint: Color? = nil, height: CGFloat = IndicatorMetrics.barHeight) {
        self.init(title: title.map { Text($0) }, value: value, tint: tint, height: height)
    }

    /// A bar named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, value: Double, tint: Color? = nil, height: CGFloat = IndicatorMetrics.barHeight) {
        self.init(title: Text(title), value: value, tint: tint, height: height)
    }

    init(title: Text?, value: Double, tint: Color?, height: CGFloat) {
        self.title = title
        self.value = ProgressValue.clamped(value)
        self.tint = tint
        self.height = height
    }

    public var body: some View {
        Canvas { context, size in
            let radius = size.height / 2
            context.fill(Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: radius), with: .style(FieldColors.track()))
            guard value > 0 else { return }
            // A sliver of progress still shows as a dot rather than vanishing.
            let width = max(size.width * value, size.height)
            context.fill(Path(roundedRect: CGRect(x: 0, y: 0, width: width, height: size.height), cornerRadius: radius), with: .style(tint.resolvedStyle))
        }
        .frame(height: height)
        .flipsForRightToLeftLayoutDirection(true)
        .indicatorAccessibility(title, fallback: KitStrings.progress, value: Text(ProgressValue.percent(value)))
    }
}

/// A bar for work whose progress is unknown: a segment sweeping along the track. Still, at the
/// middle, when Reduce Motion is on.
struct IndeterminateProgressBar: View {
    let title: Text?
    var tint: Color? = nil
    var height: CGFloat = IndicatorMetrics.barHeight

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let track = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height / 2)
                context.fill(track, with: .style(FieldColors.track()))
                let segment = size.width * IndicatorMetrics.indeterminateSegment
                let period = IndicatorMetrics.indeterminatePeriod
                let phase = reduceMotion
                    ? 0.5
                    : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: period) / period
                let x = (size.width + segment) * phase - segment
                var clipped = context
                clipped.clip(to: track)
                clipped.fill(
                    Path(roundedRect: CGRect(x: x, y: 0, width: segment, height: size.height), cornerRadius: size.height / 2),
                    with: .style(tint.resolvedStyle)
                )
            }
        }
        .frame(height: height)
        .flipsForRightToLeftLayoutDirection(true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title ?? Text(KitStrings.progress))
    }
}

/// A ring filled clockwise from the top to `value` (0...1), with optional content inside: the
/// kit's one arc of progress, at every size from a row's 16 pt mark to a headline figure.
///
/// Text inside takes the caption style below 48 pt and the heading style from 48 pt (give
/// ``PercentText`` no role so it follows), stays on one line inside the stroke and shrinks a
/// little before it truncates, so it never runs into the ring.
public struct ProgressRing<Center: View>: View {
    private let title: Text?
    private let value: Double
    private let tint: Color?
    private let lineWidth: CGFloat?
    private let center: Center

    /// A ring filled to `value`, with `center` drawn inside it (a figure or a symbol). `title`
    /// names it for VoiceOver and its tooltip. Without a `lineWidth` the stroke is a tenth of the
    /// ring's side (at least 2 pt).
    public init(
        _ title: LocalizedStringKey? = nil,
        value: Double,
        tint: Color? = nil,
        lineWidth: CGFloat? = nil,
        @ViewBuilder center: () -> Center
    ) {
        self.init(title: title.map { Text($0) }, value: value, tint: tint, lineWidth: lineWidth, center: center())
    }

    /// A ring named by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        value: Double,
        tint: Color? = nil,
        lineWidth: CGFloat? = nil,
        @ViewBuilder center: () -> Center
    ) {
        self.init(title: Text(title), value: value, tint: tint, lineWidth: lineWidth, center: center())
    }

    private init(title: Text?, value: Double, tint: Color?, lineWidth: CGFloat?, center: Center) {
        self.title = title
        self.value = ProgressValue.clamped(value)
        self.tint = tint
        self.lineWidth = lineWidth
        self.center = center
    }

    public var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let width = lineWidth ?? IndicatorMetrics.ringLineWidth(forSide: side)
            let radius = (side - width) / 2
            let middle = CGPoint(x: size.width / 2, y: size.height / 2)
            let style = StrokeStyle(lineWidth: width, lineCap: .round)
            var track = Path()
            track.addArc(center: middle, radius: radius, startAngle: .zero, endAngle: .degrees(360), clockwise: false)
            context.stroke(track, with: .style(FieldColors.track()), style: style)
            guard value > 0 else { return }
            var arc = Path()
            arc.addArc(center: middle, radius: radius, startAngle: .degrees(-90), endAngle: .degrees(-90 + 360 * value), clockwise: false)
            context.stroke(arc, with: .style(tint.resolvedStyle), style: style)
        }
        .overlay {
            if Center.self != EmptyView.self {
                GeometryReader { proxy in
                    let side = min(proxy.size.width, proxy.size.height)
                    let inner = ProgressRingLayout.centerWidth(side: side, lineWidth: lineWidth)
                    center
                        .textRole(ProgressRingLayout.centerRole(forSide: side))
                        .lineLimit(1)
                        .minimumScaleFactor(IndicatorMetrics.ringCenterMinimumScale)
                        .frame(width: inner, height: inner)
                        .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .indicatorAccessibility(title, fallback: KitStrings.progress, value: Text(ProgressValue.percent(value)))
    }
}

enum ProgressRingLayout {
    /// The text style inside a ring `side` points across: the caption below 48 pt, the heading
    /// from there.
    static func centerRole(forSide side: CGFloat) -> TextRole {
        side < IndicatorMetrics.ringHeadingMinimumSide ? .caption : .heading
    }

    /// The width the center content may take: the inside of the stroke less
    /// ``IndicatorMetrics/ringCenterInset`` on each side (``IndicatorMetrics/ringCaptionCenterInset``
    /// below 48 pt), so a figure ("100%") never touches it.
    static func centerWidth(side: CGFloat, lineWidth: CGFloat?) -> CGFloat {
        let stroke = lineWidth ?? IndicatorMetrics.ringLineWidth(forSide: side)
        let inset = centerRole(forSide: side) == .heading
            ? IndicatorMetrics.ringCenterInset : IndicatorMetrics.ringCaptionCenterInset
        return max(0, side - (stroke + inset) * 2)
    }
}

extension ProgressRing where Center == EmptyView {
    /// A ring filled to `value` with nothing inside.
    public init(_ title: LocalizedStringKey? = nil, value: Double, tint: Color? = nil, lineWidth: CGFloat? = nil) {
        self.init(title, value: value, tint: tint, lineWidth: lineWidth) { EmptyView() }
    }

    /// A ring named by a runtime string, with nothing inside.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, value: Double, tint: Color? = nil, lineWidth: CGFloat? = nil) {
        self.init(title, value: value, tint: tint, lineWidth: lineWidth) { EmptyView() }
    }
}

/// A percent figure for a value, the way rows show progress: "62%", monospaced digits.
public struct PercentText: View {
    private let value: Double
    private let role: TextRole?

    /// The value as a rounded percent, clamped to 0...100%, in one of the text styles; with no
    /// role it takes the style around it (a section's body, a ring's center).
    public init(_ value: Double, role: TextRole? = nil) {
        self.value = value
        self.role = role
    }

    public var body: some View {
        Group {
            if let role {
                KitText(ProgressValue.percent(value), role: role)
            } else {
                Text(ProgressValue.percent(value))
            }
        }
        .monospacedDigit()
        .contentTransition(.numericText())
    }
}
