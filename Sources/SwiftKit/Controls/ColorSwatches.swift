import SwiftUI

/// A palette as color circles, like the accent colors in System Settings; the chosen one carries
/// the selection ring. The circles wrap onto more lines when the width runs out.
///
///     ColorSwatches("Text Color", selection: $color, palette: [.white, .black, .yellow])
///
/// A color picked elsewhere (a color well) still selects its circle when it is the same color,
/// whatever color space it came back in. The title isn't drawn; it names the palette for
/// VoiceOver, which sees a native picker of the colors' names. The row is one stop for the
/// keyboard: the arrow keys move the selection.
public struct ColorSwatches: View {
    /// A palette color and its name, read by VoiceOver and shown as help.
    public struct Swatch: Sendable {
        /// The color's name, as people would say it.
        public var name: LocalizedStringResource
        /// The color.
        public var color: Color

        /// A palette color named `name`.
        public init(_ name: LocalizedStringResource, color: Color) {
            self.name = name
            self.color = color
        }

        public static let white = Swatch("White", color: .white)
        public static let black = Swatch("Black", color: .black)
        public static let gray = Swatch("Gray", color: .gray)
        public static let red = Swatch("Red", color: .red)
        public static let orange = Swatch("Orange", color: .orange)
        public static let yellow = Swatch("Yellow", color: .yellow)
        public static let green = Swatch("Green", color: .green)
        public static let mint = Swatch("Mint", color: .mint)
        public static let teal = Swatch("Teal", color: .teal)
        public static let cyan = Swatch("Cyan", color: .cyan)
        public static let blue = Swatch("Blue", color: .blue)
        public static let indigo = Swatch("Indigo", color: .indigo)
        public static let purple = Swatch("Purple", color: .purple)
        public static let pink = Swatch("Pink", color: .pink)
        public static let brown = Swatch("Brown", color: .brown)
    }

    private let title: Text
    @Binding private var selection: Color
    private let palette: [Swatch]
    @Environment(\.self) private var environment

    /// The colors people reach for in text and captions.
    public static let standardPalette: [Swatch] = [
        .white, .black, .red, .orange, .yellow, .green, .blue, .purple,
    ]

    /// A row of `palette`, with `selection` the chosen color, named with a localized key.
    public init(
        _ title: LocalizedStringKey, selection: Binding<Color>,
        palette: [Swatch] = ColorSwatches.standardPalette
    ) {
        self.init(title: Text(title), selection: selection, palette: palette)
    }

    /// A row named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, selection: Binding<Color>,
        palette: [Swatch] = ColorSwatches.standardPalette
    ) {
        self.init(title: Text(title), selection: selection, palette: palette)
    }

    init(title: Text, selection: Binding<Color>, palette: [Swatch]) {
        self.title = title
        _selection = selection
        self.palette = palette
    }

    public var body: some View {
        let selected = selection.resolve(in: environment)
        ChoiceGrid(
            title: title,
            selection: Binding(
                get: { palette.firstIndex { ColorMatch.matches($0.color.resolve(in: environment), selected) } ?? -1 },
                set: { if palette.indices.contains($0) { selection = palette[$0].color } }),
            options: Array(palette.indices),
            arrangement: .flow,
            spacing: Spacing.xSmall,
            // The cells carry half the ring's reach as padding; the border clears the rest.
            chrome: .bare(outset: InspectorMetrics.Control.selectionRingReach),
            optionTitle: { Text(palette[$0].name) }
        ) { index, isSelected in
            Circle()
                .fill(palette[index].color)
                .frame(
                    width: InspectorMetrics.Control.swatchDiameter,
                    height: InspectorMetrics.Control.swatchDiameter)
                .pictureTile(isSelected: isSelected, in: Circle())
                // Room for the ring outside the circle, so neighbours never touch it.
                .padding(InspectorMetrics.Control.selectionRingReach / 2)
                .hitTarget()
        }
    }
}

/// Whether two resolved colors are the same color to the eye: a color well hands back the
/// palette's color in another color space, a hair off in each component.
enum ColorMatch {
    /// The largest difference per component that still counts as the same color: under one step
    /// of an 8-bit channel.
    static let tolerance: Float = 1 / 255

    static func matches(_ a: Color.Resolved, _ b: Color.Resolved) -> Bool {
        abs(a.red - b.red) < tolerance && abs(a.green - b.green) < tolerance
            && abs(a.blue - b.blue) < tolerance && abs(a.opacity - b.opacity) < tolerance
    }
}

