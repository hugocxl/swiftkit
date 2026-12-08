import SwiftUI

/// A media item's 16:9 thumbnail: a field's corner and the picture edge every picture tile
/// has, so dark and light pictures both keep their shape; the field's fill until there's an image.
public struct Thumbnail<Content: View>: View {
    private let width: CGFloat
    private let content: Content
    @Environment(\.colorScheme) private var colorScheme

    /// A thumbnail `width` points wide drawing `content` filled into its frame.
    public init(width: CGFloat = SidebarMetrics.thumbnailWidth, @ViewBuilder content: () -> Content) {
        self.width = width
        self.content = content()
    }

    public var body: some View {
        let height = width / SidebarMetrics.thumbnailAspectRatio
        Rectangle()
            .fill(FieldColors.fill(.rest, colorScheme: colorScheme))
            .overlay { content }
            .frame(width: width, height: height)
            .pictureTile(isSelected: false, cornerRadius: Radius.forHeight(height))
            .accessibilityHidden(true)
    }
}

extension Thumbnail where Content == EmptyView {
    /// The placeholder: a thumbnail still loading or with no picture.
    public init(width: CGFloat = SidebarMetrics.thumbnailWidth) {
        self.init(width: width) { EmptyView() }
    }
}

extension Thumbnail where Content == ThumbnailImage {
    /// An image filled into the thumbnail, or the placeholder while it is nil.
    public init(image: Image?, width: CGFloat = SidebarMetrics.thumbnailWidth) {
        self.init(width: width) { ThumbnailImage(image: image) }
    }

    /// A symbol on the field's fill, for media without a picture (audio).
    public init(systemImage: String, width: CGFloat = SidebarMetrics.thumbnailWidth) {
        self.init(width: width) { ThumbnailImage(systemImage: systemImage) }
    }
}

/// What a `Thumbnail` built from an image or a symbol draws; usable on its own inside a custom
/// thumbnail's content.
public struct ThumbnailImage: View {
    private let image: Image?
    private let systemImage: String?

    /// An image filled into its frame; nothing (the thumbnail's placeholder shows) while nil.
    public init(image: Image?) {
        self.image = image
        self.systemImage = nil
    }

    /// A symbol in the quiet glyph color, on the thumbnail's field fill.
    public init(systemImage: String) {
        self.image = nil
        self.systemImage = systemImage
    }

    public var body: some View {
        if let image {
            image.resizable().scaledToFill()
        } else if let systemImage {
            Image(systemName: systemImage)
                .controlGlyph()
                .foregroundStyle(FieldColors.glyph(.quiet))
        }
    }
}

/// Where a media item's background work stands.
public enum MediaStatus: Sendable, Hashable {
    /// Nothing to show.
    case none
    /// Being analyzed or imported: a bar on the thumbnail's bottom edge. `progress` is 0...1, or
    /// nil when unknown (the bar sweeps); `label` is its tooltip and VoiceOver label.
    case working(progress: Double?, label: LocalizedStringResource = "Analyzing…")
    /// The work failed; `message` replaces the subtitle line, after a warning symbol.
    case failed(String)

    public static func == (lhs: MediaStatus, rhs: MediaStatus) -> Bool {
        switch (lhs, rhs) {
        case (.none, .none): true
        case let (.working(lhsProgress, lhsLabel), .working(rhsProgress, rhsLabel)):
            lhsProgress == rhsProgress && lhsLabel.key == rhsLabel.key
        case let (.failed(lhsMessage), .failed(rhsMessage)): lhsMessage == rhsMessage
        default: false
        }
    }

    public func hash(into hasher: inout Hasher) {
        switch self {
        case .none:
            hasher.combine(0)
        case let .working(progress, label):
            hasher.combine(1)
            hasher.combine(progress)
            hasher.combine(label.key)
        case let .failed(message):
            hasher.combine(2)
            hasher.combine(message)
        }
    }
}

/// A media item in a sidebar: thumbnail, name (truncated in the middle, so file numbers stay),
/// and a caption line with the kind's symbol, kind and duration, all secondary: the picture is
/// the row's color. Always two lines: background
/// work draws on the thumbnail, a failure takes the caption line's place.
public struct MediaRow<Leading: View>: View {
    private let title: Text
    private let subtitle: Text
    private let detail: Text?
    private let systemImage: String?
    private let status: MediaStatus
    private let highlightsOnHover: Bool
    private let thumbnail: Leading

