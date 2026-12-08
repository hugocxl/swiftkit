import Foundation
import SwiftUI
import Testing
@testable import SwiftUIKit

private let english = Locale(identifier: "en_US")

@Suite("UnitValueFormatStyle")
struct UnitValueFormatStyleTests {
    @Test(arguments: [
        (UnitValueFormatStyle(unit: "%", scale: 100, locale: english), 0.38, "38%"),
        (UnitValueFormatStyle(unit: "°", locale: english), 45.0, "45°"),
        (UnitValueFormatStyle(unit: "×", fractionDigits: 1, locale: english), 1.5, "1.5×"),
        (UnitValueFormatStyle(unit: "px", locale: english), 120.0, "120 px"),
        (UnitValueFormatStyle(locale: english), 7.0, "7"),
        (UnitValueFormatStyle(unit: "dB", fractionDigits: 1, locale: english), -12.24, "-12.2 dB"),
    ])
    func formats(style: UnitValueFormatStyle, value: Double, expected: String) {
        #expect(style.format(value) == expected)
    }

    @Test func noNegativeZero() {
        let style = UnitValueFormatStyle(unit: "°", locale: english)
        #expect(style.format(-0.2) == "0°")
    }

    @Test func noGrouping() {
        #expect(UnitValueFormatStyle(unit: "px", locale: english).format(1920) == "1920 px")
    }

    @Test(arguments: [
        (UnitValueFormatStyle(unit: "%", scale: 100, locale: english), 0.38),
        (UnitValueFormatStyle(unit: "°", locale: english), -90.0),
        (UnitValueFormatStyle(unit: "×", fractionDigits: 1, locale: english), 2.5),
        (UnitValueFormatStyle(unit: "px", locale: english), 64.0),
    ])
    func roundTrips(style: UnitValueFormatStyle, value: Double) throws {
        let parsed = try style.parseStrategy.parse(style.format(value))
        #expect(abs(parsed - value) < 1e-9)
    }

    @Test(arguments: [
        ("38", 0.38), ("38%", 0.38), (" 38 % ", 0.38), ("12,5%", 0.125), ("\u{2212}10%", -0.1),
    ])
    func parsesPercentInput(input: String, expected: Double) throws {
        let parsed = try UnitValueFormatStyle.value(unit: "%", scale: 100).parseStrategy.parse(input)
        #expect(abs(parsed - expected) < 1e-9)
    }

    @Test(arguments: ["1.5", "1.5×", "1,5x", "1.5 ×"])
    func parsesScaleWithOrWithoutUnit(input: String) throws {
        #expect(try UnitValueFormatStyle.value(unit: "×", fractionDigits: 1).parseStrategy.parse(input) == 1.5)
    }

    @Test func zeroScaleDoesNotDivide() throws {
        #expect(try UnitValueFormatStyle.Strategy(scale: 0).parse("4") == 4)
    }

    @Test(arguments: ["", "px", "abc", "--"])
    func rejectsTextWithoutANumber(input: String) {
        #expect(throws: (any Error).self) {
            try UnitValueFormatStyle.value(unit: "px").parseStrategy.parse(input)
        }
    }
}

@Suite("SliderMath")
struct SliderMathTests {
    @Test func clampsIntoRange() {
        #expect(SliderMath.clamp(-3, to: 0...1) == 0)
        #expect(SliderMath.clamp(7, to: 0...1) == 1)
        #expect(SliderMath.clamp(0.4, to: 0...1) == 0.4)
        #expect(SliderMath.clamp(.nan, to: 2...5) == 2)
    }

    @Test func snapsToStepsFromTheRangeStart() {
        #expect(SliderMath.snap(37.4, step: 1, in: 0...200) == 37)
        #expect(SliderMath.snap(37.6, step: 1, in: 0...200) == 38)
        #expect(abs(SliderMath.snap(0.93, step: 0.05, in: 0.6...1.6) - 0.95) < 1e-9)
        // Steps count from 1, not 0: 1, 4, 7, 10.
        #expect(SliderMath.snap(5, step: 3, in: 1...10) == 4)
    }

    @Test func snappingStaysInRange() {
        #expect(SliderMath.snap(9.9, step: 4, in: 0...10) == 8)
        #expect(SliderMath.snap(-5, step: 1, in: 0...10) == 0)
    }

