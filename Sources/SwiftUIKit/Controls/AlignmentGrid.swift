import SwiftUI

/// One of nine points of a frame: its corners, the middles of its edges, and its center.
///
/// Named `AnchorPosition` rather than `Anchor` so it never collides with SwiftUI's `Anchor<Value>`
/// in a file that imports both.
public enum AnchorPosition: String, CaseIterable, Sendable, Hashable, Codable {
    case topLeading, top, topTrailing
    case leading, center, trailing
    case bottomLeading, bottom, bottomTrailing

    /// The point's name, for VoiceOver and help. Leading and trailing rather than left and
    /// right, since the grid follows the layout direction.
    public var title: LocalizedStringResource {
        switch self {
        case .topLeading: "Top Leading"
        case .top: "Top"
        case .topTrailing: "Top Trailing"
        case .leading: "Leading"
        case .center: "Center"
        case .trailing: "Trailing"
        case .bottomLeading: "Bottom Leading"
        case .bottom: "Bottom"
        case .bottomTrailing: "Bottom Trailing"
        }
    }

    /// The point in a unit square, for placing content.
    public var unitPoint: UnitPoint {
        UnitPoint(x: Double(column) / 2, y: Double(row) / 2)
    }

    /// The matching alignment, for a frame or overlay.
    public var alignment: Alignment {
        let horizontal: [HorizontalAlignment] = [.leading, .center, .trailing]
        let vertical: [VerticalAlignment] = [.top, .center, .bottom]
        return Alignment(horizontal: horizontal[column], vertical: vertical[row])
    }

    /// The point's row, 0 (top) to 2 (bottom).
    public var row: Int {
        guard let index = Self.allCases.firstIndex(of: self) else { return 1 }
        return index / 3
    }

    /// The point's column, 0 (leading) to 2 (trailing).
    public var column: Int {
        guard let index = Self.allCases.firstIndex(of: self) else { return 1 }
        return index % 3
    }

    /// The point at `row` and `column`, each 0…2, or nil outside the grid.
    public init?(row: Int, column: Int) {
        guard (0..<3).contains(row), (0..<3).contains(column) else { return nil }
        self = Self.allCases[row * 3 + column]
    }
}

/// A choice of one of nine points of a frame (how content aligns, where a caption sits) as a 3×3
/// grid in a filled field, as a design tool's alignment box: every point a quiet dot, the chosen
/// one drawn as short accent bars standing for the aligned content, and the point under the
/// pointer as secondary bars. The title isn't drawn; it names the grid for VoiceOver, which sees
/// a native picker. The grid is one stop for the keyboard: the arrow keys move the point. In a
/// right-to-left layout the grid mirrors, as leading and trailing do.
///
///     FieldRow {
///         AlignmentGrid("Alignment", selection: $alignment)
///         NumberField("Gap", prefix: .symbol("arrow.left.and.right"), value: $gap)
///     }
///
/// It is two field rows tall, so it sits beside two stacked fields. `axis` is the direction the
/// content stacks in: vertical stacks draw horizontal bars, horizontal stacks vertical ones.
public struct AlignmentGrid: View {
    private let title: Text
    @Binding private var selection: AnchorPosition
    private let axis: Axis

    /// A grid choosing `selection`, named with a localized key.
    public init(_ title: LocalizedStringKey, selection: Binding<AnchorPosition>, axis: Axis = .vertical) {
        self.title = Text(title)
        _selection = selection
        self.axis = axis
    }

    /// A grid named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, selection: Binding<AnchorPosition>, axis: Axis = .vertical
    ) {
        self.title = Text(title)
        _selection = selection
        self.axis = axis
    }

    public var body: some View {
        let height = FieldMetrics.height(rows: 2)
        let inset = FieldMetrics.segmentInset
        ChoiceGrid(
            title: title, selection: $selection, options: AnchorPosition.allCases,
            arrangement: .columns(3), spacing: 0, chrome: .field(inset: inset), optionTitle: { Text($0.title) }
        ) { point, isSelected in
            AlignmentCell(point: point, axis: axis, isSelected: isSelected)
                .frame(height: (height - inset * 2) / 3)
        }
        .frame(height: height)
    }
}

/// One point of an alignment grid: a dot, or bars when chosen or hovered.
private struct AlignmentCell: View {
    let point: AnchorPosition
    let axis: Axis
    let isSelected: Bool
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            if isSelected || (isHovered && isEnabled) {
                bars
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            } else {
                // Grey dots, a step stronger in dark, where tertiary sinks into the field.
                Circle()
                    .fill(colorScheme == .dark ? AnyShapeStyle(.secondary) : AnyShapeStyle(.tertiary))
                    .frame(width: InspectorMetrics.Control.alignmentDot, height: InspectorMetrics.Control.alignmentDot)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        .onPointerHover { isHovered = $0 }
    }

    @ViewBuilder
    private var bars: some View {
        let lengths = InspectorMetrics.Control.alignmentBarLengths
        let thickness = InspectorMetrics.Control.alignmentBarThickness
        let spacing = InspectorMetrics.Control.alignmentBarSpacing
        switch axis {
        case .vertical:
            VStack(alignment: point.alignment.horizontal, spacing: spacing) {
                ForEach(lengths.indices, id: \.self) { index in
                    Capsule().frame(width: lengths[index], height: thickness)
                }
            }
            .frame(width: lengths.max() ?? 0)
        case .horizontal:
            HStack(alignment: point.alignment.vertical, spacing: spacing) {
                ForEach(lengths.indices, id: \.self) { index in
                    Capsule().frame(width: thickness, height: lengths[index])
                }
            }
            .frame(height: lengths.max() ?? 0)
        }
    }
}

