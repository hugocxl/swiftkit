import SwiftUI

/// The inspector column: sections one after another with a full-width divider between them, no
/// boxes, every control on one grid (``FieldRow``). App code keeps writing `Form` and
/// `LabeledContent`; a `LabeledContent` in the form draws its label above its control, the one
/// way words label controls in a column.
///
///     Form {
///         InspectorSection("Background") { … }
///     }
///     .formStyle(.inspector)
///
/// With nothing to inspect, show an ``InspectorEmptyState`` instead of the form, not inside it.
///
/// Focus: a Mac window gives its first text field focus when it opens, and in a window with an
/// inspector that is the first value field, which then takes every key press meant for the
/// canvas. Give the window's main content default focus (`.focusable()` with
/// `.defaultFocus($focus, .canvas)`) so the inspector is reached by clicking or tabbing into it.
public struct InspectorFormStyle: FormStyle {
    /// Whether the form brings its own scroll view. Off only where a host already scrolls.
    public var scrolls: Bool

    /// An inspector form that scrolls, or one that sizes to its sections when `scrolls` is false.
    public init(scrolls: Bool = true) {
        self.scrolls = scrolls
    }

    @ViewBuilder
    public func makeBody(configuration: Configuration) -> some View {
        let sections = VStack(alignment: .leading, spacing: 0) {
            // Separators between sections only, so the column never ends on a rule.
            Group(subviews: configuration.content) { subviews in
                ForEach(subviews) { subview in
                    if subview.id != subviews.first?.id {
                        Divider()
                    }
                    subview
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .labeledContentStyle(.inspectorRow)
        .environment(\.inspectorFormSeparatesSections, true)

        if scrolls {
            ScrollView { sections }
        } else {
            sections
        }
    }
}

extension FormStyle where Self == InspectorFormStyle {
    /// The inspector column: a scroll of sections separated by full-width dividers.
    public static var inspector: InspectorFormStyle { InspectorFormStyle() }

    /// The inspector column; `scrolls: false` lets a host that already scrolls size it.
    public static func inspector(scrolls: Bool) -> InspectorFormStyle {
        InspectorFormStyle(scrolls: scrolls)
    }
}

extension EnvironmentValues {
    /// Set by the inspector form, which draws the separators between its sections itself; a
    /// section outside the form draws its own below it.
    @Entry var inspectorFormSeparatesSections = false
}

/// A labeled control in the inspector: the label above in the caption size, secondary
/// (tertiary while disabled), the control under it across the field columns. The same look as a
/// titled ``FieldRow``, so `LabeledContent` and the kit's rows read as one.
public struct InspectorRowStyle: LabeledContentStyle {
    /// The inspector's row style.
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        InspectorRow(configuration: configuration)
    }
}

private struct InspectorRow: View {
    let configuration: LabeledContentStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: FieldMetrics.labelSpacing) {
            configuration.label
                .textRole(.caption)
                .foregroundStyle(isEnabled ? .secondary : .tertiary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            configuration.content
                .textRole(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension LabeledContentStyle where Self == InspectorRowStyle {
    /// A label above its control, on the inspector's grid.
    public static var inspectorRow: InspectorRowStyle { InspectorRowStyle() }
}