    @Test func zeroStepIsContinuous() {
        #expect(SliderMath.snap(0.123, step: 0, in: 0...1) == 0.123)
        #expect(SliderMath.snap(2, step: 0, in: 0...1) == 1)
    }
}

@Suite("AnchorPosition")
struct AnchorPositionTests {
    @Test func nineDistinctPoints() {
        #expect(AnchorPosition.allCases.count == 9)
        #expect(Set(AnchorPosition.allCases.map(\.unitPoint.x)).count == 3)
        #expect(Set(AnchorPosition.allCases.map { String(localized: $0.title) }).count == 9)
    }

    @Test func rowsAndColumnsRoundTrip() {
        for point in AnchorPosition.allCases {
            #expect(AnchorPosition(row: point.row, column: point.column) == point)
        }
        #expect(AnchorPosition(row: 3, column: 0) == nil)
        #expect(AnchorPosition(row: 0, column: -1) == nil)
    }

    @Test func unitPointsMatchTheGrid() {
        #expect(AnchorPosition.topLeading.unitPoint == .topLeading)
        #expect(AnchorPosition.center.unitPoint == .center)
        #expect(AnchorPosition.bottomTrailing.unitPoint == .bottomTrailing)
        #expect(AnchorPosition.trailing.unitPoint == .trailing)
        #expect(AnchorPosition.bottom.alignment == .bottom)
        #expect(AnchorPosition.topLeading.alignment == .topLeading)
    }
}

@Suite("SliderField commits")
struct SliderFieldCommitTests {
    @Test func unchangedTypedValueCommitsNothing() {
        #expect(SliderMath.typedEdit(0.5, current: 0.5, in: 0...1) == nil)
    }

    @Test func changedTypedValueCommitsClamped() {
        #expect(SliderMath.typedEdit(0.7, current: 0.5, in: 0...1) == 0.7)
        #expect(SliderMath.typedEdit(4, current: 0.5, in: 0...1) == 1)
    }

    @Test func typingPastTheEdgeOfAValueAlreadyThereCommitsNothing() {
        #expect(SliderMath.typedEdit(9, current: 1, in: 0...1) == nil)
        #expect(SliderMath.typedEdit(.nan, current: 0, in: 0...1) == nil)
    }
}

@Suite("ColorMatch")
struct ColorMatchTests {
    @Test func sameComponentsMatch() {
        let red = Color.Resolved(red: 1, green: 0.23, blue: 0.19)
        #expect(ColorMatch.matches(red, red))
    }

    @Test func aRoundTripAHairOffStillMatches() {
        let palette = Color.Resolved(red: 1, green: 0.8, blue: 0)
        let picked = Color.Resolved(red: 0.9995, green: 0.8012, blue: 0.0008)
        #expect(ColorMatch.matches(palette, picked))
    }

    @Test func differentColorsAndOpacitiesDoNotMatch() {
        let yellow = Color.Resolved(red: 1, green: 0.8, blue: 0)
        #expect(!ColorMatch.matches(yellow, Color.Resolved(red: 1, green: 0.6, blue: 0)))
        #expect(!ColorMatch.matches(yellow, Color.Resolved(red: 1, green: 0.8, blue: 0, opacity: 0.5)))
    }

    @Test @MainActor func aColorMatchesItselfResolvedInAnEnvironment() {
        let environment = EnvironmentValues()
        #expect(ColorMatch.matches(Color.orange.resolve(in: environment), Color.orange.resolve(in: environment)))
        #expect(!ColorMatch.matches(Color.orange.resolve(in: environment), Color.blue.resolve(in: environment)))
    }
}

@Suite("GridNavigation")
struct GridNavigationTests {
    @Test func arrowsMoveAcrossAndDown() {
        #expect(GridNavigation.index(after: .right, from: 0, count: 9, columns: 3, isRightToLeft: false) == 1)
        #expect(GridNavigation.index(after: .down, from: 1, count: 9, columns: 3, isRightToLeft: false) == 4)
        #expect(GridNavigation.index(after: .up, from: 4, count: 9, columns: 3, isRightToLeft: false) == 1)
        #expect(GridNavigation.index(after: .left, from: 3, count: 9, columns: 3, isRightToLeft: false) == 2)
    }

