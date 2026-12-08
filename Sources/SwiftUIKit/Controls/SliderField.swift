import SwiftUI

/// A value on a slider and in a typed field, across the control grid: an optional glyph, a
/// capsule track in a field's fill with a hairline edge, a white round thumb inside it (no fill:
/// the thumb's place is the value), and a compact ``NumberField`` at the row's end. The track
/// takes all the room up to the field, and the row runs to the section's trailing edge. A glyph says what the value is; without one, the title is
/// drawn above the row. The title is always the VoiceOver name.
///
///     SliderField("Opacity", value: $opacity, in: 0...1, format: .value(unit: "%", scale: 100),
///                 defaultValue: 1)
///
/// Dragging the thumb (or clicking the track) writes live and snaps to `step` (by default the
/// smallest change the format shows, as a ``NumberField`` steps; 0 drags freely); typing, arrow keys
/// and scrubbing the field's prefix work as in any number field. Whatever the gesture,
/// `onCommit` fires once with the final value, and only when it changed, so a caller can preview
/// while dragging and record one undo step. `defaultValue` adds Reset to Default to the context
/// menu and to VoiceOver's actions.
///
/// A detent is a value a dot marks on the track and a drag that passes near it settles on: zero
/// when the range runs from below zero to above it, or any value passed as `detent:`.
///
/// Callers whose model only changes by committing pass `value:` as a plain `Double` instead of a
/// binding: the field keeps the dragged value itself, reports it to `onChange` for a preview, and
/// hands it to `onCommit` on release. VoiceOver reads a native slider named by the title.
public struct SliderField<Format: ParseableFormatStyle>: View
where Format.FormatInput == Double, Format.FormatOutput == String {
    private enum Source {
        case binding(Binding<Double>)
        case committed(Double, onChange: (Double) -> Void)
    }

    private let title: Text
    private let prefix: FieldPrefix?
    private let source: Source
    private let range: ClosedRange<Double>
    private let step: Double?
    private let format: Format
    private let defaultValue: Double?
    private let detent: Double?
    private let onEditingChanged: (Bool) -> Void
    private let onCommit: (Double) -> Void
    /// The dragged or typed value of a `committed` source, until it is committed.
    @State private var draft: Double?

    /// A slider field over a binding that updates live, titled with a localized key.
    ///
    /// - Parameters:
    ///   - prefix: A glyph before the track that says what the value is.
    ///   - step: Dragged values snap to multiples of `step` from the range's start, and an arrow
    ///     key adds it. Nil takes the smallest change the format shows
    ///     (``UnitValueFormatStyle/increment``), or 1 for other formats; 0 drags without snapping
    ///     and steps by that default.
    ///   - defaultValue: The value Reset to Default puts back; nil leaves the menu out.
    ///   - detent: A value marked on the track by a dot, that a drag settles on when it passes
    ///     near. Nil: zero when the range runs through it, else none.
    ///   - onEditingChanged: Brackets a drag or a typed edit, true at its start, false at its end.
    ///   - onCommit: The final value, once per drag or typed edit.
    public init(
        _ title: LocalizedStringKey,
        prefix: FieldPrefix? = nil,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        defaultValue: Double? = nil,
        detent: Double? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void = { _ in }
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .binding(value)
        self.range = range
        self.step = step
        self.format = format
        self.defaultValue = defaultValue
        self.detent = detent
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
    }

    /// A slider field over a binding, titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        prefix: FieldPrefix? = nil,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        defaultValue: Double? = nil,
        detent: Double? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void = { _ in }
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .binding(value)
        self.range = range
        self.step = step
        self.format = format
        self.defaultValue = defaultValue
        self.detent = detent
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
    }

    /// A slider field over a committed value: drags preview through `onChange` and land in
    /// `onCommit`, titled with a localized key.
    public init(
        _ title: LocalizedStringKey,
        prefix: FieldPrefix? = nil,
        value: Double,
        in range: ClosedRange<Double>,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        defaultValue: Double? = nil,
        detent: Double? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onChange: @escaping (Double) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .committed(value, onChange: onChange)
        self.range = range
        self.step = step
        self.format = format
        self.defaultValue = defaultValue
        self.detent = detent
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
    }

    /// A slider field over a committed value, titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        prefix: FieldPrefix? = nil,
        value: Double,
        in range: ClosedRange<Double>,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        defaultValue: Double? = nil,
        detent: Double? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onChange: @escaping (Double) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .committed(value, onChange: onChange)
        self.range = range
        self.step = step
        self.format = format
        self.defaultValue = defaultValue
        self.detent = detent
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
    }

    public var body: some View {
        FieldRow(
            title: prefix == nil ? title : nil,
            spansAccessoryColumn: true,
            content: HStack(spacing: FieldMetrics.columnGap) {
                HStack(spacing: FieldMetrics.prefixSpacing) {
                    if let prefix { prefix }
                    PillSlider(
                    title: title, value: current, range: range, step: dragStep,
                    detent: SliderMath.detent(detent, in: range),
                    onBegin: { onEditingChanged(true) },
                    // A closure, not the method: Swift 6.3 (Xcode 26) crashes reabstracting it.
                    onChange: { setLive($0) },
                    onEnd: { start in
                        onEditingChanged(false)
                        finish(from: start)
                    })
                    .accessibilityRepresentation {
                        Slider(
                            value: Binding(get: { current }, set: { commit(SliderMath.snap($0, step: dragStep, in: range)) }),
                            in: range
                        ) {
                            title
                        }
                        .accessibilityValue(Text(verbatim: format.format(current)))
                        .accessibilityActions {
                            if let defaultValue {
                                Button("Reset to Default") { commit(defaultValue) }
                            }
                        }
                    }
                }
                NumberField(
                    title: title, prefix: nil,
                    value: Binding(get: { current }, set: { setLive($0) }),
                    range: range, step: keyStep, format: format,
                    onEditingChanged: onEditingChanged,
                    onCommit: { value in
                        draft = nil
                        onCommit(value)
                    },
                    presets: EmptyView())
                .frame(width: FieldMetrics.compactFieldWidth)
            },
            accessory: EmptyView())
        .contextMenu {
            if let defaultValue {
                Button("Reset to Default") { commit(defaultValue) }
                    .disabled(current == defaultValue)
            }
        }
    }

    /// What an arrow key or a scrub step adds in the field: the step, or the format's default.
    private var keyStep: Double { FieldStep.resolve(step, format: format) }

    /// What a drag snaps to: the step, the format's default when there is none, nothing at 0.
    private var dragStep: Double { step == 0 ? 0 : keyStep }

    private var current: Double {
        switch source {
        case .binding(let binding): binding.wrappedValue
        case .committed(let value, _): draft ?? value
        }
    }

    private func setLive(_ value: Double) {
        switch source {
        case .binding(let binding):
            binding.wrappedValue = value
        case .committed(_, let onChange):
            draft = value
            onChange(value)
        }
    }

    /// The end of a drag: one commit of its final value, when it moved.
    private func finish(from start: Double) {
        let final = current
        draft = nil
        if let change = NumberFieldMath.change(from: start, to: final) {
            onCommit(change)
        }
    }

    /// A reset or a VoiceOver adjustment is one complete edit, bracketed exactly like a drag.
    private func commit(_ value: Double) {
        guard value != current else { return }
        onEditingChanged(true)
        setLive(value)
        onEditingChanged(false)
        draft = nil
        onCommit(value)
    }
}