/// Which edges of its container a layer is pinned to, as a design tool's constraints box: a
/// filled box with the layer drawn as a landscape outline marked "+" in its middle, and a mark
/// between the layer and each edge. A pinned edge is a bold accent bar; an unpinned one a
/// hairline. Click a mark to pin or unpin that edge. It is exactly two field rows and their gap
/// tall (``FieldMetrics/height(rows:)``), so it sits beside two stacked dropdowns on the grid.
///
///     FieldRow {
///         ConstraintsBox("Constraints", selection: $pinned)
///         VStack(spacing: FieldMetrics.rowGap) { DropdownField(…); DropdownField(…) }
///     }
///
/// The title isn't drawn; VoiceOver reads it and four toggles, one per edge. Leading and
/// trailing follow the layout direction.
public struct ConstraintsBox: View {
    private let title: Text
    @Binding private var selection: Edge.Set

    /// A box pinning the edges in `selection`, named with a localized key.
    public init(_ title: LocalizedStringKey, selection: Binding<Edge.Set>) {
        self.title = Text(title)
        _selection = selection
    }

    /// A box named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(_ title: Title, selection: Binding<Edge.Set>) {
        self.title = Text(title)
        _selection = selection
    }

    public var body: some View {
        let height = FieldMetrics.height(rows: 2)
        let layer = InspectorMetrics.Control.constraintsLayerSize
        let shape = RoundedRectangle(cornerRadius: FieldMetrics.colorSwatchRadius, style: .continuous)
        ZStack {
            // The layer: an outline on the box's own fill, so it reads as a frame in both modes.
            shape
                .strokeBorder(.separator, lineWidth: Stroke.hairline)
                .overlay {
                    Image(systemName: "plus")
                        .controlGlyph()
                        .foregroundStyle(FieldColors.glyph(.quiet))
                }
                .frame(width: layer.width, height: layer.height)
                .opacity(isEnabled ? 1 : Opacity.faint)
            HStack(spacing: 0) {
                ConstraintLine(edge: .leading, edges: $selection)
                Color.clear.frame(width: layer.width)
                ConstraintLine(edge: .trailing, edges: $selection)
            }
            VStack(spacing: 0) {
                ConstraintLine(edge: .top, edges: $selection)
                Color.clear.frame(height: layer.height)
                ConstraintLine(edge: .bottom, edges: $selection)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        // Exactly two field rows and their gap, so the box and the fields beside it share the grid.
        .fieldBackground(.rest)
        .accessibilityElement(children: .ignore)
        .accessibilityRepresentation {
            VStack {
                ForEach(ConstraintLine.order, id: \.self) { edge in
                    Toggle(isOn: ConstraintLine.binding(edge, in: $selection)) { Text(ConstraintLine.title(edge)) }
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(title)
        }
    }

    @Environment(\.isEnabled) private var isEnabled
}

/// One edge's mark in a constraints box: a hit area between the box's edge and the layer, with
/// the mark centered in it: a bold accent bar when pinned, a hairline when not.
private struct ConstraintLine: View {
    let edge: Edge
    @Binding var edges: Edge.Set
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    static let order: [Edge] = [.top, .leading, .trailing, .bottom]

    static func title(_ edge: Edge) -> LocalizedStringResource {
        switch edge {
        case .top: "Pin Top"
        case .leading: "Pin Leading"
        case .trailing: "Pin Trailing"
        case .bottom: "Pin Bottom"
        }
    }

    static func binding(_ edge: Edge, in edges: Binding<Edge.Set>) -> Binding<Bool> {
        Binding(
            get: { edges.wrappedValue.contains(Edge.Set(edge)) },
            set: { isOn in
                if isOn { edges.wrappedValue.insert(Edge.Set(edge)) } else { edges.wrappedValue.remove(Edge.Set(edge)) }
            })
    }

    /// The mark's size: along the edge's axis its length, across it its thickness. Left and right
    /// marks lie flat; top and bottom marks stand.
    static func size(isPinned: Bool, isVertical: Bool) -> CGSize {
        let control = InspectorMetrics.Control.self
        let length = isPinned ? control.constraintsPinnedLength : control.constraintsLineLength
        let thickness = isPinned ? control.constraintsPinnedThickness : control.constraintsLineThickness
        // A standing mark is shorter: the box has less room above and below the layer than beside it.
        return isVertical
            ? CGSize(width: thickness, height: length * control.constraintsStandingRatio)
            : CGSize(width: length, height: thickness)
    }

    var body: some View {
        let isOn = edges.contains(Edge.Set(edge))
        let isVertical = edge == .top || edge == .bottom
        let size = Self.size(isPinned: isOn, isVertical: isVertical)
        Capsule()
            .fill(style(isOn: isOn))
            .frame(width: size.width, height: size.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(.rect)
            .onTapGesture {
                if isEnabled { Self.binding(edge, in: $edges).wrappedValue.toggle() }
            }
            .onPointerHover { isHovered = $0 }
            .help(Text(Self.title(edge)))
            .opacity(isEnabled ? 1 : Opacity.faint)
    }

    private func style(isOn: Bool) -> AnyShapeStyle {
        if isOn { return AnyShapeStyle(.tint) }
        return FieldColors.glyph(isHovered && isEnabled ? .action : .quiet)
    }
}
