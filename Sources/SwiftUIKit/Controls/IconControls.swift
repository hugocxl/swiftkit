import SwiftUI

/// An icon-only button the size of a field's height: a bare primary glyph that a pointer lifts
/// with the hover fill. For a section header's actions and a row's accessory column. The title is
/// its help and its VoiceOver label.
///
///     IconButton("Add Fill", systemImage: "plus", emphasis: .quiet) { addFill() }
///
/// `emphasis` is `.action` (primary) for anything that acts; `.quiet` (secondary) only for a
/// button that offers rather than acts, such as an add button.
public struct IconButton: View {
    private enum Icon {
        case symbol(String, rotation: Angle)
        case glyph(KitGlyph)
    }

    private let title: Text
    private let icon: Icon
    private let role: ButtonRole?
    private let emphasis: GlyphEmphasis
    private let action: () -> Void

    /// A button with a localized title. `rotation` turns the glyph, for an action whose symbol
    /// exists in one direction only.
    public init(
        _ title: LocalizedStringKey, systemImage: String, rotation: Angle = .zero, role: ButtonRole? = nil,
        emphasis: GlyphEmphasis = .action, action: @escaping () -> Void
    ) {
        self.init(
            title: Text(title), systemImage: systemImage, rotation: rotation, role: role, emphasis: emphasis,
            action: action)
    }

    /// A button with a title shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, systemImage: String, rotation: Angle = .zero, role: ButtonRole? = nil,
        emphasis: GlyphEmphasis = .action, action: @escaping () -> Void
    ) {
        self.init(
            title: Text(title), systemImage: systemImage, rotation: rotation, role: role, emphasis: emphasis,
            action: action)
    }

    /// A button showing a glyph the kit draws (collapse, the flip pair, the alignment actions),
    /// where SF Symbols has no close match to the design reference.
    public init(
        _ title: LocalizedStringKey, glyph: KitGlyph, role: ButtonRole? = nil,
        emphasis: GlyphEmphasis = .action, action: @escaping () -> Void
    ) {
        self.init(title: Text(title), icon: .glyph(glyph), role: role, emphasis: emphasis, action: action)
    }

    /// A button showing a drawn glyph, with a title shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, glyph: KitGlyph, role: ButtonRole? = nil,
        emphasis: GlyphEmphasis = .action, action: @escaping () -> Void
    ) {
        self.init(title: Text(title), icon: .glyph(glyph), role: role, emphasis: emphasis, action: action)
    }

    init(
        title: Text, systemImage: String, rotation: Angle = .zero, role: ButtonRole? = nil,
        emphasis: GlyphEmphasis = .action, action: @escaping () -> Void
    ) {
        self.init(title: title, icon: .symbol(systemImage, rotation: rotation), role: role, emphasis: emphasis, action: action)
    }

    private init(title: Text, icon: Icon, role: ButtonRole?, emphasis: GlyphEmphasis, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.role = role
        self.emphasis = emphasis
        self.action = action
    }

    public var body: some View {
        Button(role: role, action: action) {
            Label { title } icon: { iconView }
                .labelStyle(.iconOnly)
        }
        .buttonStyle(IconButtonStyle(emphasis: emphasis))
        .help(title)
    }

    @ViewBuilder
    private var iconView: some View {
        switch icon {
        case let .symbol(name, rotation):
            Image(systemName: name).rotationEffect(rotation)
        case let .glyph(glyph):
            glyph
        }
    }
}

/// The look of an icon button: a field-sized square (or an equal share of an action group),
/// a hover fill, and a stronger one while pressed.
struct IconButtonStyle: ButtonStyle {
    var emphasis: GlyphEmphasis = .action

    func makeBody(configuration: Configuration) -> some View {
        IconButtonBody(configuration: configuration, emphasis: emphasis)
    }
}

private struct IconButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let emphasis: GlyphEmphasis
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.iconButtonFillsTile) private var inGroup

    var body: some View {
        let size = FieldMetrics.iconButtonSize
        let shape = RoundedRectangle(cornerRadius: inGroup ? 0 : FieldMetrics.radius, style: .continuous)
        configuration.label
            .controlGlyph()
            .foregroundStyle(FieldColors.glyph(isHovered ? .action : emphasis, isEnabled: isEnabled))
            .frame(width: inGroup ? nil : size, height: size)
            .frame(maxWidth: inGroup ? .infinity : nil)
            .background(background, in: shape)
            .hoverHighlight(isEnabled && isHovered && !configuration.isPressed, cornerRadius: shape.cornerSize.width)
            .contentShape(shape)
            .onPointerHover { isHovered = $0 }
    }

    /// Bare icons have no fill at rest; a group draws its tiles behind its buttons, which add
    /// the press step here and the one hover above.
    private var background: AnyShapeStyle {
        if isEnabled, configuration.isPressed { return FieldColors.pressedFill(colorScheme: colorScheme) }
        return AnyShapeStyle(.clear)
    }
}