/// The slider of a slider field: a capsule track in a field's fill with a hairline edge, a white
/// round thumb exactly the track's height riding inside it, and a dot at the detent. The thumb's
/// place is the value; no fill competes with the fields around it. The whole row height takes
/// the drag.
struct PillSlider: View {
    let title: Text
    let value: Double
    let range: ClosedRange<Double>
    let step: Double
    /// The value a dot marks and a drag settles on, if any.
    let detent: Double?
    let onBegin: () -> Void
    let onChange: (Double) -> Void
    /// The drag ended; it receives the value the drag started from.
    let onEnd: (Double) -> Void
    @State private var dragStart: Double?
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let thumb = FieldMetrics.sliderThumbDiameter
        GeometryReader { geometry in
            let width = geometry.size.width
            let travel = max(1, width - thumb)
            let valueFraction = SliderMath.fraction(value, in: range)
            let dot = FieldMetrics.sliderDetentDot
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(FieldColors.fill(isHovered && isEnabled ? .hovered : .rest, colorScheme: colorScheme))
                    .overlay { Capsule().strokeBorder(.separator, lineWidth: Stroke.hairline) }
                    .frame(height: FieldMetrics.sliderTrackHeight)
                if let detent {
                    Circle()
                        .fill(.tertiary)
                        .frame(width: dot, height: dot)
                        .offset(x: thumb / 2 + SliderMath.fraction(detent, in: range) * travel - dot / 2)
                }
                Circle()
                    .fill(FieldColors.thumb(colorScheme: colorScheme))
                    .overlay { Circle().strokeBorder(.separator, lineWidth: Stroke.hairline) }
                    .shadow(
                        color: .black.opacity(Opacity.thumbShadow), radius: FieldMetrics.thumbShadowRadius,
                        y: FieldMetrics.tileShadowOffset)
                    .frame(width: thumb, height: thumb)
                    .scaleEffect(dragStart != nil ? FieldMetrics.sliderThumbPressedScale : 1)
                    .offset(x: valueFraction * travel)
            }
            .frame(width: width, height: geometry.size.height)
            .contentShape(.rect)
            .gesture(drag(travel: travel, start: thumb / 2), isEnabled: isEnabled)
        }
        .frame(height: FieldMetrics.height)
        .opacity(isEnabled ? 1 : Opacity.faint)
        .onPointerHover { isHovered = $0 }
        // Drawn left to right and mirrored as a whole, so the drag's arithmetic stays one way.
        .environment(\.layoutDirection, .leftToRight)
        .flipsForRightToLeftLayoutDirection(true)
        .animation(.interface, value: dragStart != nil)
    }

    private func drag(travel: CGFloat, start: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { drag in
                if dragStart == nil {
                    dragStart = value
                    onBegin()
                }
                let next = SliderMath.value(
                    at: drag.location.x - start, travel: travel, in: range, step: step, detent: detent,
                    detentSnap: FieldMetrics.sliderDetentSnap)
                if next != value { onChange(next) }
            }
            .onEnded { _ in
                let start = dragStart ?? value
                dragStart = nil
                onEnd(start)
            }
    }
}

