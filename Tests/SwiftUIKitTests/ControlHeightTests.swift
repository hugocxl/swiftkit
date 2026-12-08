#if canImport(AppKit)
import AppKit
import SwiftUI
import Testing
@testable import SwiftUIKit

/// Every control on the grid is one field high, laid out for real: a drift in a control's
/// padding, font or frame shows here before it shows in a panel. Multi-row controls are whole
/// rows of the grid (``FieldMetrics/height(rows:)``).
@MainActor
@Suite("Control heights")
struct ControlHeightTests {
    /// The height a view takes in a column `width` points wide.
    private func height(_ view: some View, width: CGFloat = 240) -> CGFloat {
        let host = NSHostingController(rootView: view.frame(width: width))
        return host.sizeThatFits(in: CGSize(width: width, height: 1000)).height
    }

    private enum Option: Hashable { case a, b, c }

    @Test func fieldsAreOneFieldHigh() {
        let h = FieldMetrics.height
        #expect(height(NumberField("X", prefix: "X", value: .constant(10))) == h)
        #expect(height(NumberField("Speed", value: .constant(1)) { Button("1×") {} }) == h)
        #expect(height(TextValueField("Name", text: .constant("Interview A"))) == h)
        #expect(height(DropdownField("Blend", prefix: .symbol("drop"), value: "Normal") { Button("Normal") {} }) == h)
        #expect(height(ColorField("Fill", selection: .constant(.blue))) == h)
        #expect(height(GalleryButton("Look", value: "Warm", action: {})) == h)
    }

    @Test func buttonsAndSegmentsAreOneFieldHigh() {
        let h = FieldMetrics.height
        #expect(height(IconButton("Reset", systemImage: "arrow.counterclockwise", action: {})) == h)
        #expect(height(IconToggle("Link", systemImage: "link", isOn: .constant(true))) == h)
        #expect(height(Button("Fit", systemImage: "rectangle") {}.buttonStyle(.field)) == h)
        #expect(
            height(
                IconSegmentedControl(
                    "Direction", selection: .constant(Option.a), options: [.a, .b, .c],
                    optionTitle: { _ in Text(verbatim: "") }, systemImage: { _ in "arrow.down" })) == h)
        #expect(
            height(
                IconSegmentedControl(
                    "Corners", selection: .constant(Option.a), options: [.a, .b, .c],
                    optionTitle: { _ in Text(verbatim: "") }, glyph: { _ in .cornerRounded })) == h)
    }

    @Test func compactButtonsFitASidebarRow() {
        let compact = height(Button("Move") {}.buttonStyle(.field).controlSize(.small))
        #expect(compact == FieldMetrics.compactHeight)
        #expect(compact == SidebarMetrics.rowContentHeight)
    }

    @Test func rowsAreOneFieldHigh() {
        let h = FieldMetrics.height
        #expect(height(SliderField("Opacity", prefix: .symbol("checkerboard.rectangle"), value: .constant(0.5), in: 0...1)) == h)
        #expect(height(Toggle("Clip Content", isOn: .constant(true)).toggleStyle(FieldCheckboxToggleStyle())) == h)
        #expect(height(FieldRow { NumberField("X", prefix: "X", value: .constant(1)); NumberField("Y", prefix: "Y", value: .constant(2)) }) == h)
    }

    @Test func multiRowControlsAreWholeRows() {
        let two = FieldMetrics.height(rows: 2)
        #expect(height(AlignmentGrid("Position", selection: .constant(.center))) == two)
        #expect(height(ConstraintsBox("Constraints", selection: .constant([.leading, .top]))) == two)
        #expect(height(TextValueField("Note", text: .constant("One line"), axis: .vertical)) == two)
    }
}
#endif
