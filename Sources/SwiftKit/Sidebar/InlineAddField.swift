import SwiftUI

/// "Add a to-do…" at the end of a list of check rows, as a design tool's addable line: at rest a
/// quiet "+" centered on the checkboxes' column and the placeholder where the titles start, no
/// box; under the pointer the field's hover fill, and while editing the field itself (its fill
/// and the 1 pt accent border). A trailing slot previews what was understood (a date chip).
/// Return submits and keeps the focus for the next one; Escape clears and leaves. The same in a
/// `List(.sidebar)` and an `InspectorSection`.
public struct InlineAddField<Trailing: View>: View {
    private let placeholder: Text
    @Binding private var text: String
    private let onSubmit: () -> Void
    private let trailing: Trailing

    @FocusState private var isFocused: Bool
    @State private var isHovered = false
    @Environment(\.controlSize) private var controlSize
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.fieldStateOverride) private var override
    @Environment(\.isInInspectorSection) private var isInInspectorSection

    /// A field showing `placeholder` when empty; `onSubmit` runs on Return with text in it.
    public init(
        _ placeholder: LocalizedStringKey,
        text: Binding<String>,
        onSubmit: @escaping () -> Void,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(placeholder: Text(placeholder), text: text, onSubmit: onSubmit, trailing: trailing())
    }

    /// A field whose placeholder is a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ placeholder: S,
        text: Binding<String>,
        onSubmit: @escaping () -> Void,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(placeholder: Text(placeholder), text: text, onSubmit: onSubmit, trailing: trailing())
    }

    private init(placeholder: Text, text: Binding<String>, onSubmit: @escaping () -> Void, trailing: Trailing) {
        self.placeholder = placeholder
        self._text = text
        self.onSubmit = onSubmit
        self.trailing = trailing
    }

    public var body: some View {
        let state = fieldState
        HStack(spacing: SidebarMetrics.rowSpacing) {
            Button {
                isFocused = true
            } label: {
                Image(systemName: "plus")
                    .controlGlyph()
                    .foregroundStyle(FieldColors.glyph(state == .rest ? .quiet : .action))
                    .frame(width: SidebarMetrics.checkboxDiameter(controlSize))
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help(placeholder)
            // The field itself is the element VoiceOver reaches.
            .accessibilityHidden(true)
            // No visible label or prompt, and the placeholder drawn here: a sidebar list draws a
            // label or prompt in the primary color, whatever its style.
            TextField(text: $text) { EmptyView() }
                .labelsHidden()
                .textRole(.body)
                .accessibilityLabel(placeholder)
                .overlay(alignment: .leading) {
                    if text.isEmpty {
                        KitText(placeholder, role: .body)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .textFieldStyle(.plain)
                .lineLimit(1)
                .focused($isFocused)
                .onSubmit(submit)
                .onEscapeKey {
                    text = ""
                    isFocused = false
                }
            trailing
                .transition(.scale.combined(with: .opacity))
        }
        // In an inspector section the row runs to the section's edge, so the box ends there and
        // the trailing preview sits a field's padding inside it, as a field's content does.
        .padding(.trailing, isInInspectorSection ? SidebarMetrics.inlineAddFieldOutset : 0)
        // The field's box grows out around the row's content, so the "+" and the text stay on
        // the checkbox and title columns in every state.
        .background {
            if state != .rest {
                let shape = RoundedRectangle(cornerRadius: FieldMetrics.radius, style: .continuous)
                shape
                    .fill(FieldColors.fill(state, colorScheme: colorScheme))
                    .overlay {
                        if let stroke = FieldColors.stroke(state) {
                            shape.strokeBorder(stroke, lineWidth: Stroke.hairline)
                        }
                    }
                    .padding(.leading, -SidebarMetrics.inlineAddFieldOutset)
                    .padding(.trailing, isInInspectorSection ? 0 : -SidebarMetrics.inlineAddFieldOutset)
                    .frame(height: FieldMetrics.height)
            }
        }
        .sidebarRowHeight()
        .contentShape(.rect)
        .onPointerHover { isHovered = $0 }
        .animation(.interface, value: isFocused)
    }

    private var fieldState: FieldState {
        if let override { return override }
        if isFocused { return .focused }
        return isHovered ? .hovered : .rest
    }

    private func submit() {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        onSubmit()
        isFocused = true
    }
}

extension InlineAddField where Trailing == EmptyView {
    /// A field with no trailing preview.
    public init(_ placeholder: LocalizedStringKey, text: Binding<String>, onSubmit: @escaping () -> Void) {
        self.init(placeholder, text: text, onSubmit: onSubmit) { EmptyView() }
    }

    /// A field with no trailing preview, whose placeholder is a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ placeholder: S, text: Binding<String>, onSubmit: @escaping () -> Void) {
        self.init(placeholder, text: text, onSubmit: onSubmit) { EmptyView() }
    }
}
