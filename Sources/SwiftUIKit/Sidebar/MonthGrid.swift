import SwiftUI

/// The days a month grid shows: whole weeks starting on the calendar's first weekday, from the
/// week holding the month's first day to the week holding its last, so no row is entirely
/// another month's. Four to six weeks.
struct MonthGridLayout: Equatable {
    static let daysPerWeek = 7

    let calendar: Calendar
    /// The first day of the month shown.
    let month: Date
    /// Start of every day shown, in order: a multiple of seven.
    let days: [Date]

    init(showing date: Date, calendar: Calendar) {
        self.calendar = calendar
        let month = calendar.dateInterval(of: .month, for: date)?.start ?? calendar.startOfDay(for: date)
        self.month = month
        let first = Self.gridStart(for: month, calendar: calendar)
        let monthDays = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let leading = calendar.dateComponents([.day], from: first, to: month).day ?? 0
        let weeks = (leading + monthDays + Self.daysPerWeek - 1) / Self.daysPerWeek
        self.days = (0..<(weeks * Self.daysPerWeek)).map { offset in
            calendar.date(byAdding: .day, value: offset, to: first).map(calendar.startOfDay(for:)) ?? first
        }
    }

    /// The day the grid starts on: the month's first, or the first weekday before it.
    static func gridStart(for month: Date, calendar: Calendar) -> Date {
        let weekday = calendar.component(.weekday, from: month)
        let back = (weekday - calendar.firstWeekday + daysPerWeek) % daysPerWeek
        return calendar.date(byAdding: .day, value: -back, to: month).map(calendar.startOfDay(for:)) ?? month
    }

    /// The grid as rows of seven.
    var weeks: [[Date]] {
        stride(from: 0, to: days.count, by: Self.daysPerWeek).map { Array(days[$0..<($0 + Self.daysPerWeek)]) }
    }

    /// Single-letter weekday names in the grid's column order.
    var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        return (0..<Self.daysPerWeek).map { symbols[(calendar.firstWeekday - 1 + $0) % Self.daysPerWeek] }
    }

    func isInMonth(_ day: Date) -> Bool {
        calendar.isDate(day, equalTo: month, toGranularity: .month)
    }

    func dayNumber(_ day: Date) -> Int {
        calendar.component(.day, from: day)
    }

    /// A date format in the grid's calendar and time zone.
    func format(_ style: Date.FormatStyle) -> Date.FormatStyle {
        var style = style
        style.calendar = calendar
        style.timeZone = calendar.timeZone
        return style
    }
}

/// How one day of a month grid draws: its number's color and weight, and whether it has a dot.
struct MonthGridDayState: Equatable {
    enum Number: Equatable {
        /// On the selected tile, in the tint's ink.
        case selected
        /// Today, not selected: a red number, as Calendar marks it.
        case today
        /// Everything on it was done: secondary, so the days still to do stand out.
        case done
        case inMonth
        /// A day of the month before or after: tertiary, never marked.
        case outOfMonth
    }

    let number: Number
    /// One neutral dot: something is on this day.
    let isBusy: Bool
    let isToday: Bool

    init(day: Date, layout: MonthGridLayout, selected: Date, today: Date, isBusy: Bool, isDone: Bool) {
        let inMonth = layout.isInMonth(day)
        isToday = day == today
        if day == selected {
            number = .selected
        } else if isToday {
            number = .today
        } else if !inMonth {
            number = .outOfMonth
        } else {
            number = isDone ? .done : .inMonth
        }
        self.isBusy = inMonth && isBusy
    }
}

/// A schedule with one entry per midnight in `calendar`, so "today" moves on by itself.
struct MidnightSchedule: TimelineSchedule {
    let calendar: Calendar

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> UnfoldFirstSequence<Date> {
        let calendar = calendar
        return sequence(first: calendar.startOfDay(for: startDate)) { day in
            calendar.date(byAdding: .day, value: 1, to: day).map(calendar.startOfDay(for:))
        }
    }
}

