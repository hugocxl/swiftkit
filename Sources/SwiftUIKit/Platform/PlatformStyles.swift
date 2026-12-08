import SwiftUI

// The only file family allowed to branch on platform. Components call these modifiers and stay
// free of `#if os(...)`, so iOS and iPadOS get a sensible equivalent of every Mac idiom.

extension View {
    /// A toggle drawn as a checkbox on the Mac and as a switch on iOS and iPadOS, where
    /// checkboxes don't exist.
    @ViewBuilder
    public func checkboxToggleStyle() -> some View {
        #if os(macOS)
        toggleStyle(FieldCheckboxToggleStyle())
        #else
        toggleStyle(.switch)
        #endif
    }

    /// Runs `action` while a pointer hovers the view. A no-op where there is no pointer, so
    /// hover is only ever a hint, never the one way to reach something.
    public func onPointerHover(_ action: @escaping (Bool) -> Void) -> some View {
        onHover(perform: action)
    }

    /// The pointer of a handle dragged sideways to change a value (a field's prefix): the
    /// column-resize arrows on the Mac; nothing where there is no pointer.
    @ViewBuilder
    public func scrubPointer() -> some View {
        #if os(macOS)
        pointerStyle(.columnResize)
        #else
        self
        #endif
    }

    /// Runs `action` when Shift goes down or up while the view is in a key window: the Mac's
    /// modifier for coarser steps. Nothing on iOS, where a scrub has no Shift.
    @ViewBuilder
    public func onShiftKeyChanged(_ action: @escaping (Bool) -> Void) -> some View {
        #if os(macOS)
        onModifierKeysChanged(mask: .shift) { _, keys in action(keys.contains(.shift)) }
        #else
        self
        #endif
    }
}

extension View {
    /// A toggle drawn as a checkbox before its label on the Mac, for options whose label is a
    /// sentence (``ToggleTitle``), and as a switch on iOS and iPadOS, where checkboxes don't exist.
    ///
    /// Inside a labeled-content style such as the inspector's rows, a Mac checkbox otherwise moves
    /// its label into the label column; this keeps the label beside the box.
    @ViewBuilder
    public func leadingCheckboxToggleStyle() -> some View {
        #if os(macOS)
        toggleStyle(FieldCheckboxToggleStyle())
        #else
        toggleStyle(.switch)
        #endif
    }
}


extension View {
    /// Runs `action` when Escape is pressed while the view (a text field) has focus: the Mac's
    /// cancel command, and a hardware keyboard's Escape on iPad.
    @ViewBuilder
    public func onEscapeKey(_ action: @escaping () -> Void) -> some View {
        #if os(macOS)
        onExitCommand(perform: action)
        #else
        onKeyPress(.escape) {
            action()
            return .handled
        }
        #endif
    }
}

/// Values that differ by platform, read by Foundations so components never branch.
enum PlatformDefaults {
    /// How much further a sidebar list's section header reaches than its rows: the Mac leaves
    /// room past the rows' selection inset for the header's Show/Hide control.
    static var sidebarHeaderTrailingInset: CGFloat {
        #if os(macOS)
        10
        #else
        0
        #endif
    }

    /// The vertical inset a sidebar list puts above and below a row's content: measured on
    /// macOS 26 `List(.sidebar)`, 4 pt. iOS rows keep the system's least height around theirs.
    static var sidebarRowVerticalInset: CGFloat {
        #if os(macOS)
        4
        #else
        0
        #endif
    }

    /// How far a sidebar row's badge ends before the row's own content edge: the Mac's badge
    /// keeps a little room from the selection's edge.
    static var sidebarBadgeTrailingInset: CGFloat {
        #if os(macOS)
        4
        #else
        0
        #endif
    }
}

// MARK: - Fields

/// Where an editable field's text sits, so its figures start beside the field's prefix in either
/// layout direction.
///
/// A Mac text field (AppKit's) always lays its text out left to right: in a right-to-left layout
/// SwiftUI turns `.leading` into the field's left, and `.trailing` too. So there the field is laid
/// out left to right and asked for its trailing (right) edge, the side of the prefix. iOS's
/// field follows the layout direction itself.
enum FieldTextAlignment {
    /// How a field lays out its text: the alignment, and the direction to lay it out in.
    struct Placement: Equatable {
        var alignment: TextAlignment
        var layoutDirection: LayoutDirection
    }

    /// Whether the platform's text field follows a right-to-left layout by itself.
    static var platformFollowsLayoutDirection: Bool {
        #if os(macOS)
        false
        #else
        true
        #endif
    }

    /// The placement that puts a field's text beside its prefix in `direction`.
    static func placement(in direction: LayoutDirection) -> Placement {
        placement(in: direction, followsLayoutDirection: platformFollowsLayoutDirection)
    }

    /// The placement for a text field that does or doesn't follow the layout direction itself.
    static func placement(in direction: LayoutDirection, followsLayoutDirection: Bool) -> Placement {
        if direction == .rightToLeft, !followsLayoutDirection {
            return Placement(alignment: .trailing, layoutDirection: .leftToRight)
        }
        return Placement(alignment: .leading, layoutDirection: direction)
    }
}

extension View {
    /// Places an editable field's text beside the field's prefix in the current layout direction
    /// (`direction`, read by the caller from the environment).
    func fieldTextPlacement(_ direction: LayoutDirection) -> some View {
        let placement = FieldTextAlignment.placement(in: direction)
        return multilineTextAlignment(placement.alignment)
            .environment(\.layoutDirection, placement.layoutDirection)
    }

    /// A toggle drawn as the field-language checkbox before its label on the Mac
    /// (``FieldCheckboxToggleStyle``), and as a switch on iOS and iPadOS, where checkboxes don't
    /// exist.
    @ViewBuilder
    func fieldCheckboxToggleStyle() -> some View {
        #if os(macOS)
        toggleStyle(FieldCheckboxToggleStyle())
        #else
        toggleStyle(.switch)
        #endif
    }
}
