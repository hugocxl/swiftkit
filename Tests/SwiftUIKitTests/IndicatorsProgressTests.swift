import Foundation
import Testing
@testable import SwiftUIKit

/// Clamping and formatting every progress mark shares.
struct IndicatorsProgressTests {
    @Test(arguments: [
        (-0.5, 0.0), (0.0, 0.0), (0.35, 0.35), (1.0, 1.0), (1.7, 1.0),
        (Double.nan, 0.0), (Double.infinity, 1.0), (-Double.infinity, 0.0),
    ] as [(Double, Double)])
    func clamping(value: Double, expected: Double) {
        #expect(ProgressValue.clamped(value) == expected)
    }

    @Test func percentFormatting() {
        let locale = Locale(identifier: "en_US")
        #expect(ProgressValue.percent(0, locale: locale) == "0%")
        #expect(ProgressValue.percent(0.35, locale: locale) == "35%")
        #expect(ProgressValue.percent(0.625, locale: locale) == "63%" || ProgressValue.percent(0.625, locale: locale) == "62%")
        #expect(ProgressValue.percent(1, locale: locale) == "100%")
        #expect(ProgressValue.percent(1.4, locale: locale) == "100%")
        #expect(ProgressValue.percent(.nan, locale: locale) == "0%")
    }

    @Test func ringCenterTextFollowsItsSize() {
        #expect(ProgressRingLayout.centerRole(forSide: 16) == .caption)
        #expect(ProgressRingLayout.centerRole(forSide: 47.9) == .caption)
        #expect(ProgressRingLayout.centerRole(forSide: 48) == .heading)
        #expect(ProgressRingLayout.centerRole(forSide: 80) == .heading)
        // The center stays inside the stroke.
        #expect(ProgressRingLayout.centerWidth(side: 56, lineWidth: nil) < 56 - 2 * IndicatorMetrics.ringLineWidth(forSide: 56))
        #expect(ProgressRingLayout.centerWidth(side: 2, lineWidth: 4) == 0)
        // The center keeps the inset clear of the stroke on both sides.
        let stroke = IndicatorMetrics.ringLineWidth(forSide: 48)
        #expect(ProgressRingLayout.centerWidth(side: 48, lineWidth: nil) == 48 - 2 * (stroke + IndicatorMetrics.ringCenterInset))
        // A caption ring keeps a smaller inset, so its figure fits whole.
        let small = IndicatorMetrics.ringLineWidth(forSide: 32)
        #expect(ProgressRingLayout.centerWidth(side: 32, lineWidth: nil) == 32 - 2 * (small + IndicatorMetrics.ringCaptionCenterInset))
    }

    @Test func ringStrokeIsProportional() {
        #expect(IndicatorMetrics.ringLineWidth(forSide: 16) == 2)
        #expect(IndicatorMetrics.ringLineWidth(forSide: 40) == 4)
        #expect(IndicatorMetrics.ringLineWidth(forSide: 80) == 8)
    }

    @Test func levelMeterSegmentsAndColors() {
        #expect(LevelMeterLayout.litSegments(level: 0, segments: 24) == 0)
        #expect(LevelMeterLayout.litSegments(level: 0.01, segments: 24) == 1)
        #expect(LevelMeterLayout.litSegments(level: 1, segments: 24) == 24)
        #expect(LevelMeterLayout.color(segment: 0, of: 24) == .green)
        #expect(LevelMeterLayout.color(segment: 19, of: 24) == .yellow)
        #expect(LevelMeterLayout.color(segment: 23, of: 24) == .red)
    }
}

/// How tallies and fractions become week dots and heat strip cells.
struct IndicatorsDayStateTests {
    @Test func fromTallies() {
        #expect(DayState(count: 3, target: 3, isScheduled: true, isPast: true) == .done)
        #expect(DayState(count: 4, target: 3, isScheduled: true, isPast: false) == .done)
        #expect(DayState(count: 1, target: 4, isScheduled: true, isPast: true) == .partial(0.25))
        #expect(DayState(count: 0, target: 1, isScheduled: true, isPast: true) == .missed)
        #expect(DayState(count: 0, target: 1, isScheduled: true, isPast: false) == .open)
        #expect(DayState(count: 0, target: 1, isScheduled: false, isPast: true) == .off)
        // Done on a day off still counts as done.
        #expect(DayState(count: 1, target: 1, isScheduled: false, isPast: true) == .done)
        // A zero target reads as one, so a day can still be done.
        #expect(DayState(count: 1, target: 0, isScheduled: true, isPast: true) == .done)
    }

    @Test func fromFractions() {
        #expect(DayState(fraction: nil) == .off)
        #expect(DayState(fraction: 0) == .missed)
        #expect(DayState(fraction: 0.35) == .partial(0.35))
        #expect(DayState(fraction: 1) == .done)
        #expect(DayState(fraction: 1.5) == .done)
        #expect(DayState(fraction: -1) == .missed)
        #expect(DayState(fraction: .nan) == .missed)
    }

    @Test func threeFillsAndARestDot() {
        #expect(DayState.done.mark == .full)
        #expect(DayState.partial(0.35).mark == .partial)
        #expect(DayState.partial(0.9).mark == .partial)
        #expect(DayState.missed.mark == .empty)
        #expect(DayState.open.mark == .empty)
        #expect(DayState.off.mark == .rest)
        // Out-of-range partials read as their ends.
        #expect(DayState.partial(2).mark == .full)
        #expect(DayState.partial(0).mark == .empty)
        #expect(DayState.partial(-1).mark == .empty)
        // From tallies: one step between empty and done whatever the count.
        #expect(DayState(count: 1, target: 8, isScheduled: true, isPast: true).mark == .partial)
        #expect(DayState(count: 7, target: 8, isScheduled: true, isPast: true).mark == .partial)
        #expect(DayState(count: 0, target: 1, isScheduled: false, isPast: true).mark == .rest)
    }

    @Test func partialReadsBetweenDoneAndTrack() {
        // Dark deepens the tint (never pales it toward white, which read as more than done).
        #expect(IndicatorMetrics.partialDayDarkening > 0 && IndicatorMetrics.partialDayDarkening < 0.5)
        #expect(IndicatorMetrics.partialDaySaturation > 0.5 && IndicatorMetrics.partialDaySaturation <= 1)
        // Light pales it: one step between the track and done.
        #expect(IndicatorMetrics.partialDayOpacity(.light) < 1)
        // A day off keeps its place with a dot smaller than half its cell.
        #expect(IndicatorMetrics.dayOffDotRatio > 0 && IndicatorMetrics.dayOffDotRatio < 0.5)
    }

    @Test func fractionDone() {
        #expect(DayState.done.fraction == 1)
        #expect(DayState.partial(2).fraction == 1)
        #expect(DayState.open.fraction == 0)
    }
}
