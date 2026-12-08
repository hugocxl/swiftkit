import SwiftUI
import Testing
@testable import SwiftUIKit

/// The check's color on a filled tint: one rule for every hue, a deep shade of the fill.
struct SidebarGlyphContrastTests {
    private func environment(_ scheme: ColorScheme) -> EnvironmentValues {
        var environment = EnvironmentValues()
        environment.colorScheme = scheme
        return environment
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func everyHueGetsTheSameKindOfCheck(scheme: ColorScheme) {
        let environment = environment(scheme)
        for tint in [Color.yellow, .green, .blue, .indigo] {
            let fill = tint.resolve(in: environment)
            let glyph = GlyphContrast.glyph(on: fill).resolve(in: environment)
            // Darker than its fill on light and deep hues alike: never white on some, dark on others.
            #expect(GlyphContrast.luminance(glyph) < GlyphContrast.luminance(fill), "\(tint) in \(scheme)")
        }
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func everyCheckReadsOnItsFill(scheme: ColorScheme) {
        let environment = environment(scheme)
        for tint in [Color.yellow, .mint, .green, .blue, .orange, .pink, .indigo, .purple, .red, .cyan, .teal, .brown, .gray] {
            let fill = tint.resolve(in: environment)
            let glyph = GlyphContrast.glyph(on: fill).resolve(in: environment)
            let ratio = GlyphContrast.contrast(GlyphContrast.luminance(fill), GlyphContrast.luminance(glyph))
            #expect(ratio >= GlyphContrast.minimumContrast, "\(tint) in \(scheme): \(ratio)")
        }
    }

    @Test func contrastIsWCAG() {
        #expect(abs(GlyphContrast.contrast(1, 0) - 21) < 0.001)
        #expect(GlyphContrast.contrast(0.5, 0.5) == 1)
    }
}

/// What each day of the month grid draws.
struct SidebarMonthGridDayTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris") ?? .gmt
        calendar.firstWeekday = 2
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? .distantPast
    }

    private func state(_ day: Date, selected: Date, today: Date, isBusy: Bool = false, isDone: Bool = false) -> MonthGridDayState {
        let layout = MonthGridLayout(showing: date(2026, 12, 15), calendar: calendar)
        return MonthGridDayState(day: day, layout: layout, selected: selected, today: today, isBusy: isBusy, isDone: isDone)
    }

    @Test func outOfMonthDaysAreNeverMarked() {
        // November 30 leads December 2026's grid.
        let day = date(2026, 11, 30)
        let state = state(day, selected: date(2026, 12, 15), today: date(2026, 12, 7), isBusy: true, isDone: true)
        #expect(state.number == .outOfMonth)
        #expect(!state.isBusy)
    }

    @Test func todayIsItsOwnNumberUnlessSelected() {
        let today = date(2026, 12, 7)
        #expect(state(today, selected: date(2026, 12, 15), today: today).number == .today)
        let selectedToday = state(today, selected: today, today: today)
        #expect(selectedToday.number == .selected)
        #expect(selectedToday.isToday)
    }

    @Test func doneDaysAreASecondaryNumberAndKeepTheirDot() {
        let day = date(2026, 12, 3)
        let done = state(day, selected: date(2026, 12, 15), today: date(2026, 12, 7), isBusy: true, isDone: true)
        #expect(done.number == .done)
        #expect(done.isBusy)
        #expect(state(day, selected: date(2026, 12, 15), today: date(2026, 12, 7)).number == .inMonth)
    }

    @Test func oneNeutralDotPerBusyDay() {
        let day = date(2026, 12, 3)
        #expect(state(day, selected: date(2026, 12, 15), today: date(2026, 12, 7), isBusy: true).isBusy)
        #expect(!state(day, selected: date(2026, 12, 15), today: date(2026, 12, 7)).isBusy)
    }

    @Test func midnightScheduleTicksEveryMidnight() {
        let calendar = calendar
        let start = date(2026, 3, 28).addingTimeInterval(15 * 3600)
        let entries = Array(MidnightSchedule(calendar: calendar).entries(from: start, mode: .normal).prefix(4))
        #expect(entries.first == date(2026, 3, 28))
        // Across the switch to summer time on March 29.
        for (previous, next) in zip(entries, entries.dropFirst()) {
            #expect(calendar.dateComponents([.day], from: previous, to: next).day == 1)
            #expect(next == calendar.startOfDay(for: next))
        }
    }
}

/// Sidebar metrics and the row badge.
struct SidebarRowLayoutTests {
    @Test func badgeIsNilWithNothingToShow() {
        #expect(SidebarRowBadge.text(progress: nil, statusTint: nil, statusStyle: .filled) == nil)
        #expect(SidebarRowBadge.text(progress: 0.5, statusTint: nil, statusStyle: .filled) != nil)
        #expect(SidebarRowBadge.text(progress: nil, statusTint: .green, statusStyle: .dashed) != nil)
    }

    @Test func singleLineRowsAddNoPadding() {
        // The rule: two-line rows add one shared padding; nothing else pads a row.
        #expect(SidebarMetrics.rowPadding == Spacing.xxSmall)
        #expect(SidebarMetrics.monthGridRowHeight == SidebarMetrics.monthGridDaySize + SidebarMetrics.monthGridRowSpacing)
        // The selected day is a field-shaped tile.
        #expect(SidebarMetrics.monthGridDaySize == FieldMetrics.height)
        #expect(SidebarMetrics.thumbnailRadius == FieldMetrics.radius)
    }

    @Test func headerReachesTheBadgeEdge() {
        #if os(macOS)
        #expect(SidebarMetrics.sidebarHeaderTrailingInset == 18)
        #else
        #expect(SidebarMetrics.sidebarHeaderTrailingInset == 0)
        #endif
    }

    @Test func mediaStatusEquality() {
        #expect(MediaStatus.working(progress: 0.5) == .working(progress: 0.5))
        #expect(MediaStatus.working(progress: 0.5) != .working(progress: 0.6))
        #expect(MediaStatus.failed("x") != .none)
        #expect(Set([MediaStatus.none, .none, .failed("x")]).count == 2)
    }
}

/// The one tag: neutral unless a state's color is passed.
struct ChipAppearanceTests {
    @Test func neutralByDefault() {
        #expect(ChipAppearance(tint: nil) == .neutral)
        #expect(ChipAppearance(tint: .red) == .state(.red))
    }

    @Test func aSmallMarkByTheRadiusRule() {
        #expect(IndicatorMetrics.chipHeight == 20)
        #expect(IndicatorMetrics.chipRadius == Radius.small)
        #expect(IndicatorMetrics.chipRadius == Radius.forHeight(IndicatorMetrics.chipHeight))
    }
}
