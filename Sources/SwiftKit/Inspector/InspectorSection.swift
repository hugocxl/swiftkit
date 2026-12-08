import SwiftUI

/// One section of an inspector: a header (title, quiet detail, icon actions, on/off eye toggle), its
/// rows on the control grid, its actions and an explanatory footer. Sections never collapse and
/// draw no box: in an inspector form, a full-width divider separates one from the next; a
/// section used on its own draws one below itself.
///
///     InspectorSection("Shadow", isOn: $shadow, isDefault: opacity == 0.5, onReset: resetShadow) {
///         SliderField("Opacity", value: $opacity, in: 0...1, format: .value(unit: "%", scale: 100))
///     } accessory: {
///         IconButton("Shadow Styles", systemImage: "square.stack") { … }
///     } actions: {
///         Button("Copy Shadow") { … }
///     } footer: {
///         Text("Shadows are drawn under the window.")
///     }
///
/// The header's trailing controls are bare icon buttons, right-aligned so the last one always
/// lands in the rows' accessory column: reset (only while the section differs from its defaults,
/// leading the run so nothing else moves when it shows), `accessory` (icon buttons and
/// toggles), the add button, then the on/off toggle.
///
/// - On/off (`isOn:`): a bare eye, primary while on, a crossed-out secondary eye while off; no
///   wash (the wash is for mode toggles). Rows stay while off, disabled by the section, so a
///   section never changes height when it is switched.
/// - Empty and addable (`onAdd:` with empty content, `InspectorSection("Fill", onAdd: add) {}`):
///   the title goes secondary beside a "+" and the section has no body, as a design tool's Fill
///   or Effects before one is added.
/// - Rows: put ``FieldRow``s, ``SliderField``s, ``InspectorValueRow``s and the like straight in;
///   the section reserves the accessory column so they all end on one line.
/// - Actions: buttons below the rows on the grid, drawn as field buttons: one spans the row,
///   two share it.
/// - Footer: explanatory text below everything, in the label style. Never above the rows.
public struct InspectorSection<Content: View, Accessory: View, Actions: View, Footer: View>: View {
    private let title: Text?
    private let detail: Text?
    private let isOn: Binding<Bool>?
    private let canToggle: Bool
    private let isDefault: Bool
    private let onReset: (() -> Void)?
    private let onAdd: (() -> Void)?
    private let content: Content
    private let accessory: Accessory
    private let actions: Actions
    private let footer: Footer
    @Environment(\.inspectorFormSeparatesSections) private var formSeparatesSections
    @Environment(\.isEnabled) private var isEnabled
    /// Whether a row uses the accessory column, so the section keeps it on every row.
    @State private var reservesAccessoryColumn = false

