import Foundation
import Testing
@testable import SwiftUIKit

/// The month grid's date math: whole weeks from the month's first to its last, starting on the
/// calendar's first weekday, never a week entirely outside the month.
struct SidebarMonthGridTests {
    private func calendar(firstWeekday: Int) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris") ?? .gmt
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, in calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? .distantPast
    }

    @Test func onlyTheMonthsWeeks() {
        let calendar = calendar(firstWeekday: 2)
        for year in [2026, 2027] {
            for month in 1...12 {
                let layout = MonthGridLayout(showing: date(year, month, 15, in: calendar), calendar: calendar)
                #expect(layout.days.count % 7 == 0)
                #expect((4...6).contains(layout.weeks.count), "\(year)-\(month): \(layout.weeks.count) weeks")
                #expect(layout.weeks.allSatisfy { $0.count == 7 })
                // Every week holds at least one day of the month.
                #expect(layout.weeks.allSatisfy { $0.contains(where: layout.isInMonth) }, "\(year)-\(month)")
                // And every day of the month is shown.
                let days = calendar.range(of: .day, in: .month, for: layout.month)?.count ?? 0
                #expect(layout.days.filter(layout.isInMonth).count == days)
            }
        }
    }

    @Test func weeksTrimToTheMonth() {
        let calendar = calendar(firstWeekday: 2)
        // February 2027 starts on a Monday and has 28 days: exactly four weeks.
        #expect(MonthGridLayout(showing: date(2027, 2, 10, in: calendar), calendar: calendar).weeks.count == 4)
        // December 2026 starts on a Tuesday and ends on a Thursday: five weeks, the last ending
        // Sunday, January 3.
        let december = MonthGridLayout(showing: date(2026, 12, 7, in: calendar), calendar: calendar)
        #expect(december.weeks.count == 5)
        #expect(december.days.last == date(2027, 1, 3, in: calendar))
        // August 2026 starts on a Saturday with 31 days: six weeks.
        #expect(MonthGridLayout(showing: date(2026, 8, 10, in: calendar), calendar: calendar).weeks.count == 6)
    }

    @Test func startsOnMondayWhenFirstWeekdayIsMonday() {
        let calendar = calendar(firstWeekday: 2)
        // December 2026 starts on a Tuesday; the grid starts Monday, November 30.
        let layout = MonthGridLayout(showing: date(2026, 12, 7, in: calendar), calendar: calendar)
        #expect(layout.days.first == date(2026, 11, 30, in: calendar))
        #expect(calendar.component(.weekday, from: layout.days[0]) == 2)
        #expect(layout.weekdaySymbols.first == "M")
    }

    @Test func startsOnSundayWhenFirstWeekdayIsSunday() {
        let calendar = calendar(firstWeekday: 1)
        let layout = MonthGridLayout(showing: date(2026, 12, 7, in: calendar), calendar: calendar)
        #expect(layout.days.first == date(2026, 11, 29, in: calendar))
        #expect(layout.weekdaySymbols.first == "S")
        #expect(layout.weekdaySymbols.count == 7)
    }

    @Test func monthStartingOnFirstWeekdayStartsOnItsFirst() {
        let calendar = calendar(firstWeekday: 2)
        // June 2026 starts on a Monday.
        let layout = MonthGridLayout(showing: date(2026, 6, 20, in: calendar), calendar: calendar)
        #expect(layout.days.first == date(2026, 6, 1, in: calendar))
        #expect(layout.month == date(2026, 6, 1, in: calendar))
    }

    @Test func daysAreConsecutiveAcrossMonthAndDSTBoundaries() {
        let calendar = calendar(firstWeekday: 2)
        // March 2026 holds the switch to summer time in Paris.
        let layout = MonthGridLayout(showing: date(2026, 3, 10, in: calendar), calendar: calendar)
        for (previous, next) in zip(layout.days, layout.days.dropFirst()) {
            #expect(calendar.dateComponents([.day], from: previous, to: next).day == 1)
            #expect(next == calendar.startOfDay(for: next))
        }
    }

    @Test func inMonthMarksOnlyTheShownMonth() {
        let calendar = calendar(firstWeekday: 2)
        let layout = MonthGridLayout(showing: date(2026, 2, 1, in: calendar), calendar: calendar)
        #expect(layout.days.filter(layout.isInMonth).count == 28)
        #expect(layout.dayNumber(layout.days.first { layout.isInMonth($0) } ?? .distantPast) == 1)
    }

    @Test func yearBoundary() {
        let calendar = calendar(firstWeekday: 2)
        let layout = MonthGridLayout(showing: date(2027, 1, 1, in: calendar), calendar: calendar)
        // January 1, 2027 is a Friday: the grid starts Monday, December 28, 2026.
        #expect(layout.days.first == date(2026, 12, 28, in: calendar))
        #expect(layout.days.filter(layout.isInMonth).count == 31)
    }
}
