import SwiftUI

/// A choice as an inspector row: its title above, a ``DropdownField`` across the field columns.
/// The word-labeled form of a dropdown; a dropdown whose prefix says what it is needs no title.
///
///     InspectorPicker("Blend Mode", selection: $blend) {
///         ForEach(BlendMode.allCases) { Text($0.title).tag($0) }
///     }
public struct InspectorPicker<SelectionValue: Hashable, Content: View>: View {
    private let title: Text
    private let prefix: FieldPrefix?
    @Binding private var selection: SelectionValue
    private let content: Content

    /// A picker row titled with a localized key.
    public init(
        _ title: LocalizedStringKey, prefix: FieldPrefix? = nil, selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.prefix = prefix
        _selection = selection
        self.content = content()
    }

    /// A picker row titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, prefix: FieldPrefix? = nil, selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.prefix = prefix
        _selection = selection
        self.content = content()
    }

    public var body: some View {
        FieldRow(
            title: title,
            content: DropdownField(title: title, prefix: prefix, selection: $selection, content: content),
            accessory: EmptyView())
    }
}

/// An on/off option as an inspector row: a field checkbox (``FieldCheckboxToggleStyle``) before
/// its title (a switch on iOS), with an optional explanation under the title in the label style,
/// as a section's footer. Options are always worded this way, never as a label
/// beside a trailing control.
///
///     InspectorToggle("Follow Cursor", detail: "The zoom tracks the pointer.", isOn: $follow)
public struct InspectorToggle: View {
    private let title: Text
    private let detail: Text?
    @Binding private var isOn: Bool

    /// A toggle row titled with a localized key.
    public init(_ title: LocalizedStringKey, detail: LocalizedStringKey? = nil, isOn: Binding<Bool>) {
        self.title = Text(title)
        self.detail = detail.map { Text($0) }
        _isOn = isOn
    }