/// The arithmetic of a slider field, kept pure so it can be tested.
enum SliderMath {
    /// `value` inside `range`; NaN becomes the range's start.
    static func clamp(_ value: Double, to range: ClosedRange<Double>) -> Double {
        guard !value.isNaN else { return range.lowerBound }
        return min(max(value, range.lowerBound), range.upperBound)
    }

    /// The value a typed edit commits, clamped to `range`, or nil when it is the value already
    /// there (a field writes back on every focus change, edited or not).
    static func typedEdit(_ typed: Double, current: Double, in range: ClosedRange<Double>) -> Double? {
        let value = clamp(typed, to: range)
        return value == current ? nil : value
    }

    /// Whether a range runs from below zero to above it.
    static func isBipolar(_ range: ClosedRange<Double>) -> Bool {
        range.lowerBound < 0 && range.upperBound > 0
    }

    /// Where `value` sits in `range`, 0 at its start and 1 at its end.
    static func fraction(_ value: Double, in range: ClosedRange<Double>) -> CGFloat {
        let span = range.upperBound - range.lowerBound
        guard span > 0, span.isFinite else { return 0 }
        return CGFloat(min(max((value - range.lowerBound) / span, 0), 1))
    }

    /// The detent a slider marks: `detent` when it lies in `range`, else zero on a bipolar range.
    static func detent(_ detent: Double?, in range: ClosedRange<Double>) -> Double? {
        if let detent { return range.contains(detent) ? detent : nil }
        return isBipolar(range) ? 0 : nil
    }

    /// The value at `x` points along a track `travel` points long: snapped to `step`, and onto
    /// `detent` when a drag passes within `detentSnap` points of it.
    static func value(
        at x: CGFloat, travel: CGFloat, in range: ClosedRange<Double>, step: Double, detent: Double?,
        detentSnap: CGFloat
    ) -> Double {
        let fraction = Double(min(max(x / max(travel, 1), 0), 1))
        if let detent {
            let mark = Double(self.fraction(detent, in: range))
            if abs(fraction - mark) * Double(travel) <= Double(detentSnap) { return detent }
        }
        let raw = range.lowerBound + fraction * (range.upperBound - range.lowerBound)
        return snap(raw, step: step, in: range)
    }

    /// `value` on the nearest multiple of `step` counted from the range's start, inside `range`.
    /// A step of 0 or less leaves the value continuous.
    static func snap(_ value: Double, step: Double, in range: ClosedRange<Double>) -> Double {
        guard step > 0, step.isFinite else { return clamp(value, to: range) }
        let steps = ((value - range.lowerBound) / step).rounded()
        return clamp(range.lowerBound + steps * step, to: range)
    }
}
