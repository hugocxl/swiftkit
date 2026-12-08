import SwiftUI

/// A `List(.sidebar)` section's header: its title in the list's own header style, then an
/// optional count or detail ("5 of 13"), then one accessory: a ``SectionAddButton`` or
/// ``SectionAddMenu``, the inspector's quiet "+". Its count ends where the rows' badges end, and
/// the "+" glyph ends there too.
///
/// Only inside a sidebar list. Everywhere else (a column of sections, an inspector, a popover)
/// the one section header is ``InspectorSection``'s: `InspectorSection("Habits", detail: "1 of 3",
/// onAdd: add) { … }`.
public struct SidebarSectionHeader<Accessory: View>: View {
    private let title: Text
    private let count: Int?
    private let detail: Text?
    private let accessory: Accessory

    /// A header titled `title`, with `count` items or a `detail`, and `accessory` at the end.
    public init(
        _ title: LocalizedStringKey,
        count: Int? = nil,
        detail: LocalizedStringKey? = nil,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.init(title: Text(title), count: count, detail: detail.map { Text($0) }, accessory: accessory())
    }

    /// A header titled by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        count: Int? = nil,
        detail: String? = nil,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.init(title: Text(title), count: count, detail: detail.map { Text($0) }, accessory: accessory())
    }

    init(title: Text, count: Int?, detail: Text?, accessory: Accessory) {
        self.title = title
        self.count = count
        self.detail = detail
        self.accessory = accessory
    }

    public var body: some View {
        // The list's own header color; the size comes from the text styles.
        HStack(alignment: .center, spacing: Spacing.small) {
            KitText(title, role: .body)
                .lineLimit(1)
                .truncationMode(.tail)
                .helpWhenTruncated(title)
                .layoutPriority(1)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Spacing.xSmall)
            Group {
                if let count {
                    KitText(Text(count, format: .number), role: .body)
                }
                if let detail {
                    KitText(detail, role: .body)
                }
            }
            .monospacedDigit()
            // As quiet as the title: the sidebar draws its header titles in a tertiary grey.
            .foregroundStyle(.tertiary)
            .lineLimit(1)
            .fixedSize()
            .contentTransition(.numericText())
            if Accessory.self != EmptyView.self {
                accessory
                    .labelStyle(.iconOnly)
                    .fixedSize()
                    .padding(.trailing, -accessoryOutset)
            }
        }
        .padding(.trailing, SidebarMetrics.sidebarHeaderTrailingInset)
    }

    /// Where the list leaves room past the badges, the "+" glyph reaches into it.
    private var accessoryOutset: CGFloat {
        SidebarMetrics.sidebarHeaderTrailingInset > 0 ? SidebarMetrics.headerAccessoryOutset : 0
    }
}

extension SidebarSectionHeader where Accessory == EmptyView {
    /// A header with a title and an optional count or detail.
    public init(_ title: LocalizedStringKey, count: Int? = nil, detail: LocalizedStringKey? = nil) {
        self.init(title, count: count, detail: detail) { EmptyView() }
    }

    /// A header titled by runtime strings, with an optional count or detail.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, count: Int? = nil, detail: String? = nil) {
        self.init(title, count: count, detail: detail) { EmptyView() }
    }
}

/// The add button at the end of a sidebar section header: the inspector's quiet "+" (secondary
/// until a pointer lifts it), saying what it adds in its help.
public struct SectionAddButton: View {
    private let title: Text
    private let action: () -> Void

    /// A plus button labelled `title` ("New Project") for VoiceOver and its tooltip.
    public init(_ title: LocalizedStringKey, action: @escaping () -> Void) {
        self.init(title: Text(title), action: action)
    }

    /// A plus button labelled by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, action: @escaping () -> Void) {
        self.init(title: Text(title), action: action)
    }

    private init(title: Text, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        IconButton(title: title, systemImage: "plus", emphasis: .quiet, action: action)
    }
}

/// The menu at the end of a section header: a plus that offers what can be added, drawn as the
/// same bare icon button as ``SectionAddButton``.
public struct SectionAddMenu<Content: View>: View {
    private let title: Text
    private let content: Content

    /// A plus menu labelled `title` ("Log a Value") holding `content`'s buttons.
    public init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.init(title: Text(title), content: content())
    }

    /// A plus menu labelled by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, @ViewBuilder content: () -> Content) {
        self.init(title: Text(title), content: content())
    }

    private init(title: Text, content: Content) {
        self.title = title
        self.content = content
    }

    public var body: some View {
        Menu {
            content
        } label: {
            Label { title } icon: { Image(systemName: "plus") }
                .labelStyle(.iconOnly)
        }
        .menuStyle(.button)
        .buttonStyle(IconButtonStyle(emphasis: .quiet))
        .menuIndicator(.hidden)
        .fixedSize()
        .help(title)
        .accessibilityLabel(title)
    }
}
