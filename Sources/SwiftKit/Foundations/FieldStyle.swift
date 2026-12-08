import SwiftUI

/// How a field draws its container.
public enum FieldVariant: Sendable, Hashable, CaseIterable {
    /// A quiet filled rounded rectangle, no border: the default for values.
    case filled
    /// Transparent with a hairline border, for secondary selects that should recede.
    case outlined
}

/// What a field is doing, which decides its fill and stroke.
public enum FieldState: Sendable, Hashable, CaseIterable {
    /// At rest.
    case rest
    /// Under the pointer.
    case hovered
    /// Being edited, or open.
    case focused
    /// Disabled.
    case disabled
}

/// How strongly a control's glyph draws (``FieldColors/glyph(_:isEnabled:)``).
public enum GlyphEmphasis: Sendable, Hashable, CaseIterable {
    /// Something that acts or is chosen: icon buttons, an icon toggle, an action group, the
    /// chosen segment, chevrons, header and trailing icons. Primary: near-black in light,
    /// near-white in dark, as a design tool's panel.
    case action
    /// A mark that labels or offers rather than acts: a field's prefix, an unchosen segment, an
    /// add button, a state glyph while off. Secondary.
    case quiet
}

/// The fills and strokes of fields, segmented controls and icon buttons, from semantic styles
/// only: a field is a faint lift off the column (about 3.5% darker in light, 7–8% lighter in
/// dark), no border and no shadow at rest; hover and press take one step more each.
///
/// One of each across the kit: one wash (``onWash(_:)``) for every tinted fill, one track
/// (``track(isHovered:)``) for every empty part of a bar, ring, meter or day mark, one hover
/// (``hoverFill(colorScheme:)``, drawn by `hoverHighlight`) for every bare icon, segment or row.
public enum FieldColors {
    /// The container fill of a field in `state`.
    public static func fill(
        _ state: FieldState, variant: FieldVariant = .filled, colorScheme: ColorScheme
    ) -> AnyShapeStyle {
        let isDark = colorScheme == .dark
        switch (variant, state) {
        case (_, .focused):
            return AnyShapeStyle(.background)
        case (.filled, .rest), (.filled, .disabled):
            return isDark ? AnyShapeStyle(.fill.tertiary) : AnyShapeStyle(.fill.quaternary)
        case (.filled, .hovered):
            return isDark ? AnyShapeStyle(.fill.secondary) : AnyShapeStyle(.fill.tertiary)
        case (.outlined, .hovered):
            return AnyShapeStyle(.fill.quaternary)
        case (.outlined, .rest), (.outlined, .disabled):
            return AnyShapeStyle(.clear)
        }
    }

    /// The container stroke of a field in `state`, or nil for none.
    public static func stroke(_ state: FieldState, variant: FieldVariant = .filled) -> AnyShapeStyle? {
        switch (variant, state) {
        case (_, .focused): AnyShapeStyle(.tint)
        case (.outlined, _): AnyShapeStyle(.separator)
        case (.filled, _): nil
        }
    }

    /// The fill of a raised tile (a chosen segment or glyph tile), sitting on a field's fill: the
    /// background's white in light; in dark one step over the field's fill, not a bright slab.
    public static func raisedFill(colorScheme: ColorScheme) -> AnyShapeStyle {
        colorScheme == .dark ? AnyShapeStyle(.fill.secondary) : AnyShapeStyle(.background)
    }

    /// The fill a pointer draws under a bare icon, a segment or a row it hovers.
    public static func hoverFill(colorScheme: ColorScheme) -> AnyShapeStyle {
        AnyShapeStyle(.fill.tertiary)
    }

    /// The fill under an icon or a button while it is pressed: one step past hover.
    public static func pressedFill(colorScheme: ColorScheme) -> AnyShapeStyle {
        AnyShapeStyle(.fill)
    }

    /// The one tinted fill: a wash of `tint` (nil: the environment's `.tint`) behind an on mode
    /// toggle, a tag in a state, a selected day, a tinted symbol.
    public static func onWash(_ tint: Color? = nil) -> AnyShapeStyle {
        if let tint { AnyShapeStyle(tint.opacity(Opacity.wash)) } else { AnyShapeStyle(.tint.opacity(Opacity.wash)) }
    }

    /// The one track: the empty part of every slider, bar, ring, meter and day mark, a step
    /// stronger than a field's fill since it is thin; one more under the pointer.
    public static func track(isHovered: Bool = false) -> AnyShapeStyle {
        isHovered ? AnyShapeStyle(.fill) : AnyShapeStyle(.fill.secondary)
    }

    /// A control glyph's color for `emphasis`: primary for actions, secondary for quiet marks,
    /// tertiary while disabled.
    public static func glyph(_ emphasis: GlyphEmphasis, isEnabled: Bool = true) -> AnyShapeStyle {
        guard isEnabled else { return AnyShapeStyle(.tertiary) }
        switch emphasis {
        case .action: return AnyShapeStyle(.primary)
        case .quiet: return AnyShapeStyle(.secondary)
        }
    }

    /// The hairline around a picture (a swatch, a thumbnail tile), so a light picture keeps an
    /// edge in light and a dark one (a black swatch) in dark.
    public static func pictureEdge(colorScheme: ColorScheme) -> AnyShapeStyle {
        colorScheme == .dark ? AnyShapeStyle(.tertiary) : AnyShapeStyle(.separator)
    }

