import SwiftUI

/// A one-click fix offered by a coach: a quiet glyph, what it suggests, and a compact field
/// button that applies it. The button sits beside the text while the text keeps a readable
/// width, and moves under it in a narrow column. The glyph is secondary, as a message's info
/// glyph: a suggestion is advice, not a state.
///
/// In an inspector section the row takes the accessory column too, as a message does: its
/// button ends under the header's trailing buttons and the text keeps the room.
public struct SuggestionRow: View {
    private let title: Text
    private let systemImage: String
    private let actionTitle: Text?
    private let action: () -> Void

    /// A suggestion reading `title` after `systemImage`, with a button titled `actionTitle` that
    /// runs `action`. Without an action title it's advice only.
    public init(
        _ title: LocalizedStringKey,
        systemImage: String = "sparkles",
        actionTitle: LocalizedStringKey? = nil,
        action: @escaping () -> Void = {}
    ) {
        self.init(title: Text(title), systemImage: systemImage, actionTitle: actionTitle.map { Text($0) }, action: action)
    }

    /// A suggestion written in runtime strings.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String = "sparkles",
        actionTitle: String? = nil,
        action: @escaping () -> Void = {}
    ) {
        self.init(title: Text(title), systemImage: systemImage, actionTitle: actionTitle.map { Text($0) }, action: action)
    }

    private init(title: Text, systemImage: String, actionTitle: Text?, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        SuggestionRowLayout {
            symbol
            text
            button
        }
        .sidebarRowHeight()
        .reachingAccessoryColumn()
    }

    private var symbol: some View {
        Image(systemName: systemImage)
            .foregroundStyle(FieldColors.glyph(.quiet))
            .frame(width: SidebarMetrics.inlineSymbolWidth)
            .accessibilityHidden(true)
    }

    private var text: some View {
        KitText(title, role: .body)
    }

    @ViewBuilder
    private var button: some View {
        if let actionTitle {
            Button(action: action) { actionTitle }
                .buttonStyle(.field)
                .controlSize(.small)
                .fixedSize()
        }
    }
}

/// A suggestion's glyph, text and button on one first baseline, the text taking every point the
/// button leaves; when that is less than ``SidebarMetrics/suggestionMinimumTextWidth``, the button
/// moves under the text. Decided from the width alone, so the text never wraps early beside a
/// gap (a `ViewThatFits` would measure the text at its least width).
private struct SuggestionRowLayout: Layout {
    private var spacing: CGFloat { SidebarMetrics.rowSpacing }

    private struct Frames {
        var symbol: CGRect
        var text: CGRect
        var button: CGRect?
        var size: CGSize
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        frames(width: proposal.width, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = frames(width: bounds.width, subviews: subviews)
        let rects = [frames.symbol, frames.text] + (frames.button.map { [$0] } ?? [])
        for (subview, rect) in zip(subviews, rects) {
            subview.place(
                at: CGPoint(x: bounds.minX + rect.minX, y: bounds.minY + rect.minY),
                proposal: ProposedViewSize(rect.size))
        }
    }

    private func frames(width proposed: CGFloat?, subviews: Subviews) -> Frames {
        guard subviews.count >= 2 else {
            return Frames(symbol: .zero, text: .zero, button: nil, size: .zero)
        }
        let symbolSize = subviews[0].sizeThatFits(.unspecified)
        let buttonView = subviews.count > 2 ? subviews[2] : nil
        let buttonSize = buttonView?.sizeThatFits(.unspecified) ?? .zero
        let textX = symbolSize.width + spacing
        let besideReserve = buttonView == nil ? 0 : buttonSize.width + spacing
        let idealText = subviews[1].sizeThatFits(.unspecified).width
        let width = proposed ?? (textX + idealText + besideReserve)
        let besideWidth = width - textX - besideReserve
        let fitsBeside = buttonView == nil || besideWidth >= SidebarMetrics.suggestionMinimumTextWidth
        let textWidth = max(0, fitsBeside ? besideWidth : width - textX)
        let textSize = subviews[1].sizeThatFits(ProposedViewSize(width: textWidth, height: nil))
        let textBaseline = subviews[1].dimensions(in: ProposedViewSize(width: textWidth, height: nil))[.firstTextBaseline]

        // A view's top that puts its first baseline on the text's.
        func top(of view: LayoutSubview) -> CGFloat {
            textBaseline - view.dimensions(in: .unspecified)[.firstTextBaseline]
        }
        let symbolY = top(of: subviews[0])
        var buttonRect: CGRect?
        var textY: CGFloat = 0
        if let buttonView {
            if fitsBeside {
                let buttonY = top(of: buttonView)
                // Whichever starts higher sets the row's top.
                let lift = min(0, symbolY, buttonY)
                textY = -lift
                buttonRect = CGRect(
                    x: width - buttonSize.width, y: buttonY - lift, width: buttonSize.width, height: buttonSize.height)
            } else {
                textY = -min(0, symbolY)
                buttonRect = CGRect(
                    x: textX, y: textY + textSize.height + Spacing.small, width: buttonSize.width,
                    height: buttonSize.height)
            }
        } else {
            textY = -min(0, symbolY)
        }
        // One line beside its button, the row is a list row's height; wrapped or stacked, it
        // breathes as a two-line row does.
        let isSingleLine = fitsBeside && textSize.height <= subviews[1].sizeThatFits(.unspecified).height + 0.5
        let inset = isSingleLine ? 0 : SidebarMetrics.rowPadding
        textY += inset
        if let rect = buttonRect { buttonRect = rect.offsetBy(dx: 0, dy: inset) }
        let symbolRect = CGRect(
            x: 0, y: symbolY + textY, width: symbolSize.width, height: symbolSize.height)
        let textRect = CGRect(x: textX, y: textY, width: textWidth, height: textSize.height)
        let bottom = ([symbolRect.maxY, textRect.maxY, buttonRect?.maxY ?? 0].max() ?? 0) + inset
        return Frames(symbol: symbolRect, text: textRect, button: buttonRect, size: CGSize(width: width, height: bottom))
    }
}