    /// A toggle row titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(_ title: Title, detail: String? = nil, isOn: Binding<Bool>) {
        self.title = Text(title)
        self.detail = detail.map { Text($0) }
        _isOn = isOn
    }

    public var body: some View {
        Toggle(isOn: $isOn) {
            ToggleTitle(title: title, detail: detail)
        }
        .fieldCheckboxToggleStyle()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A toggle's label with an explanation under it, for checkboxes whose title alone doesn't say
/// what they do. ``InspectorToggle`` uses it; use it directly in a `Toggle` of your own.
///
///     Toggle(isOn: $follow) { ToggleTitle("Follow Cursor", detail: "The zoom tracks the pointer.") }
///         .toggleStyle(FieldCheckboxToggleStyle())
///
/// The detail is in the label style (body size, secondary), the one style of explanatory text
/// in a column, as a section's footer and a message.
public struct ToggleTitle: View {
    private let title: Text
    private let detail: Text?

    /// A title and optional detail with localized keys.
    public init(_ title: LocalizedStringKey, detail: LocalizedStringKey? = nil) {
        self.title = Text(title)
        self.detail = detail.map { Text($0) }
    }

    /// A title and optional detail with strings shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(_ title: Title, detail: String? = nil) {
        self.title = Text(title)
        self.detail = detail.map { Text($0) }
    }

    init(title: Text, detail: Text?) {
        self.title = title
        self.detail = detail
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxSmall) {
            KitText(title, role: .body)
                .fixedSize(horizontal: false, vertical: true)
            if let detail {
                KitText(detail, role: .label)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A run of rows inside a section that opens and closes, and can be switched on and off: a
/// chevron in a field's prefix slot and the title where field values start, the eye toggle in the accessory column on the line of the rows'
/// accessories, as on a section's header. Its rows stay on the section's grid and are disabled
/// while it's off.
public struct ToggleDisclosureGroup<Content: View>: View {
    private let title: Text
    private let isOn: Binding<Bool>?
    private let isExpanded: Binding<Bool>?
    private let content: Content
    @State private var isExpandedLocally = false

    /// A group titled with a localized key; `isOn` nil for groups that are always on, and
    /// `isExpanded` nil to let the group keep its own disclosure state.
    public init(
        _ title: LocalizedStringKey, isOn: Binding<Bool>? = nil,
        isExpanded: Binding<Bool>? = nil, @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.isOn = isOn
        self.isExpanded = isExpanded
        self.content = content()
    }

    /// A group titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, isOn: Binding<Bool>? = nil, isExpanded: Binding<Bool>? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.isOn = isOn
        self.isExpanded = isExpanded
        self.content = content()
    }

    private var expanded: Binding<Bool> { isExpanded ?? $isExpandedLocally }

    public var body: some View {
        VStack(alignment: .leading, spacing: InspectorMetrics.rowSpacing) {
            HStack(spacing: FieldMetrics.columnGap) {
                Button {
                    withAnimation(.interface) { expanded.wrappedValue.toggle() }
                } label: {
                    // The chevron in a field's prefix slot and the title on the x where field
                    // values start, so the group reads as part of the grid.
                    HStack(spacing: FieldMetrics.prefixSpacing) {
                        Image(systemName: "chevron.forward")
                            .chevronGlyph()
                            .foregroundStyle(FieldColors.glyph(.action))
                            .rotationEffect(.degrees(expanded.wrappedValue ? 90 : 0))
                            .frame(width: FieldMetrics.prefixWidth)
                            .accessibilityHidden(true)
                        KitText(title, role: .body)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .padding(.leading, FieldMetrics.padding)
                    .frame(maxWidth: .infinity, minHeight: FieldMetrics.height, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityValue(expanded.wrappedValue ? Text("Expanded") : Text("Collapsed"))
                .accessibilityHint(Text("Shows or hides the group's settings"))
                if let isOn {
                    SectionToggle(title: title, isOn: isOn)
                        .frame(width: FieldMetrics.accessoryWidth, height: FieldMetrics.height)
                }
            }
            .reachingAccessoryColumn()
            .usesAccessoryColumn(isOn != nil)
            if expanded.wrappedValue {
                VStack(alignment: .leading, spacing: InspectorMetrics.rowSpacing) {
                    content
                }
                .disabled(!(isOn?.wrappedValue ?? true))
            }
        }
    }
}

/// Text as an inspector row: its title above, a ``TextValueField`` across the field columns that
/// edits a draft and commits once, on Return or when focus leaves: it writes `text` then calls
/// `onCommit`, only when the text changed. Escape cancels the draft.
///
///     InspectorTextField("Name", text: $clip.name)
///
/// Give it an `.id` of the item it edits: switching items then commits the draft to the item it
/// was typed for.
public struct InspectorTextField: View {
    private let title: Text
    private let text: Binding<String>
    private let prompt: Text?
    private let axis: Axis
    private let onCommit: (String) -> Void

    /// A text row titled with a localized key.
    public init(
        _ title: LocalizedStringKey, text: Binding<String>, prompt: Text? = nil,
        axis: Axis = .horizontal, onCommit: @escaping (String) -> Void = { _ in }
    ) {
        self.title = Text(title)
        self.text = text
        self.prompt = prompt
        self.axis = axis
        self.onCommit = onCommit
    }

    /// A text row titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, text: Binding<String>, prompt: Text? = nil, axis: Axis = .horizontal,
        onCommit: @escaping (String) -> Void = { _ in }
    ) {
        self.title = Text(title)
        self.text = text
        self.prompt = prompt
        self.axis = axis
        self.onCommit = onCommit
    }

    public var body: some View {
        FieldRow(
            title: title,
            content: TextValueField(
                title: title, text: text, prefix: nil, prompt: prompt, axis: axis, onCommit: onCommit),
            accessory: EmptyView())
    }
}

/// A fact as a row: its name secondary in the first field column, its value primary in the
/// second, selectable, figures in tabular digits. No box and no rules: a run of facts reads as
/// a table because the values share one left edge.
///
/// One line each: a name or value too long for its column truncates in the middle (a file
/// name's start and its extension both tell it apart) and shows whole as help.
public struct InspectorValueRow: View {
    private let title: Text
    private let value: String
    @Environment(\.isEnabled) private var isEnabled

    /// A row titled with a localized key.
    public init(_ title: LocalizedStringKey, value: String) {
        self.title = Text(title)
        self.value = value
    }

    /// A row titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(_ title: Title, value: String) {
        self.title = Text(title)
        self.value = value
    }

    init(title: Text, value: String) {
        self.title = title
        self.value = value
    }

    public var body: some View {
        FieldColumnsLayout(spacing: FieldMetrics.columnGap) {
            KitText(title, role: .label)
                .foregroundStyle(isEnabled ? .secondary : .tertiary)
                .lineLimit(1)
                .truncationMode(.middle)
                .help(title)
                .frame(maxWidth: .infinity, minHeight: InspectorMetrics.valueRowHeight, alignment: .leading)
            KitText(value, role: .body)
                .monospacedDigit()
                .lineLimit(1)
                .truncationMode(.middle)
                .textSelection(.enabled)
                .help(Text(verbatim: value))
                .frame(maxWidth: .infinity, minHeight: InspectorMetrics.valueRowHeight, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// A run of facts (project, clip, media details) as ``InspectorValueRow``s set tight, so they
/// read as one table.
///
///     InspectorValueList(["Name": "Untitled Project", "Frame Rate": "24 fps"])
///
/// Literal titles are localized keys; titles built at runtime use the `StringProtocol` form.
public struct InspectorValueList: View {
    private let rows: [(title: Text, value: String)]

    /// The facts, in order, as localized titles and their values.
    public init(_ rows: KeyValuePairs<LocalizedStringKey, String>) {
        self.rows = rows.map { (Text($0.key), $0.value) }
    }

    /// The facts, in order, as titles shown as is and their values.
    @_disfavoredOverload
    public init<Title: StringProtocol>(_ rows: KeyValuePairs<Title, String>) {
        self.rows = rows.map { (Text($0.key), $0.value) }
    }

    public var body: some View {
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rows.indices, id: \.self) { index in
                    InspectorValueRow(title: rows[index].title, value: rows[index].value)
                }
            }
        }
    }
}

/// A title for a run of rows inside a section, quieter than the section's title: body size,
/// regular, primary, with room above it.
public struct InspectorSubheading: View {
    private let title: Text

    /// A subheading with a localized key.
    public init(_ title: LocalizedStringKey) {
        self.title = Text(title)
    }

    /// A subheading with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(_ title: Title) {
        self.title = Text(title)
    }

    public var body: some View {
        KitText(title, role: .body)
            .lineLimit(1)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, Spacing.xSmall)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
