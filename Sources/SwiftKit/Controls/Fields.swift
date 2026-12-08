import SwiftUI

/// Text in a filled field that edits a draft and commits once, on Return or when focus leaves,
/// so a typed name is one undo step rather than one per keystroke: it writes `text`, then calls
/// `onCommit` with the new text, only when the text changed. Escape puts the text back.
///
///     TextValueField("Name", text: $clip.name)
///     TextValueField("Name", text: $name) { undoManager.record(rename: $0) }
///
/// Give it an `.id` of the item it edits: switching items then commits the draft to the item it
/// was typed for. The title is read by VoiceOver; `prompt` shows while the text is empty.
public struct TextValueField: View {
    private let title: Text
    private let text: Binding<String>
    private let prefix: FieldPrefix?
    private let prompt: Text?
    private let axis: Axis
    private let onCommit: (String) -> Void
    @State private var draft: String?
    @State private var isHovered = false
    @FocusState private var isFocused: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.layoutDirection) private var layoutDirection

    /// A text field named with a localized title; `onCommit` receives only changed text.
    public init(
        _ title: LocalizedStringKey, text: Binding<String>, prefix: FieldPrefix? = nil,
        prompt: Text? = nil, axis: Axis = .horizontal, onCommit: @escaping (String) -> Void = { _ in }
    ) {
        self.init(
            title: Text(title), text: text, prefix: prefix, prompt: prompt, axis: axis,
            onCommit: onCommit)
    }

    /// A text field named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, text: Binding<String>, prefix: FieldPrefix? = nil, prompt: Text? = nil,
        axis: Axis = .horizontal, onCommit: @escaping (String) -> Void = { _ in }
    ) {
        self.init(
            title: Text(title), text: text, prefix: prefix, prompt: prompt, axis: axis,
            onCommit: onCommit)
    }

    init(
        title: Text, text: Binding<String>, prefix: FieldPrefix?, prompt: Text?, axis: Axis,
        onCommit: @escaping (String) -> Void
    ) {
        self.title = title
        self.text = text
        self.prefix = prefix
        self.prompt = prompt
        self.axis = axis
        self.onCommit = onCommit
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: FieldMetrics.prefixSpacing) {
            if let prefix { prefix }
            TextField(
                // No prompt shows nothing: the Mac would otherwise show the title as a placeholder.
                text: Binding(get: { draft ?? text.wrappedValue }, set: { draft = $0 }), prompt: prompt ?? Text(verbatim: ""),
                axis: axis
            ) {
                title
            }
            .textFieldStyle(.plain)
            .fieldTextPlacement(layoutDirection)
            .labelsHidden()
            .textRole(.body)
            .focused($isFocused)
            .onSubmit {
                submit()
                isFocused = false
            }
            // Escape throws the draft away and puts back the committed text.
            .onEscapeKey {
                draft = nil
                isFocused = false
            }
            .onChange(of: isFocused) {
                if !isFocused { submit() }
            }
            .onDisappear(perform: submit)
        }
        .padding(.vertical, axis == .vertical ? FieldMetrics.textVerticalPadding : 0)
        // A multi-line field is at least two rows of the grid, its text from the top.
        .frame(minHeight: axis == .vertical ? FieldMetrics.height(rows: 2) : nil, alignment: .top)
        .fieldChrome(isFocused: isFocused, isHovered: isHovered)
        .onTapGesture { if isEnabled { isFocused = true } }
        .onPointerHover { isHovered = $0 }
    }

    private func submit() {
        let typed = draft
        draft = nil
        Self.commit(draft: typed, to: text, onCommit: onCommit)
    }

    /// Commits a draft: writes it to `text`, then hands it to `onCommit`, only when it changes
    /// the text. Returns whether it committed.
    @discardableResult
    nonisolated static func commit(draft: String?, to text: Binding<String>, onCommit: (String) -> Void) -> Bool {
        guard let edit = edit(draft: draft, committed: text.wrappedValue) else { return false }
        text.wrappedValue = edit
        onCommit(edit)
        return true
    }

    /// The text to commit for a draft, or nil when it would change nothing.
    nonisolated static func edit(draft: String?, committed: String) -> String? {
        guard let draft, draft != committed else { return nil }
        return draft
    }
}

