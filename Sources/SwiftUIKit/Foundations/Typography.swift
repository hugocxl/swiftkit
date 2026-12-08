import SwiftUI

/// The library's five text styles. Every piece of text in a component uses one of them, so sizes
/// and weights stay consistent across columns and apps.
///
/// Three sizes. `heading`, `body` and `label` share the body size and differ only in weight and
/// color, so a column reads as one size of text with titles and labels told apart by weight and
/// color; `title` is the one larger size and `caption` the one smaller.
///
/// Two weights only: regular and semibold. Nothing is heavier than semibold. Figures use any
/// style plus `.monospacedDigit()`, which changes digit widths, not size or weight.
///
/// Each style is a system text style, so Dynamic Type and the platform's own sizes apply.
public enum TextRole: CaseIterable, Sendable, Hashable {
    /// Column and page titles, and key figures. `.title3`, semibold.
    case title
    /// Section and card titles. Body size, semibold, primary.
    case heading
    /// Row titles, values and controls. Body size, regular, primary.
    case body
    /// Row labels, second lines and footers. Body size, regular, secondary.
    case label
    /// Metadata, chips, pills and small counts. `.subheadline` size, regular.
    case caption

    /// The font for this style.
    public var font: Font {
        switch self {
        case .title: .title3.weight(.semibold)
        case .heading: .body.weight(.semibold)
        case .body: .body
        case .label: .body
        case .caption: .subheadline
        }
    }

    /// Whether the style draws in the secondary color. Only `label` does; the others inherit
    /// the surrounding color, so a caller can still dim a body or caption with `.secondary`.
    public var isSecondary: Bool { self == .label }

    /// The system text style it scales with.
    public var textStyle: Font.TextStyle {
        switch self {
        case .title: .title3
        case .heading, .body, .label: .body
        case .caption: .subheadline
        }
    }

    /// The weight it is drawn at: regular or semibold, never heavier.
    public var weight: Font.Weight {
        switch self {
        case .title, .heading: .semibold
        case .body, .label, .caption: .regular
        }
    }
}

extension View {
    /// Sets text inside this view (a `Text`, `Label`, or a whole row) to one of the library's
    /// text styles.
    public func textRole(_ role: TextRole) -> some View {
        modifier(TextRoleModifier(role: role))
    }
}

extension Text {
    /// A `Text` in one of the library's text styles, still a `Text`, so styled pieces can be
    /// joined into one line (`Text("\(value)\(detail)")`).
    public func textRole(_ role: TextRole) -> Text {
        let styled = font(role.font)
        return role.isSecondary ? styled.foregroundStyle(.secondary) : styled
    }
}

/// Text in one of the library's five styles.
///
///     KitText("Project", role: .heading)
///     KitText(clip.name, role: .body)
///         .foregroundStyle(.secondary)
public struct KitText: View {
    private let text: Text
    private let role: TextRole

    /// Localized text in a style.
    public init(_ key: LocalizedStringKey, role: TextRole = .body) {
        self.text = Text(key)
        self.role = role
    }

    /// Runtime text (a name, a value) in a style, shown as given.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ string: S, role: TextRole = .body) {
        self.text = Text(string)
        self.role = role
    }

    /// A localized resource in a style.
    @_disfavoredOverload
    public init(_ resource: LocalizedStringResource, role: TextRole = .body) {
        self.text = Text(resource)
        self.role = role
    }

    /// Any `Text`, such as a formatted value, in a style.
    public init(_ text: Text, role: TextRole = .body) {
        self.text = text
        self.role = role
    }

    public var body: some View {
        text.textRole(role)
    }
}

private struct TextRoleModifier: ViewModifier {
    let role: TextRole

    @ViewBuilder
    func body(content: Content) -> some View {
        if role.isSecondary {
            content.font(role.font).foregroundStyle(.secondary)
        } else {
            content.font(role.font)
        }
    }
}

/// The two glyph styles beside the five text styles. Every SF Symbol in a control uses one, so
/// a column's glyphs read as one set, as a design tool's panel.
extension View {
    /// The one glyph of controls: icon buttons, icon toggles, action groups, segments, glyph
    /// tiles and field prefixes. Body size, regular weight, medium scale. Color comes from
    /// ``FieldColors/glyph(_:isEnabled:)``: primary for actions, secondary for prefixes and
    /// unchosen options. Glyphs only; text keeps its roles.
    public func controlGlyph() -> some View {
        font(TextRole.body.font).imageScale(.medium)
    }

    /// A disclosure or menu chevron: the caption size at a small scale, semibold so so small a
    /// mark stays as dark as the glyphs beside it; primary.
    public func chevronGlyph() -> some View {
        font(TextRole.caption.font.weight(.semibold)).imageScale(.small)
    }
}