    @Test func edgesStayPut() {
        #expect(GridNavigation.index(after: .up, from: 1, count: 9, columns: 3, isRightToLeft: false) == 1)
        #expect(GridNavigation.index(after: .down, from: 7, count: 9, columns: 3, isRightToLeft: false) == 7)
        #expect(GridNavigation.index(after: .right, from: 8, count: 9, columns: 3, isRightToLeft: false) == 8)
        #expect(GridNavigation.index(after: .down, from: 4, count: 6, columns: 4, isRightToLeft: false) == 4)
    }

    @Test func rightToLeftFlipsLeftAndRight() {
        #expect(GridNavigation.index(after: .left, from: 0, count: 9, columns: 3, isRightToLeft: true) == 1)
        #expect(GridNavigation.index(after: .right, from: 1, count: 9, columns: 3, isRightToLeft: true) == 0)
    }

    @Test func nothingSelectedPicksTheFirst() {
        #expect(GridNavigation.index(after: .down, from: nil, count: 4, columns: 2, isRightToLeft: false) == 0)
        #expect(GridNavigation.index(after: .down, from: nil, count: 0, columns: 2, isRightToLeft: false) == nil)
    }
}

@Suite("AnchorPosition titles")
struct AnchorPositionTitleTests {
    private func english(_ point: AnchorPosition) -> String {
        var title = point.title
        title.locale = Locale(identifier: "en")
        return String(localized: title)
    }

    @Test func titlesFollowTheLayoutDirection() {
        #expect(english(.topLeading) == "Top Leading")
        #expect(english(.trailing) == "Trailing")
        #expect(english(.bottomTrailing) == "Bottom Trailing")
        for point in AnchorPosition.allCases {
            #expect(!english(point).contains("Left") && !english(point).contains("Right"))
        }
    }
}

@Suite("NumberFieldMath")
struct NumberFieldMathTests {
    private let percent = UnitValueFormatStyle(unit: "%", scale: 100, locale: Locale(identifier: "en_US"))

    private func parse(_ text: String) -> Double? { try? percent.parseStrategy.parse(text) }

    @Test func typedValuesParseWithOrWithoutTheirUnitAndClamp() {
        #expect(NumberFieldMath.typedValue("40", shown: "38%", current: 0.38, in: 0...1, parse: parse) == 0.4)
        #expect(NumberFieldMath.typedValue("40 %", shown: "38%", current: 0.38, in: 0...1, parse: parse) == 0.4)
        #expect(NumberFieldMath.typedValue("250", shown: "38%", current: 0.38, in: 0...1, parse: parse) == 1)
    }

    @Test func onlyChangedValuesCommit() {
        // No draft, the value as shown, text that isn't a number, or the same value: nothing.
        #expect(NumberFieldMath.typedValue(nil, shown: "38%", current: 0.38, in: 0...1, parse: parse) == nil)
        #expect(NumberFieldMath.typedValue(" 38% ", shown: "38%", current: 0.38, in: 0...1, parse: parse) == nil)
        #expect(NumberFieldMath.typedValue("abc", shown: "38%", current: 0.38, in: 0...1, parse: parse) == nil)
        #expect(NumberFieldMath.typedValue("100", shown: "100%", current: 1, in: 0...1, parse: parse) == nil)
        #expect(NumberFieldMath.typedValue("120", shown: "100%", current: 1, in: 0...1, parse: parse) == nil)
    }

    @Test func stepsMoveByTheStepAndClamp() {
        #expect(NumberFieldMath.stepped(10, by: 1, step: 1, in: 0...100) == 11)
        #expect(NumberFieldMath.stepped(10, by: -10, step: 1, in: 0...100) == 0)
        #expect(NumberFieldMath.stepped(0.3, by: 1, step: 0.1, in: 0...1) == 0.4)
        #expect(NumberFieldMath.stepped(99, by: 10, step: 1, in: 0...100) == 100)
        // A step of 0 moves by one.
        #expect(NumberFieldMath.stepped(5, by: 1, step: 0, in: 0...10) == 6)
    }

    @Test func steppingLeavesNoFloatingPointDust() {
        #expect(NumberFieldMath.stepped(0.1, by: 2, step: 0.1, in: 0...1) == 0.3)
        #expect(NumberFieldMath.stepped(1.15, by: 1, step: 0.05, in: 0...10) == 1.2)
    }

