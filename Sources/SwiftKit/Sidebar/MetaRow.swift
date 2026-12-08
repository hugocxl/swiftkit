import SwiftUI

/// A labelled row with quiet trailing metadata in a `List`: a timeline element and its timecode,
/// a recent project with its location and date.
///
/// On one line the metadata is the row's badge, so it ends where badges, percents and the
/// section header's count end and takes the list's badge style: a row's facts are badges. With
/// a subtitle the row takes two lines and the title takes the full width: the metadata ends the
/// second line instead, after the subtitle (truncated in the middle, for paths), on the same
/// edge, in the same quiet caption. A title or subtitle cut short shows whole in help.
public struct MetaRow: View {
    private let title: Text
    private let subtitle: Text?
    private let detail: Text?
    private let systemImage: String

    /// A row for `title` with `systemImage`, an optional `subtitle` under it and `detail`
    /// ("1.5× · 0:06") trailing.
    public init(_ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil, detail: LocalizedStringKey? = nil, systemImage: String) {
        self.init(title: Text(title), subtitle: subtitle.map { Text($0) }, detail: detail.map { Text($0) }, systemImage: systemImage)
    }

    /// A row named by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, subtitle: String? = nil, detail: String? = nil, systemImage: String) {
        self.init(title: Text(title), subtitle: subtitle.map { Text($0) }, detail: detail.map { Text($0) }, systemImage: systemImage)
    }

    private init(title: Text, subtitle: Text?, detail: Text?, systemImage: String) {
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.systemImage = systemImage
    }

    public var body: some View {
        if let detail, subtitle == nil {
            // No font of its own: the list draws it in its badge style, as every other badge.
            row.badge(detail.monospacedDigit())
        } else {
            row
        }
    }

    @ViewBuilder
    private var row: some View {
        if let subtitle {
            Label {
                VStack(alignment: .leading, spacing: SidebarMetrics.lineSpacing) {
                    KitText(title, role: .body).lineLimit(1).truncationMode(.tail).helpWhenTruncated(title)
                    HStack(spacing: Spacing.xSmall) {
                        KitText(subtitle, role: .caption)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .helpWhenTruncated(subtitle)
                        if let detail {
                            Spacer(minLength: Spacing.xSmall)
                            // The badge's figure, on the second line so the title keeps the width.
                            KitText(detail, role: .caption)
                                .monospacedDigit()
                                .lineLimit(1)
                                .fixedSize()
                                .padding(.trailing, SidebarMetrics.badgeTrailingInset)
                        }
                    }
                    .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: systemImage)
            }
            .padding(.vertical, SidebarMetrics.rowPadding)
        } else {
            label
        }
    }

    private var label: some View {
        Label {
            KitText(title, role: .body).lineLimit(1).truncationMode(.tail).helpWhenTruncated(title)
        } icon: {
            Image(systemName: systemImage)
        }
        .sidebarRowHeight()
    }
}
