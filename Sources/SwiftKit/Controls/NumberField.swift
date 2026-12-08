import SwiftUI

/// A number in a filled field with a prefix that says what it is: "X 10", "W 370", "∠ 0°".
///
///     NumberField("Position X", prefix: "X", value: $x)
///     NumberField("Rotation", prefix: .symbol("angle"), value: $rotation, in: -180...180,
///                 format: .value(unit: "°"))
///
/// Click to type; Return or leaving the field commits, Escape puts the value back. ↑ and ↓ step
/// by `step` (⇧ by ten steps); without one, by the smallest change the format shows (0.01 for a
/// whole percent of 0…1, 1 for whole pixels), as ``SliderField`` does. Dragging the prefix sideways scrubs the value a step every few
/// points (⇧ for ten), writing it live and committing once when the drag ends. Typed values are
/// read with or without their unit (``UnitValueFormatStyle``) and clamped to `range`.
///
/// A value never clips: too long for the field, it drops its unit, then truncates with an
/// ellipsis; the whole value shows while editing. In a right-to-left layout the figures sit
/// beside the prefix, at the trailing edge of the text.
///
/// `onCommit` fires once per typed value, arrow press or scrub, and only when the value
/// changed, so each is one undo step. `onEditingChanged` brackets every change: true before,
/// false after, as a slider's does.
///
/// With `presets`, the field splits: a chevron at its trailing end opens a menu of them ("W 370 | ⌄").
public struct NumberField<Format: ParseableFormatStyle, Presets: View>: View
where Format.FormatInput == Double, Format.FormatOutput == String {
    private let title: Text
    private let prefix: FieldPrefix?
    @Binding private var value: Double
    private let range: ClosedRange<Double>
    private let step: Double?
    private let format: Format
    private let onEditingChanged: (Bool) -> Void
    private let onCommit: (Double) -> Void
    private let presets: Presets

    @State private var draft: String?
    @State private var selection: TextSelection?
    @State private var scrubStart: Double?
    @State private var isHovered = false
    @State private var isShiftDown = false
    @FocusState private var isFocused: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.layoutDirection) private var layoutDirection

    /// A number field named with a localized title, read by VoiceOver and shown as help.
    ///
    /// - Parameters:
    ///   - prefix: The letter or glyph drawn at the leading edge; nil draws none (and nothing
    ///     to scrub).
    ///   - range: Values are clamped to it.
    ///   - step: What an arrow key or a scrub step adds; nil steps by the smallest change the
    ///     format shows (``UnitValueFormatStyle/increment``), or 1 for other formats.
    ///   - presets: Menu items behind a chevron at the trailing end, which splits the field.
    public init(
        _ title: LocalizedStringKey,
        prefix: FieldPrefix? = nil,
        value: Binding<Double>,
        in range: ClosedRange<Double> = -Double.infinity...Double.infinity,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void = { _ in },
        @ViewBuilder presets: () -> Presets
    ) {
        self.title = Text(title)
        self.prefix = prefix
        _value = value
        self.range = range
        self.step = step
        self.format = format
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
        self.presets = presets()
    }

    /// A number field named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        prefix: FieldPrefix? = nil,
        value: Binding<Double>,
        in range: ClosedRange<Double> = -Double.infinity...Double.infinity,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void = { _ in },
        @ViewBuilder presets: () -> Presets
    ) {
        self.title = Text(title)
        self.prefix = prefix
        _value = value
        self.range = range
        self.step = step
        self.format = format
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
        self.presets = presets()
    }

    init(
        title: Text, prefix: FieldPrefix?, value: Binding<Double>, range: ClosedRange<Double>,
        step: Double?, format: Format, onEditingChanged: @escaping (Bool) -> Void,
        onCommit: @escaping (Double) -> Void, presets: Presets
    ) {
        self.title = title
        self.prefix = prefix
        _value = value
        self.range = range
        self.step = step
        self.format = format
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
        self.presets = presets
    }

    public var body: some View {
        let hasPresets = Presets.self != EmptyView.self
        HStack(spacing: FieldMetrics.tileGap) {
            HStack(spacing: FieldMetrics.prefixSpacing) {
                if let prefix {
                    prefix
                        .frame(height: FieldMetrics.height)
                        .contentShape(.rect)
                        .gesture(scrub, isEnabled: isEnabled)
                        .scrubPointer()
                }
                textField
            }
            .padding(.horizontal, FieldMetrics.padding)
            .fieldChrome(
                isFocused: isFocused, isHovered: isHovered, joined: hasPresets ? .trailing : [],
                padding: EdgeInsets())
            .onTapGesture { if isEnabled { isFocused = true } }
            .onPointerHover { isHovered = $0 }
            if hasPresets {
                PresetsTile { presets }
            }
        }
        .onShiftKeyChanged { isShiftDown = $0 }
    }

    private var shown: String { format.format(value) }
    private var resolvedStep: Double { FieldStep.resolve(step, format: format) }

    private var textField: some View {
        TextField("", text: Binding(get: { draft ?? shown }, set: { draft = $0 }), selection: $selection)
            .textFieldStyle(.plain)
            .fieldTextPlacement(layoutDirection)
            .labelsHidden()
            .textRole(.body)
            .monospacedDigit()
            .lineLimit(1)
            // At rest the field's own text is hidden under the value drawn as text, which can
            // drop its unit and truncate where an editable field would clip.
            .foregroundStyle(isFocused ? AnyShapeStyle(.primary) : AnyShapeStyle(.clear))
            .overlay(alignment: .leading) {
                if !isFocused {
                    FittingValueText(full: shown, short: (format as? UnitValueFormatStyle)?.formatWithoutUnit(value))
                }
            }
            .focused($isFocused)
            .onSubmit {
                commitDraft()
                isFocused = false
            }
            .onEscapeKey {
                draft = nil
                isFocused = false
            }
            .onKeyPress(keys: [.upArrow, .downArrow]) { press in
                let large = press.modifiers.contains(.shift)
                stepBy(press.key == .upArrow ? 1 : -1, large: large)
                return .handled
            }
            .onChange(of: isFocused) {
                if isFocused {
                    draft = nil
                    // A click selects the whole value, as in a design tool, so typing replaces it.
                    let text = shown
                    selection = TextSelection(range: text.startIndex..<text.endIndex)
                } else {
                    commitDraft()
                }
            }
            .onDisappear(perform: commitDraft)
            .accessibilityLabel(title)
            .accessibilityValue(Text(verbatim: shown))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: stepBy(1, large: false)
                case .decrement: stepBy(-1, large: false)
                @unknown default: break
                }
            }
    }

    private var scrub: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { drag in
                if scrubStart == nil {
                    commitDraft()
                    isFocused = false
                    scrubStart = value
                    onEditingChanged(true)
                }
                let direction: CGFloat = layoutDirection == .rightToLeft ? -1 : 1
                let next = NumberFieldMath.scrubbed(
                    from: scrubStart ?? value, translation: drag.translation.width * direction,
                    step: resolvedStep, multiplier: isShiftDown ? FieldMetrics.largeStepMultiplier : 1,
                    in: range)
                if next != value { value = next }
            }
            .onEnded { _ in
                let start = scrubStart
                scrubStart = nil
                onEditingChanged(false)
                if let change = NumberFieldMath.change(from: start, to: value) {
                    onCommit(change)
                }
            }
    }

    private func stepBy(_ count: Double, large: Bool) {
        let base = draft.flatMap(parse) ?? value
        let next = NumberFieldMath.stepped(
            base, by: count * (large ? FieldMetrics.largeStepMultiplier : 1), step: resolvedStep, in: range)
        draft = nil
        if next != value { apply(next) }
    }

    private func parse(_ text: String) -> Double? {
        try? format.parseStrategy.parse(text)
    }

    private func commitDraft() {
        let typed = NumberFieldMath.typedValue(
            draft, shown: shown, current: value, in: range, parse: parse)
        draft = nil
        if let typed { apply(typed) }
    }

    /// One complete edit, bracketed like a drag so callers that preview and commit treat typed
    /// values and arrow steps the same way.
    private func apply(_ next: Double) {
        onEditingChanged(true)
        value = next
        onEditingChanged(false)
        onCommit(next)
    }
}