/// A choice drawn as a field: the chosen value, an optional prefix, and a chevron at the
/// trailing end; the system menu opens on click. Two forms:
///
///     // A picker: the menu checks the chosen option.
///     DropdownField("Blend Mode", prefix: .symbol("drop"), selection: $blend) {
///         ForEach(BlendMode.allCases) { Text($0.title).tag($0) }
///     }
///     // A menu of actions, showing a value the caller words.
///     DropdownField("Height", prefix: "H", value: "Hug") {
///         Button("Fixed Height") { … }
///         Button("Hug Contents") { … }
///     }
///
/// `.fieldVariant(.outlined)` draws the quieter transparent field with a hairline, for secondary
/// selects. The title names the choice for VoiceOver; it isn't drawn (a ``FieldRow`` title or the
/// prefix says what it is).
public struct DropdownField<SelectionValue: Hashable, Content: View>: View {
    private enum Source {
        case picker(Binding<SelectionValue>)
        case menu(Text)
    }

    private let title: Text
    private let prefix: FieldPrefix?
    private let source: Source
    private let content: Content
    @State private var isHovered = false

    /// A picker field choosing `selection` among the tagged views `content` builds.
    public init(
        _ title: LocalizedStringKey, prefix: FieldPrefix? = nil,
        selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .picker(selection)
        self.content = content()
    }

    /// A picker field named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, prefix: FieldPrefix? = nil, selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .picker(selection)
        self.content = content()
    }

    init(title: Text, prefix: FieldPrefix?, selection: Binding<SelectionValue>, content: Content) {
        self.title = title
        self.prefix = prefix
        self.source = .picker(selection)
        self.content = content
    }

    public var body: some View {
        control
            .fieldChrome(isFocused: false, isHovered: isHovered, padding: EdgeInsets())
            .onPointerHover { isHovered = $0 }
    }

    /// The prefix, the value and the chevron, filling the field so a click anywhere opens it.
    /// The value never clips: too long beside the prefix, the field drops the prefix glyph (the
    /// title still names it in help and VoiceOver), and only then truncates the value.
    private func label(_ value: some View) -> some View {
        let value = value
            .textRole(.body)
            .foregroundStyle(.primary)
            .lineLimit(1)
        return HStack(spacing: FieldMetrics.prefixSpacing) {
            ViewThatFits(in: .horizontal) {
                if let prefix {
                    HStack(spacing: FieldMetrics.prefixSpacing) {
                        prefix
                        value
                    }
                }
                value
                value.truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            FieldChevron()
        }
        .padding(.horizontal, FieldMetrics.padding)
        .frame(maxWidth: .infinity, minHeight: FieldMetrics.height, alignment: .leading)
        .contentShape(.rect)
    }

    @ViewBuilder
    private var control: some View {
        switch source {
        case .picker(let selection):
            Menu {
                Picker(selection: selection) { content } label: { title }
                    .pickerStyle(.inline)
                    .labelsHidden()
            } label: {
                label(PickerValueLabel(selection: selection.wrappedValue, content: content))
            }
            .fieldMenuStyle()
            .accessibilityLabel(title)
        case .menu(let value):
            Menu { content } label: { label(value) }
                .fieldMenuStyle()
                .accessibilityLabel(title)
                .accessibilityValue(value)
        }
    }
}

/// The title of a picker's chosen option, read from the tagged views the caller built: the menu
/// shows every option; the field shows the one whose tag is the selection.
private struct PickerValueLabel<SelectionValue: Hashable, Content: View>: View {
    let selection: SelectionValue
    let content: Content

    var body: some View {
        Group(subviews: content) { subviews in
            ForEach(subviews) { subview in
                if subview.containerValues.tag(for: SelectionValue.self) == selection {
                    subview
                        .labelStyle(FieldValueLabelStyle())
                }
            }
        }
    }
}

extension DropdownField where SelectionValue == Never {
    /// A menu field showing `value`, whose menu holds the actions `content` builds.
    public init(
        _ title: LocalizedStringKey, prefix: FieldPrefix? = nil, value: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .menu(Text(value))
        self.content = content()
    }

    /// A menu field with a title and value shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol, Value: StringProtocol>(
        _ title: Title, prefix: FieldPrefix? = nil, value: Value, @ViewBuilder content: () -> Content
    ) {
        self.title = Text(title)
        self.prefix = prefix
        self.source = .menu(Text(value))
        self.content = content()
    }
}

/// The small chevron at a dropdown's trailing end: the chevron glyph, primary.
struct FieldChevron: View {
    var body: some View {
        Image(systemName: "chevron.down")
            .chevronGlyph()
            .foregroundStyle(FieldColors.glyph(.action))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// An option's label as a field shows it: the first line of its title, without its icon or the
/// subtitle a menu shows under it.
private struct FieldValueLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        Group(subviews: configuration.title) { subviews in
            subviews.first
        }
    }
}

extension View {
    /// A menu drawn entirely by its label, so a field's own look shows instead of a pop-up button.
    func fieldMenuStyle() -> some View {
        menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
    }
}
