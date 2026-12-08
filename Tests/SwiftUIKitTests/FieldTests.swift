import Foundation
import SwiftUI
import Testing
@testable import SwiftUIKit

// MARK: - Right to left

struct FieldTextAlignmentTests {
    @Test func leftToRightFieldsAlignToTheLeadingEdge() {
        for follows in [true, false] {
            let placement = FieldTextAlignment.placement(in: .leftToRight, followsLayoutDirection: follows)
            #expect(placement.alignment == .leading)
            #expect(placement.layoutDirection == .leftToRight)
        }
    }

    @Test func aFieldThatDoesNotFollowRightToLeftIsAskedForItsTrailingEdge() {
        // A Mac text field keeps its text on the left in a right-to-left layout; laid out left to
        // right and aligned trailing, its figures sit on the right, beside the prefix.
        let placement = FieldTextAlignment.placement(in: .rightToLeft, followsLayoutDirection: false)
        #expect(placement == .init(alignment: .trailing, layoutDirection: .leftToRight))
    }

    @Test func aFieldThatFollowsRightToLeftKeepsLeading() {
        let placement = FieldTextAlignment.placement(in: .rightToLeft, followsLayoutDirection: true)
        #expect(placement == .init(alignment: .leading, layoutDirection: .rightToLeft))
    }

    @Test func theMacFieldDoesNotFollowTheLayoutDirection() {
        #if os(macOS)
        #expect(!FieldTextAlignment.platformFollowsLayoutDirection)
        #else
        #expect(FieldTextAlignment.platformFollowsLayoutDirection)
        #endif
    }
}

// MARK: - Truncation

struct ValueTruncationTests {
    @Test func aValueCanDropItsUnit() {
        let speed = UnitValueFormatStyle(unit: "×", fractionDigits: 2, locale: Locale(identifier: "en_US"))
        #expect(speed.format(1.5) == "1.50×")
        #expect(speed.formatWithoutUnit(1.5) == "1.50")
        let loudness = UnitValueFormatStyle(unit: "LUFS", fractionDigits: 2, locale: Locale(identifier: "en_US"))
        #expect(loudness.formatWithoutUnit(-23.75) == "-23.75")
    }

    @Test func aValueWithoutAUnitIsItsOwnShortForm() {
        let plain = UnitValueFormatStyle(locale: Locale(identifier: "en_US"))
        #expect(plain.formatWithoutUnit(370) == plain.format(370))
    }

    @Test func dropsOnlyTheUnitNotTheScale() {
        let percent = UnitValueFormatStyle(unit: "%", scale: 100, locale: Locale(identifier: "en_US"))
        #expect(percent.formatWithoutUnit(0.38) == "38")
    }
}

// MARK: - Steps

struct FieldStepTests {
    @Test func theDefaultStepIsTheSmallestChangeTheFormatShows() {
        #expect(UnitValueFormatStyle().increment == 1)
        #expect(UnitValueFormatStyle(unit: "%", scale: 100).increment == 0.01)
        #expect(abs(UnitValueFormatStyle(unit: "%", fractionDigits: 1, scale: 100).increment - 0.001) < 1e-12)
        #expect(abs(UnitValueFormatStyle(unit: "×", fractionDigits: 2).increment - 0.01) < 1e-12)
        #expect(UnitValueFormatStyle(scale: 0).increment == 1)
    }

    @Test func numberAndSliderFieldsResolveTheSameStep() {
        let percent = UnitValueFormatStyle(unit: "%", scale: 100)
        #expect(FieldStep.resolve(nil, format: percent) == 0.01)
        #expect(FieldStep.resolve(0.05, format: percent) == 0.05)
        // Zero or nonsense falls back to the format's step.
        #expect(FieldStep.resolve(0, format: percent) == 0.01)
        #expect(FieldStep.resolve(-1, format: percent) == 0.01)
        #expect(FieldStep.resolve(.infinity, format: percent) == 0.01)
    }

    @Test func otherFormatsStepByOne() {
        #expect(FieldStep.resolve(nil, format: FloatingPointFormatStyle<Double>.number) == 1)
    }
}

// MARK: - Commits

/// A value a binding can write from its sendable setter.
private final class TextBox: @unchecked Sendable {
    var value: String
    init(_ value: String) { self.value = value }
    var binding: Binding<String> { Binding(get: { self.value }, set: { self.value = $0 }) }
}

struct TextValueFieldCommitTests {
    @Test func aChangedDraftWritesTheBindingThenCommits() {
        let text = TextBox("Interview A")
        var commits: [String] = []
        let committed = TextValueField.commit(draft: "Interview B", to: text.binding) { commits.append($0) }
        #expect(committed)
        #expect(text.value == "Interview B")
        #expect(commits == ["Interview B"])
    }

    @Test func anUnchangedOrMissingDraftCommitsNothing() {
        let text = TextBox("Interview A")
        var commits = 0
        #expect(!TextValueField.commit(draft: "Interview A", to: text.binding) { _ in commits += 1 })
        #expect(!TextValueField.commit(draft: nil, to: text.binding) { _ in commits += 1 })
        #expect(commits == 0)
        #expect(text.value == "Interview A")
    }
}

struct ColorFieldCommitTests {
    private let red = Color.Resolved(colorSpace: .sRGB, red: 1, green: 0, blue: 0, opacity: 1)
    private let blue = Color.Resolved(colorSpace: .sRGB, red: 0, green: 0, blue: 1, opacity: 1)

    @Test func aPopoverVisitCommitsOnlyWhenTheColorChanged() {
        #expect(ColorField.popoverChanged(from: red, to: blue))
        #expect(!ColorField.popoverChanged(from: red, to: red))
        #expect(!ColorField.popoverChanged(from: nil, to: blue))
    }

    @Test func aRoundTripAHairOffIsNoChange() {
        let nearlyRed = Color.Resolved(colorSpace: .sRGB, red: 0.9999, green: 0, blue: 0, opacity: 1)
        #expect(!ColorField.popoverChanged(from: red, to: nearlyRed))
    }
}

// MARK: - Metrics

struct FieldGeometryTests {
    @Test func aGalleryPreviewTakesThePrefixSlot() {
        #expect(InspectorMetrics.Control.galleryPreviewSize.width == FieldMetrics.prefixWidth)
        #expect(InspectorMetrics.Control.galleryPreviewSize.height == FieldMetrics.prefixWidth)
    }

    @Test func theConstraintsLayerIsLandscapeAndFitsTheBox() {
        let layer = InspectorMetrics.Control.constraintsLayerSize
        let box = FieldMetrics.height * 2 + FieldMetrics.rowGap
        #expect(layer.width > layer.height)
        #expect(layer.height < box)
        #expect(InspectorMetrics.Control.constraintsPinnedThickness > InspectorMetrics.Control.constraintsLineThickness)
    }

    @Test func oneCompactNumberWidth() {
        #expect(FieldMetrics.compactFieldWidth > FieldMetrics.height * 2)
    }
}