    @Test func scrubbingTakesAStepEveryFewPoints() {
        let points = FieldMetrics.scrubPointsPerStep
        #expect(NumberFieldMath.scrubbed(from: 10, translation: points * 5, step: 1, multiplier: 1, in: 0...100) == 15)
        #expect(NumberFieldMath.scrubbed(from: 10, translation: -points * 3, step: 1, multiplier: 1, in: 0...100) == 7)
        // Less than a step's worth of points doesn't move.
        #expect(NumberFieldMath.scrubbed(from: 10, translation: points * 0.9, step: 1, multiplier: 1, in: 0...100) == 10)
        // Shift scrubs ten steps at a time, still clamped.
        #expect(NumberFieldMath.scrubbed(from: 10, translation: points * 2, step: 1, multiplier: 10, in: 0...100) == 30)
        #expect(NumberFieldMath.scrubbed(from: 95, translation: points * 2, step: 1, multiplier: 10, in: 0...100) == 100)
    }

    @Test func aScrubCommitsOnceAndOnlyWhenItMoved() {
        #expect(NumberFieldMath.change(from: 10, to: 18) == 18)
        #expect(NumberFieldMath.change(from: 10, to: 10) == nil)
        #expect(NumberFieldMath.change(from: nil, to: 10) == nil)
    }
}

@Suite("PillSlider math")
struct PillSliderMathTests {
    @Test func bipolarRangesMarkZero() {
        #expect(SliderMath.isBipolar(-1...1))
        #expect(!SliderMath.isBipolar(0...1))
        #expect(SliderMath.detent(nil, in: -2...2) == 0)
        #expect(SliderMath.detent(nil, in: 0.1...4) == nil)
        #expect(SliderMath.detent(0.5, in: 0...1) == 0.5)
        #expect(SliderMath.detent(3, in: 0...1) == nil)
    }

    @Test func fractionsAndPositionsRoundTrip() {
        #expect(SliderMath.fraction(0.5, in: 0...1) == 0.5)
        #expect(SliderMath.fraction(7, in: 0...1) == 1)
        #expect(SliderMath.fraction(1, in: 1...1) == 0)
        #expect(SliderMath.value(at: 50, travel: 100, in: 0...200, step: 1, detent: nil, detentSnap: 4) == 100)
        #expect(SliderMath.value(at: -20, travel: 100, in: 0...200, step: 1, detent: nil, detentSnap: 4) == 0)
    }

    @Test func dragsNearADetentSettleOnIt() {
        #expect(SliderMath.value(at: 51, travel: 100, in: 0...1, step: 0, detent: 0.5, detentSnap: 4) == 0.5)
        #expect(SliderMath.value(at: 70, travel: 100, in: 0...1, step: 0, detent: 0.5, detentSnap: 4) == 0.7)
        #expect(SliderMath.value(at: 52, travel: 100, in: -1...1, step: 0, detent: SliderMath.detent(nil, in: -1...1), detentSnap: 4) == 0)
        #expect(SliderMath.value(at: 60, travel: 100, in: -1...1, step: 0, detent: SliderMath.detent(nil, in: -1...1), detentSnap: 4) > 0)
    }
}

@Suite("ColorHex")
struct ColorHexTests {
    @Test func formatsSixUppercaseDigits() {
        #expect(ColorHex.format(Color.Resolved(red: 1, green: 0.5, blue: 0)) == "FF8000")
        #expect(ColorHex.format(Color.Resolved(red: 0, green: 0, blue: 0)) == "000000")
    }

    @Test func parsesSixOrThreeDigitsWithOrWithoutHash() throws {
        let six = try #require(ColorHex.parse("#FF8000"))
        #expect(six.red == 1 && six.blue == 0 && abs(six.green - 128 / 255) < 1e-6)
        let three = try #require(ColorHex.parse(" fa0 "))
        #expect(three.red == 1 && abs(three.green - 170 / 255) < 1e-6 && three.blue == 0)
    }

    @Test(arguments: ["", "#12", "GGGGGG", "+FFFFF", "1234567"])
    func rejectsAnythingElse(text: String) {
        #expect(ColorHex.parse(text) == nil)
    }
}
