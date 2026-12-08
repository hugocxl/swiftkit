import SwiftUI

/// A small round status mark: filled for a state, dashed for "not started".
public struct StatusDot: View {
    /// How the dot is drawn.
    public enum Style: Sendable, Hashable {
        /// A solid dot in the color.
        case filled
        /// A dashed ring: nothing has happened yet.
        case dashed

        /// The SF Symbol that draws the same mark inside text (a badge).
        var symbol: String {
            switch self {
            case .filled: "circlebadge.fill"
            case .dashed: "circle.dashed"
            }
        }
    }

    private let title: Text?
    private let tint: Color?
    private let style: Style
    private let size: CGFloat

    /// A dot in `tint` (nil follows the environment's `.tint`). `title` ("On track") is its
    /// meaning: read by VoiceOver and shown as a tooltip. Without one the dot is hidden from
    /// VoiceOver, so give it a title unless its meaning is written next to it.
    public init(_ title: LocalizedStringKey? = nil, tint: Color? = nil, style: Style = .filled, size: CGFloat = IndicatorMetrics.statusDot) {
        self.init(title: title.map { Text($0) }, tint: tint, style: style, size: size)
    }

    /// A dot whose meaning is a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, tint: Color? = nil, style: Style = .filled, size: CGFloat = IndicatorMetrics.statusDot) {
        self.init(title: Text(title), tint: tint, style: style, size: size)
    }

    private init(title: Text?, tint: Color?, style: Style, size: CGFloat) {
        self.title = title
        self.tint = tint
        self.style = style
        self.size = size
    }

    public var body: some View {
        let dot = Group {
            switch style {
            case .filled:
                Circle().fill(tint.resolvedStyle)
            case .dashed:
                // Drawn a little larger than the filled dot, in the same layout box: at 6 pt
                // the dashes blur into a ring.
                let outset = size + IndicatorMetrics.dashedStatusDotOutset
                Circle()
                    .strokeBorder(tint.resolvedStyle, style: StrokeStyle(lineWidth: Stroke.hairline, dash: IndicatorMetrics.statusDotDash))
                    .frame(width: outset, height: outset)
            }
        }
        .frame(width: size, height: size)
        if let title {
            dot
                .accessibilityElement()
                .accessibilityLabel(title)
                .help(title)
        } else {
            dot.accessibilityHidden(true)
        }
    }
}

/// How a chip draws: neutral unless it carries a state's color.
enum ChipAppearance: Equatable {
    /// The field's grey and secondary text: a fact (a date, a time, a tag).
    case neutral
    /// The tint's ink on its wash: a state (overdue, behind, done).
    case state(Color)

    init(tint: Color?) {
        self = tint.map(ChipAppearance.state) ?? .neutral
    }

    var foreground: AnyShapeStyle {
        switch self {
        case .neutral: AnyShapeStyle(.secondary)
        case let .state(tint): AnyShapeStyle(tint.ink)
        }
    }

    /// Neutral: a field's resting fill, a step lighter than a field button's, so a tag never
    /// reads as something to press. A state: its wash.
    func fill(_ colorScheme: ColorScheme) -> AnyShapeStyle {
        switch self {
        case .neutral: FieldColors.fill(.rest, colorScheme: colorScheme)
        case let .state(tint): FieldColors.onWash(tint)
        }
    }
}

/// The one tag: a short fact or a state in words, trailing a row or in a header, as "Fri",
/// "9:30" or "Behind". A small rounded mark in the caption size with an optional glyph.
///
/// Neutral by default (the field's grey, secondary text), so a column of facts stays calm. A
/// `tint` is a state's color and only for a state (overdue, behind, done): its text in the
/// tint's ink on the tint's wash. Unlike other components, nil doesn't follow the environment's
/// tint: an item's own color belongs on its checkbox or bar, not on its tags.
///
///     Chip("Fri")
///     Chip("Mon", systemImage: "arrow.uturn.forward", tint: .red)
public struct Chip: View {
    private let title: Text
    private let systemImage: String?
    private let appearance: ChipAppearance
    @Environment(\.colorScheme) private var colorScheme

    /// A chip reading `title`, after `systemImage` when given; `tint` is a state's color.
    public init(_ title: LocalizedStringKey, systemImage: String? = nil, tint: Color? = nil) {
        self.init(title: Text(title), systemImage: systemImage, tint: tint)
    }

    /// A chip reading a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, systemImage: String? = nil, tint: Color? = nil) {
        self.init(title: Text(title), systemImage: systemImage, tint: tint)
    }

    private init(title: Text, systemImage: String?, tint: Color?) {
        self.title = title
        self.systemImage = systemImage
        self.appearance = ChipAppearance(tint: tint)
    }

    public var body: some View {
        HStack(spacing: IndicatorMetrics.chipGlyphSpacing) {
            if let systemImage {
                Image(systemName: systemImage)
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
            KitText(title, role: .caption)
                .monospacedDigit()
        }
        .textRole(.caption)
        .lineLimit(1)
        .truncationMode(.tail)
        .foregroundStyle(appearance.foreground)
        .padding(.horizontal, IndicatorMetrics.chipPadding)
        // Laid out as tall as its text, drawn 20 pt tall: a chip trailing a row never makes the
        // row taller than its neighbours.
        .background {
            RoundedRectangle(cornerRadius: IndicatorMetrics.chipRadius, style: .continuous)
                .fill(appearance.fill(colorScheme))
                .frame(minHeight: IndicatorMetrics.chipHeight)
        }
        .fixedSize()
    }
}
