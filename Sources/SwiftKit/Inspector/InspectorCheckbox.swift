import SwiftUI

/// A checkbox in the field language: a small square on a field's fill, filled with the tint and
/// a white check while on, its label beside it. Clicking the label toggles it, as the system's
/// checkbox does; while disabled the box and its label dim together. ``InspectorToggle`` draws
/// its option with it on the Mac (a switch on iOS).
///
///     Toggle(isOn: $follow) { ToggleTitle("Follow Cursor", detail: "The zoom tracks the pointer.") }
///         .toggleStyle(FieldCheckboxToggleStyle())
public struct FieldCheckboxToggleStyle: ToggleStyle {
    /// The field-language checkbox.
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        FieldCheckboxRow(configuration: configuration)
    }
}

private struct FieldCheckboxRow: View {
    let configuration: ToggleStyleConfiguration
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: FieldMetrics.prefixSpacing) {
                // Sits on the label's first line, whatever the label's height.
                KitText(Text(verbatim: " "), role: .body)
                    .hidden()
                    .frame(width: 0)
                    .overlay { FieldCheckbox(isOn: configuration.isOn, isHovered: isHovered && isEnabled) }
                    .frame(width: FieldMetrics.checkboxSize)
                configuration.label
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            // A one-line option is a field row's height, as every control on the grid.
            .frame(minHeight: FieldMetrics.height)
            .opacity(isEnabled ? 1 : Opacity.faint)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onPointerHover { isHovered = $0 }
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

/// The box of a field checkbox: the track's fill, a step stronger than a field's so small a
/// square keeps its edge (one more under the pointer), or the tint with a white check while on.
struct FieldCheckbox: View {
    let isOn: Bool
    var isHovered = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: FieldMetrics.checkboxRadius, style: .continuous)
        ZStack {
            if isOn {
                shape.fill(.tint)
                Image(systemName: "checkmark")
                    .chevronGlyph()
                    .foregroundStyle(.white)
            } else {
                shape.fill(isHovered ? FieldColors.pressedFill(colorScheme: colorScheme) : FieldColors.track())
            }
        }
        .frame(width: FieldMetrics.checkboxSize, height: FieldMetrics.checkboxSize)
        .accessibilityHidden(true)
    }
}
