import SwiftUI

/// The single-choice grid behind ``SwatchGrid``, ``AlignmentGrid``,
/// ``IconSegmentedControl`` (and so the page bar) and ``ColorSwatches``: equal cells (or a flow of
/// small marks), one keyboard stop for the whole grid with the arrow keys moving the selection,
/// and a native `Picker` for VoiceOver. Cells draw their own selection: the raised tile for
/// glyphs (`glyphTile`), the accent ring for pictures (`pictureTile`). Keyboard focus is the
/// grid's, drawn as the field's 1 pt accent border around its container (`chrome`).
struct ChoiceGrid<Value: Hashable, Cell: View>: View {
    enum Arrangement {
        /// `columns` equal columns, rows as many as needed.
        case columns(Int)
        /// Cells at their own size, wrapping onto new lines, for a row of small marks.
        case flow
    }

    /// What the cells sit in, and so where focus draws its border.
    enum Chrome {
        /// Nothing: the cells stand on the column, and focus draws the accent border `outset`
        /// points outside them, clear of their selection rings.
        case bare(outset: CGFloat)
        /// One field: the cells `inset` points inside a field's fill, and focus draws the field's
        /// border on it.
        case field(inset: CGFloat)
    }

    let title: Text
    @Binding var selection: Value
    let options: [Value]
    var arrangement: Arrangement
    var spacing: CGFloat = Spacing.small
    var chrome: Chrome
    let optionTitle: (Value) -> Text
    let cell: (Value, Bool) -> Cell
    /// Whether `option` is the selected one; equality unless the caller knows better (colors).
    var isSelected: ((Value) -> Bool)?

    init(
        title: Text, selection: Binding<Value>, options: [Value], arrangement: Arrangement,
        spacing: CGFloat = Spacing.small,
        chrome: Chrome = .bare(outset: InspectorMetrics.Control.focusBorderOutset),
        optionTitle: @escaping (Value) -> Text,
        isSelected: ((Value) -> Bool)? = nil,
        @ViewBuilder cell: @escaping (Value, Bool) -> Cell
    ) {
        self.title = title
        _selection = selection
        self.options = options
        self.arrangement = arrangement
        self.spacing = spacing
        self.chrome = chrome
        self.optionTitle = optionTitle
        self.isSelected = isSelected
        self.cell = cell
    }

    @FocusState private var isFocused: Bool
    @Environment(\.fieldStateOverride) private var stateOverride
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        container
            // One stop in the key-view loop for the whole grid, as a segmented control; reached
            // with Tab when keyboard navigation is on, never grabbed when a window opens.
            .focusable(isEnabled, interactions: .activate)
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(keys: [.upArrow, .downArrow, .leftArrow, .rightArrow]) { press in
                guard let move = GridMove(press.key) else { return .ignored }
                select(move)
                return .handled
            }
            .accessibilityRepresentation {
                Picker(selection: accessibilitySelection) {
                    ForEach(options.indices, id: \.self) { index in
                        optionTitle(options[index]).tag(Optional(index))
                    }
                } label: {
                    title
                }
            }
    }

    private var showsFocus: Bool { (isFocused && isEnabled) || stateOverride == .focused }

    @ViewBuilder
    private var container: some View {
        let dimmed = cells.opacity(isEnabled ? 1 : Opacity.faint)
        switch chrome {
        case .bare(let outset):
            dimmed.fieldFocusBorder(showsFocus, outset: outset)
        case .field(let inset):
            dimmed
                .padding(inset)
                .frame(maxWidth: .infinity)
                .fieldBackground(.rest)
                .fieldFocusBorder(showsFocus)
        }
    }

    @ViewBuilder
    private var cells: some View {
        switch arrangement {
        case .columns(let count):
            EqualColumnsLayout(columns: count, spacing: spacing) { cellViews }
        case .flow:
            FlowLayout(spacing: spacing) { cellViews }
        }
    }

    private var cellViews: some View {
        ForEach(options, id: \.self) { option in
            cell(option, matches(option))
                .contentShape(.rect)
                .onTapGesture {
                    if isEnabled { selection = option }
                }
                .help(optionTitle(option))
        }
    }

    private func matches(_ option: Value) -> Bool {
        isSelected?(option) ?? (option == selection)
    }

    private var selectedIndex: Int? { options.firstIndex(where: matches) }

    private var columnCount: Int {
        switch arrangement {
        case .columns(let count): max(1, count)
        case .flow: max(1, options.count)
        }
    }

    private func select(_ move: GridMove) {
        guard isEnabled,
            let index = GridNavigation.index(
                after: move, from: selectedIndex, count: options.count, columns: columnCount,
                isRightToLeft: layoutDirection == .rightToLeft)
        else { return }
        selection = options[index]
    }

    private var accessibilitySelection: Binding<Int?> {
        Binding(
            get: { selectedIndex },
            set: { index in
                if let index, options.indices.contains(index) { selection = options[index] }
            })
    }
}