extension NumberField where Presets == EmptyView {
    /// A number field named with a localized title, read by VoiceOver and shown as help.
    ///
    /// - Parameters:
    ///   - prefix: The letter or glyph drawn at the leading edge; nil draws none (and nothing
    ///     to scrub).
    ///   - range: Values are clamped to it.
    ///   - step: What an arrow key or a scrub step adds; nil steps by the smallest change the
    ///     format shows (``UnitValueFormatStyle/increment``), or 1 for other formats.
    public init(
        _ title: LocalizedStringKey,
        prefix: FieldPrefix? = nil,
        value: Binding<Double>,
        in range: ClosedRange<Double> = -Double.infinity...Double.infinity,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void = { _ in }
    ) {
        self.init(
            title: Text(title), prefix: prefix, value: value, range: range, step: step, format: format,
            onEditingChanged: onEditingChanged, onCommit: onCommit, presets: EmptyView())
    }

    /// A number field named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        prefix: FieldPrefix? = nil,
        value: Binding<Double>,
        in range: ClosedRange<Double> = -Double.infinity...Double.infinity,
        step: Double? = nil,
        format: Format = UnitValueFormatStyle(),
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Double) -> Void = { _ in }
    ) {
        self.init(
            title: Text(title), prefix: prefix, value: value, range: range, step: step, format: format,
            onEditingChanged: onEditingChanged, onCommit: onCommit, presets: EmptyView())
    }
}