    /// A section titled with a localized key, or untitled when `title` is nil.
    ///
    /// - Parameters:
    ///   - detail: A quiet figure at the header's trailing end ("3 of 4 on track").
    ///   - isOn: Whether the section is on, drawn as an eye toggle; nil for sections always on.
    ///   - canToggle: Whether the toggle can be used now; while it can't (before an analysis
    ///     ran), the rows stay enabled, since they are what makes the section possible.
    ///   - isDefault: Whether the section holds its defaults; reset shows only while it doesn't.
    ///   - onReset: Puts the section back to its defaults; nil leaves reset out.
    ///   - onAdd: Adds an item (a fill, an effect); draws a "+" in the header. With no content,
    ///     the section is an empty, addable one.
    ///   - accessory: Icon buttons and toggles at the header's trailing end.
    ///   - actions: Buttons below the rows, as field buttons on the grid.
    ///   - footer: Explanatory text below everything.
    public init(
        _ title: LocalizedStringKey? = nil,
        detail: LocalizedStringKey? = nil,
        isOn: Binding<Bool>? = nil,
        canToggle: Bool = true,
        isDefault: Bool = true,
        onReset: (() -> Void)? = nil,
        onAdd: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() },
        @ViewBuilder actions: () -> Actions = { EmptyView() },
        @ViewBuilder footer: () -> Footer = { EmptyView() }
    ) {
        self.init(
            title: title.map { Text($0) }, detail: detail.map { Text($0) }, isOn: isOn,
            canToggle: canToggle, isDefault: isDefault, onReset: onReset, onAdd: onAdd,
            content: content(), accessory: accessory(), actions: actions(), footer: footer())
    }

    /// A section titled with a string shown as is, such as a name from the document.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        detail: String? = nil,
        isOn: Binding<Bool>? = nil,
        canToggle: Bool = true,
        isDefault: Bool = true,
        onReset: (() -> Void)? = nil,
        onAdd: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() },
        @ViewBuilder actions: () -> Actions = { EmptyView() },
        @ViewBuilder footer: () -> Footer = { EmptyView() }
    ) {
        self.init(
            title: Text(title), detail: detail.map { Text($0) }, isOn: isOn,
            canToggle: canToggle, isDefault: isDefault, onReset: onReset, onAdd: onAdd,
            content: content(), accessory: accessory(), actions: actions(), footer: footer())
    }

    private init(
        title: Text?, detail: Text?, isOn: Binding<Bool>?, canToggle: Bool, isDefault: Bool,
        onReset: (() -> Void)?, onAdd: (() -> Void)?, content: Content, accessory: Accessory,
        actions: Actions, footer: Footer
    ) {
        self.title = title
        self.detail = detail
        self.isOn = isOn
        self.canToggle = canToggle
        self.isDefault = isDefault
        self.onReset = onReset
        self.onAdd = onAdd
        self.content = content
        self.accessory = accessory
        self.actions = actions
        self.footer = footer
    }

    private var isSectionOn: Bool { isOn?.wrappedValue ?? true }
    private var hasContent: Bool { Content.self != EmptyView.self }
    private var hasActions: Bool { Actions.self != EmptyView.self }
    private var hasFooter: Bool { Footer.self != EmptyView.self }
    private var hasBody: Bool { hasContent || hasActions }
    /// An addable section with nothing added yet: a quiet title and a "+".
    private var isEmptyAddable: Bool { onAdd != nil && !hasBody }

    private var hasHeader: Bool {
        title != nil || detail != nil || isOn != nil || onReset != nil || onAdd != nil
            || Accessory.self != EmptyView.self
    }

    public var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                if hasHeader {
                    header
                }
                if hasBody {
                    rows
                        .padding(.top, hasHeader ? InspectorMetrics.sectionSpacing : 0)
                }
                if hasFooter {
                    footerView
                        .padding(.top, hasBody ? InspectorMetrics.footerSpacing : InspectorMetrics.sectionSpacing)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, InspectorMetrics.sectionPadding)
            .padding(.trailing, InspectorMetrics.sectionTrailingPadding)
            .padding(.top, hasHeader ? InspectorMetrics.sectionTopPadding : InspectorMetrics.untitledSectionTopPadding)
            .padding(.bottom, hasBody || hasFooter ? InspectorMetrics.sectionBottomPadding : InspectorMetrics.sectionTopPadding)
            if !formSeparatesSections {
                Divider()
            }
        }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: InspectorMetrics.rowSpacing) {
            if hasContent {
                content
            }
            if hasActions {
                FieldRow(title: nil, content: actions, accessory: EmptyView())
                    .buttonStyle(.field)
            }
        }
        .textRole(.body)
        .frame(maxWidth: .infinity, alignment: .leading)
        .disabled(isSwitchedOff)
        .fieldGridColumns(reserving: $reservesAccessoryColumn)
        .environment(\.isInInspectorSection, true)
    }

    /// Whether the section is switched off, which disables its rows and dims its footer with
    /// them. Rows of a section that can't be switched on yet are what make it possible (an
    /// Analyze button), so only a section that could be on is off.
    private var isSwitchedOff: Bool { !isSectionOn && canToggle }

    private var footerView: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            footer
        }
        // The label style's size; its color is set here, so it dims with the rows (the label
        // role's own secondary would win over an outer style).
        .textRole(.body)
        .foregroundStyle(isEnabled && !isSwitchedOff ? .secondary : .tertiary)
        .disabled(isSwitchedOff)
        .fixedSize(horizontal: false, vertical: true)
        // The full measure, or a footer wraps at its first line's natural width.
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.trailing, InspectorMetrics.textTrailingInset - InspectorMetrics.sectionTrailingPadding)
    }

    private var header: some View {
        HStack(spacing: 0) {
            KitText(title ?? Text(verbatim: ""), role: .heading)
                .foregroundStyle(titleStyle)
                .lineLimit(1)
                .truncationMode(.tail)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let detail {
                KitText(detail, role: .label)
                    .monospacedDigit()
                    .lineLimit(1)
                    .padding(.leading, Spacing.xSmall)
                    // Ends where the field columns end, over the rows' trailing figures; the
                    // accessory column, when the rows keep one, stays the header buttons'.
                    .padding(.trailing, detailTrailingPadding)
            }
            if let onReset, isSectionOn, !isDefault {
                IconButton("Reset to Defaults", systemImage: "arrow.counterclockwise", action: onReset)
                    .transition(.opacity)
            }
            if Accessory.self != EmptyView.self {
                HStack(spacing: 0) { accessory }
            }
            if let onAdd {
                IconButton(title: addTitle, systemImage: "plus", emphasis: .quiet, action: onAdd)
            }
            if let isOn {
                SectionToggle(title: title ?? Text("On"), isOn: isOn)
                    .disabled(!canToggle)
            }
        }
        .frame(minHeight: FieldMetrics.height)
        .animation(.interface, value: isDefault)
    }

    /// Room after the header's detail: a gap before its buttons; else none, so it ends on the
    /// field columns' edge, over the rows' bare trailing figures (a time, a percent, a tally).
    private var detailTrailingPadding: CGFloat {
        if hasTrailingControls { return FieldMetrics.columnGap }
        return reservesAccessoryColumn ? FieldMetrics.accessoryGutter : 0
    }

    /// Whether any button follows the detail in the header.
    private var hasTrailingControls: Bool {
        (onReset != nil && isSectionOn && !isDefault) || Accessory.self != EmptyView.self || onAdd != nil
            || isOn != nil
    }

    private var titleStyle: AnyShapeStyle {
        if !isEnabled { return AnyShapeStyle(.tertiary) }
        return isEmptyAddable ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary)
    }

    private var addTitle: Text {
        if let title { Text("Add \(title)") } else { Text("Add") }
    }
}

/// The toggle that turns a section or a group on and off: a state icon toggle in the accessory
/// column, a bare primary eye while on, a crossed-out secondary eye while off, labeled by the
/// title for VoiceOver and with Turn On or Turn Off as its help.
struct SectionToggle: View {
    let title: Text
    @Binding var isOn: Bool

    var body: some View {
        IconToggle(title: title, systemImage: "eye", offSystemImage: "eye.slash", isOn: $isOn)
            .help(isOn ? Text("Turn Off") : Text("Turn On"))
    }
}