/// An arrow key's direction on screen.
enum GridMove: Sendable, Hashable {
    case up, down, left, right

    init?(_ key: KeyEquivalent) {
        switch key {
        case .upArrow: self = .up
        case .downArrow: self = .down
        case .leftArrow: self = .left
        case .rightArrow: self = .right
        default: return nil
        }
    }
}

/// Where an arrow key moves the selection in a grid read in reading order.
enum GridNavigation {
    /// The index an arrow key selects from `current` in `count` cells laid out in `columns`, or
    /// the first cell when nothing is selected. Left and right follow the screen, so in a
    /// right-to-left layout left moves toward the trailing end; they continue across rows.
    /// Moves past an edge stay put.
    static func index(
        after move: GridMove, from current: Int?, count: Int, columns: Int, isRightToLeft: Bool
    ) -> Int? {
        guard count > 0 else { return nil }
        guard let current, (0..<count).contains(current) else { return 0 }
        let columns = max(1, columns)
        let next: Int =
            switch move {
            case .left: current + (isRightToLeft ? 1 : -1)
            case .right: current + (isRightToLeft ? -1 : 1)
            case .up: current - columns
            case .down: current + columns
            }
        return (0..<count).contains(next) ? next : current
    }
}

/// Equal columns across the proposed width, each row as tall as its tallest cell. Not lazy: the
/// sets are small and fixed.
struct EqualColumnsLayout: Layout {
    var columns: Int
    var spacing: CGFloat

    private var count: Int { max(1, columns) }

    private func cellWidth(in width: CGFloat) -> CGFloat {
        max(0, (width - spacing * CGFloat(count - 1)) / CGFloat(count))
    }

    private func rowHeights(_ subviews: Subviews, cellWidth: CGFloat) -> [CGFloat] {
        stride(from: 0, to: subviews.count, by: count).map { start in
            subviews[start..<min(start + count, subviews.count)]
                .map { $0.sizeThatFits(ProposedViewSize(width: cellWidth, height: nil)).height }
                .max() ?? 0
        }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width =
            proposal.width
            ?? (subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0) * CGFloat(count)
            + spacing * CGFloat(count - 1)
        let heights = rowHeights(subviews, cellWidth: cellWidth(in: width))
        let height = heights.reduce(0, +) + spacing * CGFloat(max(0, heights.count - 1))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
    ) {
        let width = cellWidth(in: bounds.width)
        let heights = rowHeights(subviews, cellWidth: width)
        var y = bounds.minY
        for (row, height) in heights.enumerated() {
            for column in 0..<count {
                let index = row * count + column
                guard index < subviews.count else { break }
                subviews[index].place(
                    at: CGPoint(x: bounds.minX + CGFloat(column) * (width + spacing), y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(width: width, height: height))
            }
            y += height + spacing
        }
    }
}

/// Cells at their own size, left to right, wrapping onto a new line when the width runs out.
struct FlowLayout: Layout {
    var spacing: CGFloat

    private func lines(_ subviews: Subviews, width: CGFloat) -> [[(index: Int, size: CGSize)]] {
        var lines: [[(index: Int, size: CGSize)]] = [[]]
        var x: CGFloat = 0
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            if !lines[lines.count - 1].isEmpty, x + spacing + size.width > width {
                lines.append([])
                x = 0
            }
            x += (lines[lines.count - 1].isEmpty ? 0 : spacing) + size.width
            lines[lines.count - 1].append((index, size))
        }
        return lines
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let lines = lines(subviews, width: proposal.width ?? .infinity)
        let widths = lines.map { line in
            line.map(\.size.width).reduce(0, +) + spacing * CGFloat(max(0, line.count - 1))
        }
        let heights = lines.map { $0.map(\.size.height).max() ?? 0 }
        return CGSize(
            width: widths.max() ?? 0,
            height: heights.reduce(0, +) + spacing * CGFloat(max(0, heights.count - 1)))
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
    ) {
        var y = bounds.minY
        for line in lines(subviews, width: bounds.width) {
            let height = line.map(\.size.height).max() ?? 0
            var x = bounds.minX
            for item in line {
                subviews[item.index].place(
                    at: CGPoint(x: x, y: y + (height - item.size.height) / 2), anchor: .topLeading,
                    proposal: ProposedViewSize(item.size))
                x += item.size.width + spacing
            }
            y += height + spacing
        }
    }
}