/// A color as a field: a swatch, the color's hex, and its opacity, as a design tool writes a fill.
/// Click the swatch for a popover with the palette's circles and the system color picker; type a
/// hex (with or without "#", three or six digits) or an opacity and press Return to commit.
/// Escape puts the text back.
///
///     ColorField("Text Color", selection: $color) { color in
///         undoManager.record(textColor: color)
///     }
///
/// As every field, it writes `selection` and then calls `onCommit` once per change, only when
/// the color changed: a typed hex or opacity is one change, and so is a visit to the popover
/// (colors picked in it write `selection` live, between `onEditingChanged(true)` when it opens
/// and `onEditingChanged(false)` when it closes, and commit once on closing).
///
/// The title names the field for VoiceOver and the popover; it isn't drawn. With opacity, give the
/// field a row of its own: a half column leaves the hex too little room. In a right-to-left
/// layout the hex and the opacity sit beside the swatch, at their fields' trailing edge.
public struct ColorField: View {
    private enum Part: Hashable {
        case hex, opacity
    }

    private let title: Text
    @Binding private var selection: Color
    private let palette: [ColorSwatches.Swatch]
    private let supportsOpacity: Bool
    private let onEditingChanged: (Bool) -> Void
    private let onCommit: (Color) -> Void
    @State private var hexDraft: String?
    /// The color when the popover opened, to commit once when it closes.
    @State private var popoverStart: Color.Resolved?
    @State private var opacityDraft: String?
    @State private var showsPopover = false
    @State private var isHovered = false
    @FocusState private var focus: Part?
    @Environment(\.self) private var environment
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.fieldStateOverride) private var stateOverride

    /// A color field named with a localized key; `palette` fills the swatch's popover.
    ///
    /// - Parameters:
    ///   - onEditingChanged: Brackets every change: true before, false after; a popover visit
    ///     is one change.
    ///   - onCommit: The new color, once per change, only when it changed.
    public init(
        _ title: LocalizedStringKey, selection: Binding<Color>,
        palette: [ColorSwatches.Swatch] = ColorSwatches.standardPalette, supportsOpacity: Bool = true,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Color) -> Void = { _ in }
    ) {
        self.title = Text(title)
        _selection = selection
        self.palette = palette
        self.supportsOpacity = supportsOpacity
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
    }

    /// A color field named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, selection: Binding<Color>,
        palette: [ColorSwatches.Swatch] = ColorSwatches.standardPalette, supportsOpacity: Bool = true,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        onCommit: @escaping (Color) -> Void = { _ in }
    ) {
        self.title = Text(title)
        _selection = selection
        self.palette = palette
        self.supportsOpacity = supportsOpacity
        self.onEditingChanged = onEditingChanged
        self.onCommit = onCommit
    }

    private var resolved: Color.Resolved { selection.resolve(in: environment) }
    private static let opacityFormat = UnitValueFormatStyle(unit: "%", scale: 100)

    public var body: some View {
        HStack(spacing: FieldMetrics.tileGap) {
            HStack(spacing: FieldMetrics.prefixSpacing) {
                swatch
                TextField(text: Binding(get: { hexDraft ?? ColorHex.format(resolved) }, set: { hexDraft = $0 })) {
                    title
                }
                .textFieldStyle(.plain)
                .fieldTextPlacement(layoutDirection)
                .labelsHidden()
                .textRole(.body)
                .monospacedDigit()
                .lineLimit(1)
                .focused($focus, equals: .hex)
                .onSubmit { commitHex(); focus = nil }
                .onEscapeKey { hexDraft = nil; focus = nil }
                .accessibilityValue(Text(verbatim: ColorHex.format(resolved)))
            }
            .padding(.horizontal, FieldMetrics.padding)
            .fieldChrome(
                isFocused: focus == .hex || showsPopover, isHovered: isHovered,
                joined: supportsOpacity ? .trailing : [], padding: EdgeInsets())
            if supportsOpacity {
                TextField(
                    text: Binding(
                        get: { opacityDraft ?? Self.opacityFormat.format(Double(resolved.opacity)) },
                        set: { opacityDraft = $0 })
                ) {
                    Text("Opacity")
                }
                .textFieldStyle(.plain)
                .labelsHidden()
                .textRole(.body)
                .monospacedDigit()
                .lineLimit(1)
                .fieldTextPlacement(layoutDirection)
                .focused($focus, equals: .opacity)
                .onSubmit { commitOpacity(); focus = nil }
                .onEscapeKey { opacityDraft = nil; focus = nil }
                .padding(.horizontal, FieldMetrics.padding)
                .fieldChrome(isFocused: focus == .opacity, isHovered: isHovered, joined: .leading, padding: EdgeInsets())
                // A previewed focus marks the hex half alone, as a click into it would.
                .environment(\.fieldStateOverride, stateOverride == .focused ? .rest : stateOverride)
                .frame(width: FieldMetrics.compactFieldWidth)
            }
        }
        .onPointerHover { isHovered = $0 }
        .onChange(of: focus) { old, _ in
            if old == .hex { commitHex() }
            if old == .opacity { commitOpacity() }
        }
    }

    private var swatch: some View {
        let shape = RoundedRectangle(cornerRadius: FieldMetrics.colorSwatchRadius, style: .continuous)
        return Button {
            showsPopover = true
        } label: {
            shape
                .fill(selection)
                .overlay { shape.strokeBorder(.separator, lineWidth: Stroke.hairline) }
                .frame(width: FieldMetrics.colorSwatchSize, height: FieldMetrics.colorSwatchSize)
                .frame(minWidth: FieldMetrics.prefixWidth)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(Text("Show Colors"))
        .accessibilityLabel(Text("Show Colors"))
        .popover(isPresented: $showsPopover, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                KitText(title, role: .heading)
                ColorSwatches(title: title, selection: $selection, palette: palette)
                ColorPicker(selection: $selection, supportsOpacity: supportsOpacity) {
                    KitText("Custom Color", role: .body)
                }
            }
            .padding(Spacing.large)
            .frame(width: FieldMetrics.colorPopoverWidth, alignment: .leading)
        }
        .onChange(of: showsPopover) {
            if showsPopover {
                popoverStart = resolved
                onEditingChanged(true)
            } else {
                let start = popoverStart
                popoverStart = nil
                onEditingChanged(false)
                if Self.popoverChanged(from: start, to: resolved) { onCommit(selection) }
            }
        }
    }

    /// Whether a popover visit that opened on `start` and closed on `end` changed the color, and
    /// so commits.
    nonisolated static func popoverChanged(from start: Color.Resolved?, to end: Color.Resolved) -> Bool {
        guard let start else { return false }
        return !ColorMatch.matches(start, end)
    }

    /// One complete typed change, bracketed as a popover visit is.
    private func apply(_ next: Color) {
        onEditingChanged(true)
        selection = next
        onEditingChanged(false)
        onCommit(next)
    }

    private func commitHex() {
        defer { hexDraft = nil }
        guard let hexDraft, let rgb = ColorHex.parse(hexDraft) else { return }
        let current = resolved
        let next = Color.Resolved(
            colorSpace: .sRGB, red: rgb.red, green: rgb.green, blue: rgb.blue, opacity: current.opacity)
        if !ColorMatch.matches(next, current) { apply(Color(next)) }
    }

    private func commitOpacity() {
        defer { opacityDraft = nil }
        guard let opacityDraft, let typed = try? Self.opacityFormat.parseStrategy.parse(opacityDraft) else { return }
        var next = resolved
        next.opacity = Float(SliderMath.clamp(typed, to: 0...1))
        if !ColorMatch.matches(next, resolved) { apply(Color(next)) }
    }
}

/// A color written as six hex digits, as design tools show it.
enum ColorHex {
    /// "RRGGBB" in uppercase, from the color's sRGB components.
    static func format(_ color: Color.Resolved) -> String {
        func byte(_ value: Float) -> Int { Int((min(max(value, 0), 1) * 255).rounded()) }
        return String(format: "%02X%02X%02X", byte(color.red), byte(color.green), byte(color.blue))
    }

    /// The sRGB components of typed hex: six digits or three (each doubled), with or without a
    /// leading "#", surrounding spaces ignored; nil for anything else.
    static func parse(_ text: String) -> (red: Float, green: Float, blue: Float)? {
        var digits = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if digits.hasPrefix("#") { digits.removeFirst() }
        if digits.count == 3 { digits = digits.map { "\($0)\($0)" }.joined() }
        guard digits.count == 6, digits.allSatisfy(\.isHexDigit), let value = UInt32(digits, radix: 16) else { return nil }
        return (
            Float((value >> 16) & 0xFF) / 255, Float((value >> 8) & 0xFF) / 255, Float(value & 0xFF) / 255
        )
    }
}