/// A month at a glance, like Calendar's: weekday initials, the month's weeks, the selected day
/// on the accent's wash in a field-shaped tile, today's number in red, one neutral dot on a busy
/// day, and a secondary number once a day is done. Clicking a day selects it; days of the next or
/// previous month move the grid there. Arrow keys move the selection while the grid has focus
/// (the field's accent border shows it). Weeks entirely outside the month are left out, so the
/// grid is four to six weeks tall.
///
/// `showsHeader` adds the month's name as a section heading, with previous and next as icon
/// buttons in the inspector's accessory column. In an ``InspectorSection`` the grid spans the
/// column's text measure (16 pt on both sides) and the buttons land in the accessory column.
public struct MonthGrid: View {
    @Binding private var selection: Date
    private let calendar: Calendar
    private let tint: Color?
    private let today: Date?
    private let showsHeader: Bool
    private let isBusy: (Date) -> Bool
    private let isDone: (Date) -> Bool

    @State private var shownMonth: Date?
    @FocusState private var isFocused: Bool
    @ScaledMetric(relativeTo: .body) private var daySize = SidebarMetrics.monthGridDaySize
    @Environment(\.layoutDirection) private var layoutDirection

    /// A grid of `selection`'s month in `calendar` (its first weekday, time zone and formats).
    /// `tint` washes the selection (nil follows the environment's `.tint`). `today` is the day
    /// marked as today; nil follows the clock and moves on at midnight. `showsHeader` adds the
    /// month's name with previous and next buttons. `isBusy` puts a dot on a day with something
    /// on it, `isDone` dims the number of a day whose everything was done.
    public init(
        selection: Binding<Date>,
        calendar: Calendar = .current,
        tint: Color? = nil,
        today: Date? = nil,
        showsHeader: Bool = false,
        isBusy: @escaping (Date) -> Bool = { _ in false },
        isDone: @escaping (Date) -> Bool = { _ in false }
    ) {
        self._selection = selection
        self.calendar = calendar
        self.tint = tint
        self.today = today
        self.showsHeader = showsHeader
        self.isBusy = isBusy
        self.isDone = isDone
    }

    public var body: some View {
        let layout = MonthGridLayout(showing: shownMonth ?? selection, calendar: calendar)
        VStack(alignment: .leading, spacing: Spacing.small) {
            if showsHeader {
                header(layout)
            }
            Group {
                if let today {
                    grid(layout, today: today)
                } else {
                    TimelineView(MidnightSchedule(calendar: calendar)) { timeline in
                        grid(layout, today: timeline.date)
                    }
                }
            }
            // One stop in the key-view loop, as the choice grids: reached with Tab, never grabbed
            // when a window opens, and shown by the field's focus border.
            .focusable(interactions: .activate)
            .focused($isFocused)
            .focusEffectDisabled()
            .fieldFocusBorder(isFocused, outset: Spacing.xxSmall)
            .onKeyPress(keys: [.leftArrow, .rightArrow, .upArrow, .downArrow]) { press in
                move(by: offset(for: press.key))
                return .handled
            }
            .reachingTextMeasure()
        }
        .onChange(of: selection) {
            shownMonth = nil
        }
    }

