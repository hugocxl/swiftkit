import SwiftUI

/// Sidebar row metrics: one place, so a custom row lines up with the library's rows.
///
/// The rhythm rule: single-line rows add no vertical padding of their own, so a list's single-line
/// rows of every kind share the list's row height; rows of two lines add ``rowPadding``.
public enum SidebarMetrics {
    /// A single-line sidebar row's height, and its selection's: a field's height, so a list's
    /// rows read on the same 28 pt grid as the inspector's dropdowns and fields. Set on a list
    /// with ``SwiftUI/View/sidebarRowHeight()``.
    public static let rowHeight: CGFloat = FieldMetrics.height
    /// The content height of a single-line row that makes the list's row ``rowHeight`` tall: the
    /// list's own vertical insets (4 pt above and below on the Mac) come around it.
    public static var rowContentHeight: CGFloat {
        rowHeight - PlatformDefaults.sidebarRowVerticalInset * 2
    }
    /// Between a row's leading mark (checkbox, thumbnail, symbol) and its text.
    public static let rowSpacing: CGFloat = Spacing.small
    /// Between a row's trailing accessories.
    public static let accessorySpacing: CGFloat = Spacing.xSmall
    /// Vertical breathing room a two-line row adds inside its list cell. Single-line rows add none.
    public static let rowPadding: CGFloat = Spacing.xxSmall
    /// Between a row's title and its subtitle line.
    public static let lineSpacing: CGFloat = Spacing.xxSmall
    /// A row's leading glyph slot (a suggestion's), as wide as a checkbox, so text after it
    /// starts where a check row's title starts.
    public static let inlineSymbolWidth: CGFloat = 16
    /// Opacity of a completed project's or goal's row.
    public static let completedOpacity: Double = Opacity.dimmed
    /// A media thumbnail's width; its height follows 16:9.
    public static let thumbnailWidth: CGFloat = 64
    /// The thumbnails' aspect ratio, the shape of the video they stand for.
    public static let thumbnailAspectRatio: CGFloat = 16 / 9
    /// A thumbnail's corner, by the radius rule for its height (a field's).
    public static let thumbnailRadius: CGFloat = Radius.forHeight(thumbnailWidth / thumbnailAspectRatio)
    /// How far a thumbnail's progress bar sits inside its edges.
    public static let thumbnailProgressInset: CGFloat = Spacing.xSmall
    /// A thumbnail's progress bar height: thinner than a row's, it rides on a picture.
    public static let thumbnailProgressHeight: CGFloat = 3
    /// How far an inline add field's box reaches past its "+" and its text while hovered or
    /// edited: a field's padding, so the text sits in the box as in any field.
    public static let inlineAddFieldOutset: CGFloat = FieldMetrics.padding
    /// The least width a suggestion's text keeps beside its button before the button moves under it.
    public static let suggestionMinimumTextWidth: CGFloat = 140

    /// A month grid day's tile at the default text size: field-sized, so the selected day is
    /// the accent's wash in a field's shape, its number and busy dot inside.
    public static let monthGridDaySize: CGFloat = FieldMetrics.height
    /// A month grid's busy dot.
    public static let monthGridMarker: CGFloat = 4
    /// Between a month grid's weeks.
    public static let monthGridRowSpacing: CGFloat = Spacing.xxSmall
    /// A month grid's week row height at the default text size: the day tile and the gap under
    /// it. The grid scales the tile with Dynamic Type.
    public static let monthGridRowHeight: CGFloat = monthGridDaySize + monthGridRowSpacing

    /// A checkbox's check stroke, as a fraction of its diameter.
    public static let checkmarkLineWidthRatio: CGFloat = 1 / 9
    /// The room around a checkbox's check, as a fraction of its diameter.
    public static let checkmarkInsetRatio: CGFloat = 0.27
    /// A counted checkbox's progress arc, as a fraction of its diameter.
    public static let countArcRatio: CGFloat = 1 / 6

    /// A checkbox's diameter for a control size: 16 pt for a regular control. Its hit area grows
    /// to ``HitArea/minimum`` without changing layout.
    public static func checkboxDiameter(_ controlSize: ControlSize) -> CGFloat {
        let base: CGFloat = switch controlSize {
        case .mini: 12
        case .small: 14
        case .regular: 16
        case .large: 18
        case .extraLarge: 20
        @unknown default: 16
        }
        return base
    }
}

extension SidebarMetrics {
    /// How much further a sidebar list's section header reaches than its rows' badges. Headers
    /// inset by this so their counts and add buttons end where the rows' badges and figures end.
    ///
    /// Measured on macOS 26 `List(.sidebar)`: a header's trailing edge sits 18 pt past the rows'
    /// badge edge (the platform's 10 pt for the Show/Hide control, plus 8 pt of row inset).
    public static var sidebarHeaderTrailingInset: CGFloat {
        let platform = PlatformDefaults.sidebarHeaderTrailingInset
        return platform > 0 ? platform + headerBadgeInset : 0
    }

    /// How far a figure drawn in a row's own content (a two-line ``MetaRow``'s detail) stays off
    /// the content's trailing edge, so it ends where the list's badges end. Measured on macOS 26
    /// `List(.sidebar)`: 4 pt.
    public static var badgeTrailingInset: CGFloat { PlatformDefaults.sidebarBadgeTrailingInset }

    /// The part of ``sidebarHeaderTrailingInset`` that a row adds before its badge.
    static let headerBadgeInset: CGFloat = Spacing.small

    /// How far a sidebar header's add button reaches past the badge edge, so its glyph (not its
    /// field-sized hover square) ends where the rows' badges end: half the room a body-size
    /// glyph leaves in an icon button.
    public static let headerAccessoryOutset: CGFloat = Spacing.small
}