/// An on/off setting drawn as an icon the size of a field's height, for a row's accessory column
/// or a header. The title is its help and its VoiceOver label. Two kinds:
///
/// - A mode (one glyph): off is a bare primary glyph; on is the accent's wash with the glyph in
///   the accent. The wash is the only mark a mode is on, as a design tool's suggestion or
///   constraints toggle.
///
///       IconToggle("Constrain Proportions", systemImage: "link", isOn: $constrains)
///
/// - A state (`offSystemImage`, as an eye and a crossed-out eye): the glyph itself says the
///   state, so there is no wash: on is the primary `systemImage`, off the secondary
///   `offSystemImage`.
///
///       IconToggle("Visible", systemImage: "eye", offSystemImage: "eye.slash", isOn: $isVisible)
public struct IconToggle: View {
    private let title: Text
    private let systemImage: String
    private let offSystemImage: String?
    @Binding private var isOn: Bool

    init(title: Text, systemImage: String, offSystemImage: String? = nil, isOn: Binding<Bool>) {
        self.title = title
        self.systemImage = systemImage
        self.offSystemImage = offSystemImage
        _isOn = isOn
    }

    /// A toggle with a localized title; `offSystemImage` makes it a state toggle, without a wash.
    public init(
        _ title: LocalizedStringKey, systemImage: String, offSystemImage: String? = nil, isOn: Binding<Bool>
    ) {
        self.init(title: Text(title), systemImage: systemImage, offSystemImage: offSystemImage, isOn: isOn)
    }

    /// A toggle with a title shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, systemImage: String, offSystemImage: String? = nil, isOn: Binding<Bool>
    ) {
        self.init(title: Text(title), systemImage: systemImage, offSystemImage: offSystemImage, isOn: isOn)
    }

    public var body: some View {
        Toggle(isOn: $isOn) {
            Label { title } icon: { Image(systemName: isOn ? systemImage : (offSystemImage ?? systemImage)) }
        }
        .toggleStyle(IconToggleStyle(isMode: offSystemImage == nil))
        .help(title)
    }
}

/// The look of an ``IconToggle``: a mode washes while on; a state only changes its glyph.
struct IconToggleStyle: ToggleStyle {
    var isMode = true

    func makeBody(configuration: Configuration) -> some View {
        IconToggleBody(configuration: configuration, isMode: isMode)
    }
}

private struct IconToggleBody: View {
    let configuration: ToggleStyleConfiguration
    let isMode: Bool
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let size = FieldMetrics.iconButtonSize
        let shape = RoundedRectangle(cornerRadius: FieldMetrics.radius, style: .continuous)
        let washes = isMode && configuration.isOn
        Button {
            configuration.isOn.toggle()
        } label: {
            configuration.label
                .labelStyle(.iconOnly)
                .controlGlyph()
                .foregroundStyle(glyphStyle)
                .frame(width: size, height: size)
        }
        .buttonStyle(IconTogglePressStyle(washes: washes, isHovered: isHovered && isEnabled, shape: shape))
        .opacity(isEnabled ? 1 : Opacity.faint)
        .onPointerHover { isHovered = $0 }
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }

    private var glyphStyle: AnyShapeStyle {
        if isMode {
            return configuration.isOn ? AnyShapeStyle(.tint) : FieldColors.glyph(.action)
        }
        return FieldColors.glyph(configuration.isOn || (isHovered && isEnabled) ? .action : .quiet)
    }
}

/// An icon toggle's fill: the pressed step while the pointer holds it down (as an icon button's),
/// else the wash of a mode that is on, else the hover fill.
private struct IconTogglePressStyle: ButtonStyle {
    let washes: Bool
    let isHovered: Bool
    let shape: RoundedRectangle
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                if configuration.isPressed, isEnabled {
                    shape.fill(FieldColors.pressedFill(colorScheme: colorScheme))
                } else if washes {
                    shape.fill(FieldColors.onWash())
                }
            }
            .hoverHighlight(isHovered && !washes && !(configuration.isPressed && isEnabled), cornerRadius: shape.cornerSize.width)
            .contentShape(shape)
    }
}

extension EnvironmentValues {
    /// Set inside an action group, whose buttons fill their tiles; the group clips each to its
    /// tile's shape.
    @Entry var iconButtonFillsTile = false
}

/// A row of icon buttons as field tiles, each an equal share of the width, 2 pt apart with the
/// column showing through (no drawn line): the alignment and transform actions of a design tool.
/// The group's outer corners are a field's; where tiles meet they are nearly square. Glyphs are
/// primary; a pointer darkens the tile under it.
///
///     IconActionGroup {
///         IconButton("Align Left", glyph: .alignLeft) { … }
///         IconButton("Align Center", glyph: .alignHorizontalCenter) { … }
///     }
public struct IconActionGroup<Content: View>: View {
    private let content: Content