    /// A slider's thumb: white in light; in dark a soft light grey, opaque, so it doesn't glare
    /// on the dark column.
    public static func thumb(colorScheme: ColorScheme) -> AnyShapeStyle {
        colorScheme == .dark
            ? AnyShapeStyle(Color.white.mix(with: .black, by: Opacity.darkThumbShade))
            : AnyShapeStyle(Color.white)
    }
}

extension EnvironmentValues {
    /// How fields in this view draw their container.
    @Entry public var fieldVariant: FieldVariant = .filled
    /// A state fields draw instead of their own, for galleries and previews.
    @Entry var fieldStateOverride: FieldState? = nil
}

extension View {
    /// Draws fields in this view filled (the default) or outlined.
    public func fieldVariant(_ variant: FieldVariant) -> some View {
        environment(\.fieldVariant, variant)
    }

    /// Draws a field's container (fill, stroke, shape) for `state`, so a custom field matches
    /// the library's. `joined` names the edges where it butts against a neighbouring tile (a
    /// split field's chevron, a group's next button): those corners go nearly square.
    public func fieldBackground(_ state: FieldState, joined: HorizontalEdge.Set = []) -> some View {
        modifier(FieldBackground(state: state, joined: joined))
    }

    /// A field's focus mark alone, the 1 pt accent border, for a control whose container keeps
    /// its fill while focused (a segmented control, a choice grid). `outset` draws it that far
    /// outside the view, for a grid whose items carry rings of their own.
    func fieldFocusBorder(_ isFocused: Bool, outset: CGFloat = 0) -> some View {
        overlay {
            if isFocused, let stroke = FieldColors.stroke(.focused) {
                RoundedRectangle(cornerRadius: FieldMetrics.radius + outset, style: .continuous)
                    .inset(by: -outset)
                    .strokeBorder(stroke, lineWidth: Stroke.hairline)
                    .allowsHitTesting(false)
            }
        }
    }

    /// Draws every field in this view in `state`, so a gallery can show hover and focus.
    @_spi(Preview)
    public func previewFieldState(_ state: FieldState?) -> some View {
        environment(\.fieldStateOverride, state)
    }
}

/// A field's shape: the field's radius, nearly square on the edges where it joins a neighbour.
struct FieldShape {
    static func make(joined: HorizontalEdge.Set = [], radius: CGFloat = FieldMetrics.radius) -> UnevenRoundedRectangle {
        let leading = joined.contains(.leading) ? FieldMetrics.joinedRadius : radius
        let trailing = joined.contains(.trailing) ? FieldMetrics.joinedRadius : radius
        return UnevenRoundedRectangle(
            topLeadingRadius: leading, bottomLeadingRadius: leading, bottomTrailingRadius: trailing,
            topTrailingRadius: trailing, style: .continuous)
    }
}

/// The field's container: fill and stroke for a state, in the field's rounded shape.
struct FieldBackground: ViewModifier {
    let state: FieldState
    var joined: HorizontalEdge.Set = []
    @Environment(\.fieldVariant) private var variant
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let shape = FieldShape.make(joined: joined)
        content
            .background(FieldColors.fill(state, variant: variant, colorScheme: colorScheme), in: shape)
            .overlay {
                if let stroke = FieldColors.stroke(state, variant: variant) {
                    shape.strokeBorder(stroke, lineWidth: Stroke.hairline)
                }
            }
    }
}

/// The frame every field shares: the field's height, the field's padding, its container for
/// the current state, and dimmed contents while disabled.
struct FieldChrome: ViewModifier {
    var isFocused: Bool
    var isHovered: Bool
    var joined: HorizontalEdge.Set = []
    var padding: EdgeInsets = EdgeInsets(
        top: 0, leading: FieldMetrics.padding, bottom: 0, trailing: FieldMetrics.padding)
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.fieldStateOverride) private var override

    func body(content: Content) -> some View {
        content
            .opacity(isEnabled ? 1 : Opacity.faint)
            .padding(padding)
            .frame(maxWidth: .infinity, minHeight: FieldMetrics.height, alignment: .leading)
            .fieldBackground(state, joined: joined)
            .contentShape(FieldShape.make(joined: joined))
    }

    private var state: FieldState {
        if !isEnabled { return .disabled }
        if let override { return override }
        if isFocused { return .focused }
        return isHovered ? .hovered : .rest
    }
}

extension View {
    /// The shared field frame and container.
    func fieldChrome(isFocused: Bool = false, isHovered: Bool = false) -> some View {
        modifier(FieldChrome(isFocused: isFocused, isHovered: isHovered))
    }

    /// The shared field frame with custom padding, for fields whose content reaches an edge.
    func fieldChrome(
        isFocused: Bool = false, isHovered: Bool = false, joined: HorizontalEdge.Set = [], padding: EdgeInsets
    ) -> some View {
        modifier(FieldChrome(isFocused: isFocused, isHovered: isHovered, joined: joined, padding: padding))
    }
}

extension Opacity {
    /// A raised tile's shadow: barely there, so the tile reads as lifted rather than outlined.
    public static let tileShadow: Double = 0.12
    /// A raised tile's top highlight in dark, where a shadow wouldn't show.
    public static let tileHighlight: Double = 0.12
    /// A slider thumb's shadow, enough to lift white off a light column.
    public static let thumbShadow: Double = 0.25
    /// How far a slider thumb's white is shaded toward black in dark.
    public static let darkThumbShade: Double = 0.22
    /// A tint-filled button while pressed.
    public static let pressed: Double = 0.8
}
