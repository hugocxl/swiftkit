import SwiftUI

/// A navigation row for a `List(.sidebar)`: a `Label` with a tinted symbol and trailing
/// accessories. Being a `Label`, `.badge(_:)` on it draws the system's badge.
///
/// A project's or goal's progress is the row's badge too ("62%"), so percents, counts and
/// MetaRow figures all end at the badge edge in the badge's style, under the section header's
/// count. A status dot joins the percent only while the item needs attention (behind, at risk):
/// a column of green dots says nothing, and the item's own color is already its symbol's.
public struct SidebarRow<Trailing: View>: View {
    private let title: Text
    private let systemImage: String
    private let tint: Color?
    private let isDone: Bool
    private let badge: Text?
    private let statusLabel: Text?
    private let trailing: Trailing

    /// A row titled `title` with `systemImage` in `tint` (nil keeps the sidebar's own icon
    /// color), then `trailing` at the end. Done rows dim, as finished projects and goals do.
    public init(
        _ title: LocalizedStringKey,
        systemImage: String,
        tint: Color? = nil,
        isDone: Bool = false,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(title: Text(title), systemImage: systemImage, tint: tint, isDone: isDone, badge: nil, statusLabel: nil, trailing: trailing())
    }

    /// A row titled by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String,
        tint: Color? = nil,
        isDone: Bool = false,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(title: Text(title), systemImage: systemImage, tint: tint, isDone: isDone, badge: nil, statusLabel: nil, trailing: trailing())
    }

    fileprivate init(
        title: Text, systemImage: String, tint: Color?, isDone: Bool,
        badge: Text?, statusLabel: Text?, trailing: Trailing
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
        self.isDone = isDone
        self.badge = badge
        self.statusLabel = statusLabel
        self.trailing = trailing
    }

    public var body: some View {
        Group {
            if let badge {
                label.badge(badge)
            } else {
                label
            }
        }
        .opacity(isDone ? SidebarMetrics.completedOpacity : 1)
        .modifier(StatusDescription(label: statusLabel))
        .sidebarRowHeight()
    }

    @ViewBuilder
    private var label: some View {
        if Trailing.self == EmptyView.self {
            // A plain label, so the list lays out a badge exactly as on its own rows.
            Label {
                KitText(title, role: .body).lineLimit(1).truncationMode(.tail).helpWhenTruncated(title)
            } icon: {
                icon
            }
        } else {
            Label {
                HStack(spacing: SidebarMetrics.accessorySpacing) {
                    // The title takes the width first; the accessories keep their own size.
                    KitText(title, role: .body).lineLimit(1).truncationMode(.tail).helpWhenTruncated(title)
                        .layoutPriority(1)
                    Spacer(minLength: Spacing.xSmall)
                    trailing.fixedSize()
                }
            } icon: {
                icon
            }
        }
    }

    @ViewBuilder
    private var icon: some View {
        if let tint {
            Image(systemName: systemImage).foregroundStyle(tint)
        } else {
            Image(systemName: systemImage)
        }
    }
}

/// The status in words, for the tooltip and VoiceOver: the dot's color is never the only signal.
private struct StatusDescription: ViewModifier {
    let label: Text?

    func body(content: Content) -> some View {
        if let label {
            content
                .help(label)
                .accessibilityValue(label)
        } else {
            content
        }
    }
}

extension SidebarRow where Trailing == EmptyView {
    /// A row with nothing trailing; add `.badge(_:)` for a count, as Today does.
    public init(_ title: LocalizedStringKey, systemImage: String, tint: Color? = nil, isDone: Bool = false) {
        self.init(title, systemImage: systemImage, tint: tint, isDone: isDone) { EmptyView() }
    }

    /// A row titled by a runtime string, with nothing trailing.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, systemImage: String, tint: Color? = nil, isDone: Bool = false) {
        self.init(title, systemImage: systemImage, tint: tint, isDone: isDone) { EmptyView() }
    }

    /// A project's or goal's row: its progress as the row's badge ("62%"), after a status dot
    /// in `statusTint` when the item is off track (nil otherwise). `statusLabel` ("Behind") says
    /// the status in words, for the tooltip and VoiceOver; give one whenever there's a
    /// `statusTint`.
    public init(
        _ title: LocalizedStringKey,
        systemImage: String,
        tint: Color? = nil,
        progress: Double?,
        statusTint: Color? = nil,
        statusLabel: LocalizedStringKey? = nil,
        statusStyle: StatusDot.Style = .filled,
        isDone: Bool = false
    ) {
        self.init(
            title: Text(title), systemImage: systemImage, tint: tint, isDone: isDone,
            badge: SidebarRowBadge.text(progress: progress, statusTint: statusTint, statusStyle: statusStyle),
            statusLabel: statusLabel.map { Text($0) }, trailing: EmptyView()
        )
    }

    /// A project's or goal's row titled by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String,
        tint: Color? = nil,
        progress: Double?,
        statusTint: Color? = nil,
        statusLabel: String? = nil,
        statusStyle: StatusDot.Style = .filled,
        isDone: Bool = false
    ) {
        self.init(
            title: Text(title), systemImage: systemImage, tint: tint, isDone: isDone,
            badge: SidebarRowBadge.text(progress: progress, statusTint: statusTint, statusStyle: statusStyle),
            statusLabel: statusLabel.map { Text($0) }, trailing: EmptyView()
        )
    }
}

enum SidebarRowBadge {
    /// "● 62%": the status as a tinted circle glyph (the StatusDot's shape) then the percent, in
    /// the list's own badge style, so it reads as a count's badge does. Nil when there's neither.
    static func text(progress: Double?, statusTint: Color?, statusStyle: StatusDot.Style) -> Text? {
        let dot = statusTint.map { tint in
            Text(Image(systemName: statusStyle.symbol)).foregroundStyle(tint)
        }
        let percent = progress.map { Text(ProgressValue.percent($0)).monospacedDigit() }
        switch (dot, percent) {
        case let (dot?, percent?): return Text("\(dot) \(percent)")
        case let (dot?, nil): return dot
        case let (nil, percent?): return percent
        case (nil, nil): return nil
        }
    }
}

extension View {
    /// Sizes a custom single-line `List(.sidebar)` row on the control grid: the row, and the
    /// system's selection behind it, is ``SidebarMetrics/rowHeight`` (a field's 28 pt) tall. Every
    /// kit row does this already; apply it to an app's own row (a plain `Label`). Inside an
    /// ``InspectorSection``, where rows stand a field row's gap apart, a row is the field height
    /// less that gap, so a list of rows keeps the same 28 pt pitch there.
    public func sidebarRowHeight() -> some View {
        modifier(SidebarRowHeight())
    }
}

/// A row's content height that puts single-line rows 28 pt apart: in a sidebar list, the list
/// adds its own vertical insets around the content; in an inspector section, the row gap.
private struct SidebarRowHeight: ViewModifier {
    @Environment(\.isInInspectorSection) private var isInInspectorSection

    func body(content: Content) -> some View {
        content.frame(
            minHeight: isInInspectorSection ? FieldMetrics.height - FieldMetrics.rowGap : SidebarMetrics.rowContentHeight)
    }
}

/// A row's height when it is one line: a list row's height; two lines grow past it.
struct SingleLineRowHeight: ViewModifier {
    let isSingleLine: Bool

    func body(content: Content) -> some View {
        if isSingleLine {
            content.sidebarRowHeight()
        } else {
            content
        }
    }
}