/// A field's value as text, at rest: the whole value when it fits, else the number without its
/// unit, else the whole value truncated with an ellipsis. Never clipped.
struct FittingValueText: View {
    let full: String
    var short: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            line(full)
            if let short, short != full { line(short) }
            line(full).truncationMode(.tail)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func line(_ text: String) -> some View {
        KitText(text, role: .body)
            .monospacedDigit()
            .lineLimit(1)
    }
}

/// The step of a number or slider field: the one given, or the smallest change its format shows.
enum FieldStep {
    /// `step` when it is positive and finite; otherwise ``UnitValueFormatStyle/increment`` for a
    /// unit format, or 1.
    static func resolve<Format>(_ step: Double?, format: Format) -> Double {
        if let step, step > 0, step.isFinite { return step }
        return (format as? UnitValueFormatStyle)?.increment ?? 1
    }
}

/// The chevron half of a split field: a square tile butted against the value, opening a menu.
struct PresetsTile<Presets: View>: View {
    @ViewBuilder var presets: Presets
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Menu {
            presets
        } label: {
            FieldChevron()
                .opacity(isEnabled ? 1 : Opacity.faint)
                .frame(width: FieldMetrics.menuButtonWidth, height: FieldMetrics.height)
                .contentShape(.rect)
        }
        .fieldMenuStyle()
        .fieldBackground(isEnabled && isHovered ? .hovered : .rest, joined: .leading)
        .onPointerHover { isHovered = $0 }
        .help(Text("Presets"))
        .accessibilityLabel(Text("Presets"))
    }
}

/// The arithmetic of a number field, kept pure so it can be tested.
enum NumberFieldMath {
    /// The value a typed draft commits: parsed, clamped to `range`, or nil when there is no
    /// draft, the draft is the value as shown, it isn't a number, or it equals `current`.
    static func typedValue(
        _ draft: String?, shown: String, current: Double, in range: ClosedRange<Double>,
        parse: (String) -> Double?
    ) -> Double? {
        guard let draft else { return nil }
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed != shown.trimmingCharacters(in: .whitespacesAndNewlines),
            let parsed = parse(trimmed), parsed.isFinite
        else { return nil }
        let value = SliderMath.clamp(parsed, to: range)
        return value == current ? nil : value
    }

    /// `value` moved by `count` steps, clamped to `range`. A step of 0 or less moves by 1.
    static func stepped(_ value: Double, by count: Double, step: Double, in range: ClosedRange<Double>) -> Double {
        let unit = step > 0 && step.isFinite ? step : 1
        return SliderMath.clamp(roundToStepPrecision(value + count * unit, step: unit), to: range)
    }

    /// The value a scrub that started at `start` reaches after moving `translation` points:
    /// one step every ``FieldMetrics/scrubPointsPerStep`` points, times `multiplier`, clamped.
    static func scrubbed(
        from start: Double, translation: CGFloat, step: Double, multiplier: Double,
        in range: ClosedRange<Double>, pointsPerStep: CGFloat = FieldMetrics.scrubPointsPerStep
    ) -> Double {
        let steps = (Double(translation) / Double(max(pointsPerStep, 1))).rounded(.towardZero)
        return stepped(start, by: steps * multiplier, step: step, in: range)
    }

    /// What a finished drag commits: its final value, or nil when it ended where it started.
    static func change(from start: Double?, to end: Double) -> Double? {
        guard let start, start != end else { return nil }
        return end
    }

    /// Removes the floating-point dust adding steps leaves (0.1 + 0.2), at the step's precision.
    static func roundToStepPrecision(_ value: Double, step: Double) -> Double {
        guard value.isFinite, step > 0 else { return value }
        let digits = max(0, min(10, Int((-log10(step)).rounded(.up)) + 2))
        let scale = pow(10, Double(digits))
        return (value * scale).rounded() / scale
    }
}
