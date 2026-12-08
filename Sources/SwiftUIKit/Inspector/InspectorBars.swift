import SwiftUI

/// A page of an inspector or settings column, as its tab: a title for help and VoiceOver, and a
/// symbol drawn in the tab. Adopt it on the app's own page enum.
public protocol InspectorPageItem: Hashable {
    /// The page's name, read by VoiceOver and shown as the tab's help.
    var title: LocalizedStringResource { get }
    /// The SF Symbol drawn in the page's tab.
    var systemImage: String { get }
}

/// The pages of a column as one full-width ``IconSegmentedControl``: a glyph per page, the
/// shown page on the raised tile. Pin it with ``SwiftUICore/View/inspectorPageBar(selection:pages:)``.
///
/// When the column is too narrow for every segment (``InspectorMetrics/minimumPageTabWidth``
/// each), the bar becomes a dropdown of the pages, showing the current page's symbol and name.
public struct InspectorPageBar<Page: InspectorPageItem>: View {
    @Binding private var selection: Page
    private let pages: [Page]

    /// A bar of `pages`, with `selection` the page shown.
    public init(selection: Binding<Page>, pages: [Page]) {
        _selection = selection
        self.pages = pages
    }

    public var body: some View {
        let segmentsWidth = CGFloat(pages.count) * InspectorMetrics.minimumPageTabWidth
        ViewThatFits(in: .horizontal) {
            IconSegmentedControl("Page", selection: $selection, options: pages)
                .frame(minWidth: segmentsWidth, maxWidth: .infinity)
            DropdownField("Page", prefix: .symbol(selection.systemImage), selection: $selection) {
                ForEach(pages, id: \.self) { page in
                    Text(page.title).tag(page)
                }
            }
        }
        .padding(.leading, InspectorMetrics.sectionPadding)
        .padding(.trailing, InspectorMetrics.sectionTrailingPadding)
        .frame(minHeight: InspectorMetrics.barHeight)
    }
}

/// The name of what an inspector shows, centered, with a back button to the list it came from.
/// Pin it with ``SwiftUICore/View/inspectorHeaderBar(title:onBack:)``. As tall as the page bar,
/// so the column's top edge stays put between a page and a selection.
public struct InspectorHeaderBar: View {
    private let title: Text
    private let onBack: (() -> Void)?

    /// A header titled with a localized key; `onBack` nil hides the back button but keeps the
    /// title where it would be.
    public init(title: LocalizedStringKey, onBack: (() -> Void)? = nil) {
        self.title = Text(title)
        self.onBack = onBack
    }

    /// A header titled with a string shown as is, such as the selection's name.
    @_disfavoredOverload
    public init<Title: StringProtocol>(title: Title, onBack: (() -> Void)? = nil) {
        self.title = Text(title)
        self.onBack = onBack
    }

    public var body: some View {
        let side = FieldMetrics.iconButtonSize
        HStack(spacing: Spacing.xSmall) {
            Group {
                if let onBack {
                    IconButton("Back", systemImage: "chevron.backward", action: onBack)
                } else {
                    Color.clear
                }
            }
            .frame(width: side, height: side)
            KitText(title, role: .heading)
                .lineLimit(1)
                // A name's start and its end (a take number, an extension) both tell items apart.
                .truncationMode(.middle)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            // Balances the back button so the title stays centered in the column.
            Color.clear.frame(width: side, height: side)
        }
        .padding(.horizontal, InspectorMetrics.sectionTrailingPadding)
        .frame(minHeight: InspectorMetrics.barHeight)
    }
}

extension View {
    /// Pins an ``InspectorPageBar`` at the top of the column, over its scrolling sections. With a
    /// single page there is nothing to choose, so no bar shows.
    public func inspectorPageBar<Page: InspectorPageItem>(
        selection: Binding<Page>, pages: [Page]
    ) -> some View {
        safeAreaBar(edge: .top) {
            if pages.count > 1 {
                InspectorPageBar(selection: selection, pages: pages)
            }
        }
    }

    /// Pins an ``InspectorHeaderBar`` with a localized title at the top of the column.
    public func inspectorHeaderBar(
        title: LocalizedStringKey, onBack: (() -> Void)? = nil
    ) -> some View {
        safeAreaBar(edge: .top) {
            InspectorHeaderBar(title: title, onBack: onBack)
        }
    }

    /// Pins an ``InspectorHeaderBar`` with a title shown as is at the top of the column.
    @_disfavoredOverload
    public func inspectorHeaderBar<Title: StringProtocol>(
        title: Title, onBack: (() -> Void)? = nil
    ) -> some View {
        safeAreaBar(edge: .top) {
            InspectorHeaderBar(title: title, onBack: onBack)
        }
    }
}
