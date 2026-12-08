import SwiftUI

/// One item of a list inside an inspector section (a timeline element, a layer, a marker): its
/// kind glyph, its name, a quiet trailing figure, and a click that chooses it. The chosen item
/// sits on the accent's wash in a field's shape, as a month grid's chosen day; a pointer lifts
/// the others with the one hover.
///
///     InspectorSection("Zoom", detail: "4") {
///         ForEach(zooms) { zoom in
///             InspectorItemRow(zoom.name, detail: zoom.timecode, systemImage: "plus.magnifyingglass",
///                              value: zoom.id, selection: $selected)
///         }
///     }
///
/// The glyph starts where the section's title starts, the wash reaching a field's padding before
/// it, as an inline add field's box; the wash ends on the row's edge, where the section's fields
/// end, and the figure sits a field's padding inside it, as a field's content does. A
/// list in a sidebar column stays a `List(.sidebar)` of ``MetaRow``s: this is for inspectors.
public struct InspectorItemRow<Value: Hashable>: View {
    private let title: Text
    private let detail: Text?
    private let systemImage: String
    private let value: Value
    @Binding private var selection: Value?
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    /// An item titled with a localized key, chosen when `selection` is `value`.
    public init(
        _ title: LocalizedStringKey, detail: LocalizedStringKey? = nil, systemImage: String, value: Value,
        selection: Binding<Value?>
    ) {
        self.init(
            title: Text(title), detail: detail.map { Text($0) }, systemImage: systemImage, value: value,
            selection: selection)
    }

    /// An item named by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S, detail: String? = nil, systemImage: String, value: Value, selection: Binding<Value?>
    ) {
        self.init(
            title: Text(title), detail: detail.map { Text($0) }, systemImage: systemImage, value: value,
            selection: selection)
    }

    private init(title: Text, detail: Text?, systemImage: String, value: Value, selection: Binding<Value?>) {
        self.title = title
        self.detail = detail
        self.systemImage = systemImage
        self.value = value
        self._selection = selection
    }

    private var isSelected: Bool { selection == value }

    public var body: some View {
        Button {
            selection = value
        } label: {
            HStack(spacing: FieldMetrics.prefixSpacing) {
                Image(systemName: systemImage)
                    .controlGlyph()
                    .foregroundStyle(FieldColors.glyph(.quiet, isEnabled: isEnabled))
                    .frame(width: InspectorMetrics.itemGlyphWidth)
                    .accessibilityHidden(true)
                KitText(title, role: .body)
                    .foregroundStyle(isEnabled ? .primary : .tertiary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .helpWhenTruncated(title)
                    .layoutPriority(1)
                Spacer(minLength: Spacing.small)
                if let detail {
                    KitText(detail, role: .body)
                        .foregroundStyle(isEnabled ? .secondary : .tertiary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            .padding(.horizontal, FieldMetrics.padding)
            .frame(maxWidth: .infinity, minHeight: FieldMetrics.height, alignment: .leading)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: FieldMetrics.radius, style: .continuous)
                        .fill(FieldColors.onWash())
                }
            }
            .hoverHighlight(isHovered && !isSelected && isEnabled)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onPointerHover { isHovered = $0 }
        // The glyph on the title's edge: the wash reaches past it. It ends on the row's edge, as a
        // field does, so it never meets the column's edge.
        .padding(.leading, -FieldMetrics.padding)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(detail ?? Text(verbatim: ""))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