    private func grid(_ layout: MonthGridLayout, today: Date) -> some View {
        let selected = calendar.startOfDay(for: selection)
        let today = calendar.startOfDay(for: today)
        let dayLabel = layout.format(.dateTime.weekday(.wide).month(.wide).day())

        return VStack(spacing: SidebarMetrics.monthGridRowSpacing) {
            HStack(spacing: 0) {
                ForEach(Array(layout.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    KitText(symbol, role: .caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            ForEach(layout.weeks, id: \.first) { week in
                HStack(spacing: 0) {
                    ForEach(week, id: \.self) { day in
                        MonthGridDay(
                            number: layout.dayNumber(day),
                            state: MonthGridDayState(
                                day: day, layout: layout, selected: selected, today: today,
                                isBusy: isBusy(day), isDone: isDone(day)
                            ),
                            tint: tint,
                            size: daySize
                        ) {
                            selection = day
                        }
                        .accessibilityLabel(day.formatted(dayLabel))
                    }
                }
            }
        }
    }

    /// The month as a section heading, paged by bare chevrons in the accessory column.
    private func header(_ layout: MonthGridLayout) -> some View {
        HStack(spacing: 0) {
            KitText(layout.month.formatted(layout.format(.dateTime.month(.wide).year())), role: .heading)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            pageButton(KitStrings.previousMonth, systemImage: "chevron.backward") { page(by: -1, from: layout) }
            pageButton(KitStrings.nextMonth, systemImage: "chevron.forward") { page(by: 1, from: layout) }
        }
        .frame(minHeight: FieldMetrics.height)
        .reachingAccessoryColumn()
    }

    private func pageButton(
        _ title: LocalizedStringResource, systemImage: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label { Text(title) } icon: { Image(systemName: systemImage).chevronGlyph() }
                .labelStyle(.iconOnly)
        }
        .buttonStyle(IconButtonStyle())
        .help(Text(title))
    }

    private func page(by months: Int, from layout: MonthGridLayout) {
        shownMonth = calendar.date(byAdding: .month, value: months, to: layout.month)
    }

    /// Days moved by an arrow key: a day sideways (mirrored right to left), a week up or down.
    private func offset(for key: KeyEquivalent) -> Int {
        let forward = layoutDirection == .rightToLeft ? -1 : 1
        switch key {
        case .leftArrow: return -forward
        case .rightArrow: return forward
        case .upArrow: return -MonthGridLayout.daysPerWeek
        case .downArrow: return MonthGridLayout.daysPerWeek
        default: return 0
        }
    }

    private func move(by days: Int) {
        guard days != 0, let day = calendar.date(byAdding: .day, value: days, to: selection) else { return }
        selection = day
    }
}

private struct MonthGridDay: View {
    let number: Int
    let state: MonthGridDayState
    let tint: Color?
    let size: CGFloat
    let select: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: select) {
            VStack(spacing: Spacing.xxSmall / 2) {
                numberText
                Circle()
                    .fill(state.isBusy ? AnyShapeStyle(dotStyle) : AnyShapeStyle(.clear))
                    .frame(width: SidebarMetrics.monthGridMarker, height: SidebarMetrics.monthGridMarker)
            }
            .frame(maxWidth: size, minHeight: size)
            .background { tile }
            .hoverHighlight(isHovered && state.number != .selected)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onPointerHover { isHovered = $0 }
        .accessibilityAddTraits(state.number == .selected ? .isSelected : [])
        .accessibilityValue(accessibilityValue)
    }

    private var numberText: some View {
        // Selected and today are the heading style: the same size, semibold.
        let text = Text(number, format: .number)
            .textRole(state.number == .selected || state.isToday ? .heading : .body)
            .monospacedDigit()
        return text.foregroundStyle(numberStyle)
    }

    private var numberStyle: AnyShapeStyle {
        switch state.number {
        case .selected: tint.inkStyle
        case .today: AnyShapeStyle(.red)
        case .done: AnyShapeStyle(.secondary)
        case .inMonth: AnyShapeStyle(.primary)
        case .outOfMonth: AnyShapeStyle(.tertiary)
        }
    }

    /// The dot takes the number's color on the selected tile, so it reads on the wash.
    private var dotStyle: AnyShapeStyle {
        state.number == .selected ? tint.inkStyle : AnyShapeStyle(.secondary)
    }

    /// The day's tile: the accent's wash when selected, in the field's rounded square, as an on
    /// icon toggle. Under the pointer, the one hover.
    @ViewBuilder
    private var tile: some View {
        let shape = RoundedRectangle(cornerRadius: FieldMetrics.radius, style: .continuous)
        if state.number == .selected {
            shape.fill(FieldColors.onWash(tint))
        }
    }

    private var accessibilityValue: Text {
        switch (state.number == .done, state.isBusy) {
        case (true, _): Text(KitStrings.done)
        case (false, true): Text(KitStrings.busy)
        case (false, false): Text(verbatim: "")
        }
    }
}
