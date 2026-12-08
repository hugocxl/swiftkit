import SwiftUI

/// An item to check off: the checkbox in the item's color (its one mark of color), the title on
/// one line (struck through and secondary once done), an optional subtitle, and trailing
/// accessories (a time, a ``Chip``, a repeat glyph) in the caption style, secondary. Tasks,
/// to-dos and habits in a `List(.sidebar)` or an `InspectorSection`; nothing sits between the
/// checkbox and the title, so every title starts at one x. An item's kind, if it needs one, is a
/// trailing glyph.
///
/// A counted row ("3 of 8 glasses") fills its checkbox's ring and shows "3/8" first among its
/// trailing accessories.
public struct CheckRow<Trailing: View>: View {
    private let title: Text
    private let subtitle: Text?
    private let tint: Color?
    private let mark: Checkbox.Mark
    private let action: () -> Void
    private let onDecrement: (() -> Void)?
    private let trailing: Trailing

    /// A row checked off by its checkbox; `action` flips `isDone`. `tint` is the item's color
    /// (nil follows the environment's `.tint`).
    public init(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        tint: Color? = nil,
        isDone: Bool,
        action: @escaping () -> Void,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(title), subtitle: subtitle.map { Text($0) }, tint: tint,
            mark: .toggle(isDone: isDone), action: action, onDecrement: nil, trailing: trailing()
        )
    }

    /// A row titled by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: String? = nil,
        tint: Color? = nil,
        isDone: Bool,
        action: @escaping () -> Void,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(title), subtitle: subtitle.map { Text($0) }, tint: tint,
            mark: .toggle(isDone: isDone), action: action, onDecrement: nil, trailing: trailing()
        )
    }

    /// A row counted several times a day: `count` of `target`. `action` adds one; `onDecrement`
    /// removes one from the checkbox's context menu and VoiceOver's adjust gesture.
    public init(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        tint: Color? = nil,
        count: Int,
        of target: Int,
        action: @escaping () -> Void,
        onDecrement: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(title), subtitle: subtitle.map { Text($0) }, tint: tint,
            mark: .count(count, target: target), action: action, onDecrement: onDecrement, trailing: trailing()
        )
    }

    /// A counted row titled by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: String? = nil,
        tint: Color? = nil,
        count: Int,
        of target: Int,
        action: @escaping () -> Void,
        onDecrement: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            title: Text(title), subtitle: subtitle.map { Text($0) }, tint: tint,
            mark: .count(count, target: target), action: action, onDecrement: onDecrement, trailing: trailing()
        )
    }

    private init(
        title: Text, subtitle: Text?, tint: Color?,
        mark: Checkbox.Mark, action: @escaping () -> Void, onDecrement: (() -> Void)?, trailing: Trailing
    ) {
        self.title = title
        self.subtitle = subtitle
        self.tint = tint
        self.mark = mark
        self.action = action
        self.onDecrement = onDecrement
        self.trailing = trailing
    }

    public var body: some View {
        HStack(spacing: SidebarMetrics.rowSpacing) {
            Checkbox(label: checkboxLabel, tint: tint, mark: mark, action: action, onDecrement: onDecrement)
            VStack(alignment: .leading, spacing: SidebarMetrics.lineSpacing) {
                KitText(title, role: .body)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .strikethrough(mark.isDone)
                    .foregroundStyle(mark.isDone ? .secondary : .primary)
                    .helpWhenTruncated(title)
                if let subtitle {
                    KitText(subtitle, role: .caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            // The checkbox reads the title and subtitle; the trailing accessories stay their own.
            .accessibilityHidden(true)
            Spacer(minLength: Spacing.xSmall)
            HStack(spacing: SidebarMetrics.accessorySpacing) {
                if case let .count(count, target) = mark {
                    Text("\(count, format: .number)/\(target, format: .number)")
                        .contentTransition(.numericText())
                        .accessibilityHidden(true)
                }
                trailing
            }
            .textRole(.caption)
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .lineLimit(1)
            // The title truncates first: a time or a tag says more than the title's last word.
            .fixedSize()
            .layoutPriority(1)
        }
        .padding(.vertical, subtitle == nil ? 0 : SidebarMetrics.rowPadding)
        .modifier(SingleLineRowHeight(isSingleLine: subtitle == nil))
    }

    private var checkboxLabel: Text {
        if let subtitle { Text("\(title), \(subtitle)") } else { title }
    }
}

extension CheckRow where Trailing == EmptyView {
    /// A row with no accessories, checked off by its checkbox.
    public init(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        tint: Color? = nil,
        isDone: Bool,
        action: @escaping () -> Void
    ) {
        self.init(title, subtitle: subtitle, tint: tint, isDone: isDone, action: action) { EmptyView() }
    }

    /// A row with no accessories, titled by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: String? = nil,
        tint: Color? = nil,
        isDone: Bool,
        action: @escaping () -> Void
    ) {
        self.init(title, subtitle: subtitle, tint: tint, isDone: isDone, action: action) { EmptyView() }
    }

    /// A counted row with no accessories.
    public init(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        tint: Color? = nil,
        count: Int,
        of target: Int,
        action: @escaping () -> Void,
        onDecrement: (() -> Void)? = nil
    ) {
        self.init(
            title, subtitle: subtitle, tint: tint,
            count: count, of: target, action: action, onDecrement: onDecrement
        ) { EmptyView() }
    }

    /// A counted row with no accessories, titled by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: String? = nil,
        tint: Color? = nil,
        count: Int,
        of target: Int,
        action: @escaping () -> Void,
        onDecrement: (() -> Void)? = nil
    ) {
        self.init(
            title, subtitle: subtitle, tint: tint,
            count: count, of: target, action: action, onDecrement: onDecrement
        ) { EmptyView() }
    }
}