    @State private var isHovered = false

    /// A row for `title`, with `subtitle` ("Video") after `systemImage` (the kind's symbol),
    /// `detail` ("2:14") after it, and `thumbnail` leading.
    /// `highlightsOnHover` draws the kit's hover highlight, for rows outside a selectable list.
    public init(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        detail: LocalizedStringKey? = nil,
        systemImage: String? = nil,
        status: MediaStatus = .none,
        highlightsOnHover: Bool = false,
        @ViewBuilder thumbnail: () -> Leading
    ) {
        self.init(
            title: Text(title), subtitle: Text(subtitle), detail: detail.map { Text($0) }, systemImage: systemImage,
            status: status, highlightsOnHover: highlightsOnHover, thumbnail: thumbnail()
        )
    }

    /// A row for a file named by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: String,
        detail: String? = nil,
        systemImage: String? = nil,
        status: MediaStatus = .none,
        highlightsOnHover: Bool = false,
        @ViewBuilder thumbnail: () -> Leading
    ) {
        self.init(
            title: Text(title), subtitle: Text(subtitle), detail: detail.map { Text($0) }, systemImage: systemImage,
            status: status, highlightsOnHover: highlightsOnHover, thumbnail: thumbnail()
        )
    }

    private init(
        title: Text, subtitle: Text, detail: Text?, systemImage: String?,
        status: MediaStatus, highlightsOnHover: Bool, thumbnail: Leading
    ) {
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.systemImage = systemImage
        self.status = status
        self.highlightsOnHover = highlightsOnHover
        self.thumbnail = thumbnail
    }

    public var body: some View {
        HStack(spacing: SidebarMetrics.rowSpacing) {
            thumbnail
                .overlay(alignment: .bottom) { progress }
            VStack(alignment: .leading, spacing: SidebarMetrics.lineSpacing) {
                KitText(title, role: .body)
                    .lineLimit(1)
                    .truncationMode(.middle)
                captionLine
                    .textRole(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        }
        .padding(.vertical, SidebarMetrics.rowPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
        .hoverHighlight(highlightsOnHover && isHovered)
        .onPointerHover { hovering in
            guard highlightsOnHover else { return }
            withAnimation(.interface) { isHovered = hovering }
        }
        .help(title)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var captionLine: some View {
        HStack(spacing: Spacing.xSmall) {
            if case let .failed(message) = status {
                Image(systemName: "exclamationmark.triangle.fill")
                    .symbolRenderingMode(.multicolor)
                KitText(message, role: .caption)
            } else {
                if let systemImage {
                    Image(systemName: systemImage)
                        .accessibilityHidden(true)
                }
                // One text, so the kind and duration keep their order in any layout direction.
                if let detail {
                    KitText(Text("\(subtitle) · \(detail)"), role: .caption).monospacedDigit()
                } else {
                    KitText(subtitle, role: .caption)
                }
            }
        }
    }

    @ViewBuilder
    private var progress: some View {
        if case let .working(value, label) = status {
            Group {
                if let value {
                    ProgressBar(title: Text(label), value: value, tint: nil, height: SidebarMetrics.thumbnailProgressHeight)
                } else {
                    IndeterminateProgressBar(title: Text(label), height: SidebarMetrics.thumbnailProgressHeight)
                }
            }
            .padding(SidebarMetrics.thumbnailProgressInset)
            .help(Text(label))
        }
    }
}

extension MediaRow where Leading == Thumbnail<EmptyView> {
    /// A row with a placeholder thumbnail.
    public init(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        detail: LocalizedStringKey? = nil,
        systemImage: String? = nil,
        status: MediaStatus = .none
    ) {
        self.init(title, subtitle: subtitle, detail: detail, systemImage: systemImage, status: status) {
            Thumbnail()
        }
    }

    /// A row with a placeholder thumbnail, named by runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        subtitle: String,
        detail: String? = nil,
        systemImage: String? = nil,
        status: MediaStatus = .none
    ) {
        self.init(title, subtitle: subtitle, detail: detail, systemImage: systemImage, status: status) {
            Thumbnail()
        }
    }
}
