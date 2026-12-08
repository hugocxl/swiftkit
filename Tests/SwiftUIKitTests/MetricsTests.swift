import Testing
@testable import SwiftUIKit

@Test func hitAreasAreAtLeastAFieldsPrefixWide() {
    #expect(HitArea.minimum >= FieldMetrics.prefixWidth)
}

@Test func radiusFollowsHeight() {
    #expect(Radius.forHeight(IndicatorMetrics.levelMeterHeight) == Radius.mark)
    #expect(Radius.forHeight(20) == Radius.small)
    #expect(Radius.forHeight(FieldMetrics.height) == FieldMetrics.radius)
}

@Test func emptyAddableSectionIsFortyEightPointsTall() {
    let height = InspectorMetrics.sectionTopPadding * 2 + FieldMetrics.height
    #expect(height == 48)
    #expect(InspectorMetrics.sectionSpacing > InspectorMetrics.rowSpacing)
}

@Test func sectionRhythmMatchesTheReference() {
    // 18 pt under the last row, as Figma's panel leaves; a headerless section mirrors it on top.
    #expect(InspectorMetrics.sectionBottomPadding == 18)
    #expect(InspectorMetrics.untitledSectionTopPadding == InspectorMetrics.sectionBottomPadding)
}

@Test func multiRowControlsAreWholeRowsOnTheGrid() {
    #expect(FieldMetrics.height(rows: 1) == FieldMetrics.height)
    #expect(FieldMetrics.height(rows: 2) == 64)
    #expect(FieldMetrics.height(rows: 3) == 100)
    #expect(InspectorMetrics.Control.constraintsLayerSize.height < FieldMetrics.height(rows: 2))
}

@Test func heatStripShowsOnlyWholeWeeksAtLeastSquare() {
    let month = [DayState](repeating: .done, count: 28)
    // Room for 20 square cells: the newest two whole weeks.
    let width = 20 * IndicatorMetrics.heatStripHeight + 19 * IndicatorMetrics.heatStripGap
    let shown = HeatStrip.visibleStates(month, width: width, cellHeight: IndicatorMetrics.heatStripHeight, gap: IndicatorMetrics.heatStripGap)
    #expect(shown.count == 14)
    // A single week always shows whole.
    let week = [DayState](repeating: .open, count: 7)
    #expect(HeatStrip.visibleStates(week, width: 20, cellHeight: 12, gap: 2).count == 7)
}

@Test func heatStripWeekTooNarrowShrinksToSquares() {
    // Wide enough: cells as wide as the room, at the strip's height.
    let wide = HeatStrip.cellSize(count: 7, width: 110, height: 12, gap: 2)
    #expect(wide.height == 12 && wide.width >= 12)
    // A 260 pt column's habit week beside its tally: smaller squares, never pills.
    let narrow = HeatStrip.cellSize(count: 7, width: 68, height: 12, gap: 2)
    #expect(narrow.width == narrow.height)
    #expect(narrow.width == 8)
}