    /// A group of the ``IconButton``s `content` builds.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        HStack(spacing: FieldMetrics.tileGap) {
            Group(subviews: content) { subviews in
                ForEach(Array(subviews.enumerated()), id: \.element.id) { index, subview in
                    let joins = Self.joins(index: index, count: subviews.count)
                    subview
                        .frame(maxWidth: .infinity)
                        .fieldBackground(.rest, joined: joins)
                        .clipShape(FieldShape.make(joined: joins))
                }
            }
        }
        .environment(\.iconButtonFillsTile, true)
        .frame(maxWidth: .infinity)
    }

    /// The edges where the tile at `index` of `count` meets a neighbour.
    nonisolated static func joins(index: Int, count: Int) -> HorizontalEdge.Set {
        var joins: HorizontalEdge.Set = []
        if index > 0 { joins.insert(.leading) }
        if index < count - 1 { joins.insert(.trailing) }
        return joins
    }
}

/// A single choice among two to five options drawn as glyphs (alignment, direction), in one
/// field-shaped track. The chosen segment is the raised tile (``SwiftUICore/View/glyphTile(isSelected:cornerRadius:namespace:)``)
/// with its glyph primary; the others are secondary glyphs a pointer lifts. One keyboard stop:
/// the arrow keys move the selection, and focus draws the field's accent border. VoiceOver reads
/// a native picker named by the title, each option by its title, which is also its help.
///
///     IconSegmentedControl("Text Alignment", selection: $alignment, options: [.leading, .center, .trailing],
///                          optionTitle: { Text($0.title) }, systemImage: { $0.systemImage })
public struct IconSegmentedControl<Value: Hashable>: View {
    private let title: Text
    @Binding private var selection: Value
    private let options: [Value]
    private let optionTitle: (Value) -> Text
    private let glyph: (Value) -> SegmentGlyph
    @Namespace private var namespace

    /// A control choosing `selection` among `options`, named with a localized key.
    public init(
        _ title: LocalizedStringKey,
        selection: Binding<Value>,
        options: [Value],
        optionTitle: @escaping (Value) -> Text,
        systemImage: @escaping (Value) -> String
    ) {
        self.title = Text(title)
        _selection = selection
        self.options = options
        self.optionTitle = optionTitle
        self.glyph = { .symbol(systemImage($0)) }
    }

    /// A control named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        selection: Binding<Value>,
        options: [Value],
        optionTitle: @escaping (Value) -> Text,
        systemImage: @escaping (Value) -> String
    ) {
        self.title = Text(title)
        _selection = selection
        self.options = options
        self.optionTitle = optionTitle
        self.glyph = { .symbol(systemImage($0)) }
    }

    /// A control whose options are glyphs the kit draws (``KitGlyph``), such as corner styles,
    /// named with a localized key.
    public init(
        _ title: LocalizedStringKey,
        selection: Binding<Value>,
        options: [Value],
        optionTitle: @escaping (Value) -> Text,
        glyph: @escaping (Value) -> KitGlyph
    ) {
        self.title = Text(title)
        _selection = selection
        self.options = options
        self.optionTitle = optionTitle
        self.glyph = { .kit(glyph($0)) }
    }

    /// A control of drawn glyphs named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        selection: Binding<Value>,
        options: [Value],
        optionTitle: @escaping (Value) -> Text,
        glyph: @escaping (Value) -> KitGlyph
    ) {
        self.title = Text(title)
        _selection = selection
        self.options = options
        self.optionTitle = optionTitle
        self.glyph = { .kit(glyph($0)) }
    }

    public var body: some View {
        let inner = FieldMetrics.height - FieldMetrics.segmentInset * 2
        ChoiceGrid(
            title: title, selection: $selection.animation(.interface), options: options,
            arrangement: .columns(max(1, options.count)), spacing: 0,
            chrome: .field(inset: FieldMetrics.segmentInset), optionTitle: optionTitle
        ) { option, isSelected in
            SegmentCell(glyph: glyph(option), isSelected: isSelected, namespace: namespace)
                .frame(height: inner)
        }
    }
}

/// A segment's glyph: an SF Symbol, or one the kit draws.
enum SegmentGlyph {
    case symbol(String)
    case kit(KitGlyph)
}

extension IconSegmentedControl where Value: InspectorPageItem {
    /// A control over items that carry their own title and symbol, such as a column's pages.
    public init(_ title: LocalizedStringKey, selection: Binding<Value>, options: [Value]) {
        self.init(
            title, selection: selection, options: options, optionTitle: { Text($0.title) },
            systemImage: { $0.systemImage })
    }
}

/// One segment: its glyph, on the raised tile when chosen.
struct SegmentCell: View {
    let glyph: SegmentGlyph
    let isSelected: Bool
    let namespace: Namespace.ID

    var body: some View {
        Group {
            switch glyph {
            case .symbol(let name): Image(systemName: name).controlGlyph()
            case .kit(let glyph): glyph
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
            .glyphTile(isSelected: isSelected, namespace: namespace)
    }
}
