import SwiftUI
import Testing
@testable import SwiftUIKit

@Suite("TextValueField")
struct TextValueFieldTests {
    @Test func commitsOnlyChangedDrafts() {
        #expect(TextValueField.edit(draft: nil, committed: "Intro") == nil)
        #expect(TextValueField.edit(draft: "Intro", committed: "Intro") == nil)
        #expect(TextValueField.edit(draft: "Outro", committed: "Intro") == "Outro")
        #expect(TextValueField.edit(draft: "", committed: "Intro") == "")
    }
}

@Suite("InspectorMessage")
struct InspectorMessageTests {
    @Test func everyKindHasItsOwnSymbol() {
        let symbols = InspectorMessage.Kind.allCases.map(\.systemImage)
        #expect(Set(symbols).count == InspectorMessage.Kind.allCases.count)
    }

    @Test func messagesUseFilledSymbols() {
        for kind in InspectorMessage.Kind.allCases {
            #expect(kind.systemImage.hasSuffix(".fill"))
        }
    }
}

@Suite("Field grid metrics")
struct FieldMetricsTests {
    @Test func fieldsAreTwentyEightPointsTall() {
        #expect(FieldMetrics.height == 28)
    }

    @Test func accessoryColumnAndIconButtonsMatchTheFieldHeight() {
        #expect(FieldMetrics.accessoryWidth == FieldMetrics.height)
        #expect(FieldMetrics.iconButtonSize == FieldMetrics.height)
        #expect(FieldMetrics.accessoryGutter == FieldMetrics.height + FieldMetrics.columnGap)
    }

    @Test func segmentCornersRunParallelToTheField() {
        #expect(FieldMetrics.segmentRadius + FieldMetrics.segmentInset == FieldMetrics.radius)
    }

    @Test func barsAreAFieldAndItsPadding() {
        #expect(InspectorMetrics.barHeight == FieldMetrics.height + 2 * Spacing.small)
    }

    @Test func sliderThumbAndTrackFitTheRow() {
        #expect(FieldMetrics.sliderThumbDiameter < FieldMetrics.height)
        #expect(FieldMetrics.sliderThumbDiameter == FieldMetrics.sliderTrackHeight)
        #expect(FieldMetrics.compactFieldWidth > FieldMetrics.height)
    }
}

@Suite("IconActionGroup")
struct IconActionGroupTests {
    @Test func innerEdgesJoinOuterEdgesStayRound() {
        #expect(IconActionGroup<EmptyView>.joins(index: 0, count: 1) == [])
        #expect(IconActionGroup<EmptyView>.joins(index: 0, count: 3) == [.trailing])
        #expect(IconActionGroup<EmptyView>.joins(index: 1, count: 3) == [.leading, .trailing])
        #expect(IconActionGroup<EmptyView>.joins(index: 2, count: 3) == [.leading])
    }
}
