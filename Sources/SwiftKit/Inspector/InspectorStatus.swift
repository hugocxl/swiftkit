import SwiftUI

/// A short message inside a section: an explanation, a warning or an error. Only the symbol
/// carries color, so a column of messages stays calm; every kind has a filled symbol, so the
/// kind reads by shape as well as color. The symbol sits in a fixed slot, so the text of every
/// kind starts on one x; the text is in the label style, as footers and toggle details. Use the
/// same look for any status text in a column.
public struct InspectorMessage: View {
    /// How serious the message is.
    public enum Kind: Sendable, Hashable, CaseIterable {
        /// Something worth knowing.
        case info
        /// Something that may not work as expected.
        case warning
        /// Something that failed.
        case error

        var systemImage: String {
            switch self {
            case .info: "info.circle.fill"
            case .warning: "exclamationmark.triangle.fill"
            case .error: "xmark.octagon.fill"
            }
        }

        var symbolStyle: AnyShapeStyle {
            switch self {
            case .info: AnyShapeStyle(.secondary)
            case .warning: AnyShapeStyle(.orange)
            case .error: AnyShapeStyle(.red)
            }
        }
    }

    private let text: Text
    private let kind: Kind

    /// A message with a localized key.
    public init(_ text: LocalizedStringKey, kind: Kind = .info) {
        self.text = Text(text)
        self.kind = kind
    }

    /// A message with a string shown as is, such as an error's description.
    @_disfavoredOverload
    public init<Message: StringProtocol>(_ text: Message, kind: Kind = .info) {
        self.text = Text(text)
        self.kind = kind
    }

    public var body: some View {
        // Laid out by hand rather than as a Label, which wraps its title short of the column.
        HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
            Image(systemName: kind.systemImage)
                .foregroundStyle(kind.symbolStyle)
                .frame(width: InspectorMetrics.messageSymbolWidth)
            KitText(text, role: .label)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .textRole(.body)
        .frame(maxWidth: .infinity, alignment: .leading)
        .reachingTextMeasure()
        .accessibilityElement(children: .combine)
    }
}

/// A running task as a row: its title and percentage on one line over a progress bar across the
/// field columns, and a cancel button (a bare `xmark`) in the accessory column when the task can
/// stop. The bar is the kit's progress bar: a thin pill with the tint filling it to the value; while
/// the length is unknown a segment sweeps along it (still, at the middle, with Reduce Motion).
/// Determinate and indeterminate rows are one height, so a row doesn't jump when a task learns
/// how long it takes.
public struct InspectorProgressRow: View {
    private let title: Text
    private let value: Double?
    private let onCancel: (() -> Void)?

    /// A progress row titled with a localized key; `value` is 0…1 (clamped; NaN reads as 0), or
    /// nil while indeterminate.
    public init(_ title: LocalizedStringKey, value: Double?, onCancel: (() -> Void)? = nil) {
        self.title = Text(title)
        self.value = value
        self.onCancel = onCancel
    }

    /// A progress row titled with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, value: Double?, onCancel: (() -> Void)? = nil
    ) {
        self.title = Text(title)
        self.value = value
        self.onCancel = onCancel
    }

    public var body: some View {
        // The accessory column only while it can be cancelled, so a section of progress rows
        // runs to the edge.
        if let onCancel {
            FieldRow(title: nil, content: progress, accessory: IconButton("Cancel", systemImage: "xmark", action: onCancel))
        } else {
            FieldRow(title: nil, content: progress, accessory: EmptyView())
        }
    }

    private var progress: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            HStack(spacing: FieldMetrics.columnGap) {
                KitText(title, role: .body)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    KitText(ProgressValue.percent(value), role: .label)
                        .monospacedDigit()
                }
            }
            Group {
                if let value {
                    ProgressBar(title: title, value: value, tint: nil, height: IndicatorMetrics.barHeight)
                } else {
                    IndeterminateProgressBar(title: title, height: IndicatorMetrics.barHeight)
                }
            }
            // Centered in a slider track's room under the title, so the row is one height
            // either way.
            .frame(height: FieldMetrics.sliderTrackHeight)
        }
    }
}

/// A state and the action that changes it, on the grid: the status in the first column ("Ready",
/// an elapsed time), the action as a field button in the second.
public struct InspectorStatusRow<Action: View>: View {
    private let status: Text
    private let tint: Color?
    private let action: Action

    /// A status with a localized key; `tint` colors it while something is live (recording red).
    /// Unlike other components, nil doesn't follow the environment's tint: a status at rest is
    /// `.secondary`, so the accent stays for selection.
    public init(
        status: LocalizedStringKey, tint: Color? = nil, @ViewBuilder action: () -> Action
    ) {
        self.status = Text(status)
        self.tint = tint
        self.action = action()
    }

    /// A status with a string shown as is, such as a formatted elapsed time.
    @_disfavoredOverload
    public init<Status: StringProtocol>(
        status: Status, tint: Color? = nil, @ViewBuilder action: () -> Action
    ) {
        self.status = Text(status)
        self.tint = tint
        self.action = action()
    }

    public var body: some View {
        FieldRow(
            title: nil,
            content: Group {
                KitText(status, role: .body)
                    .monospacedDigit()
                    .foregroundStyle(tint.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.secondary))
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, minHeight: FieldMetrics.height, alignment: .leading)
                action
                    .textRole(.body)
                    .buttonStyle(.field)
            },
            accessory: EmptyView())
    }
}

/// What an inspector shows when there is nothing to inspect, in the column's own grammar: a
/// secondary glyph, a heading, a label-style description and the actions as field buttons,
/// centered across the column and top-aligned under its bar. Show it instead of the inspector's
/// `Form`, not inside it. A sidebar column's empty state is this one too; `ContentUnavailableView`
/// is for content panes only.
///
///     if let selection {
///         Form { … }.formStyle(.inspector)
///     } else {
///         InspectorEmptyState("No Selection", systemImage: "cursorarrow.rays")
///     }
///
/// A page whose content is a list that can gain items (titles, effects) is a run of addable
/// sections (``InspectorSection`` with `onAdd:`), never an empty state.
public struct InspectorEmptyState<Actions: View>: View {
    private let title: Text
    private let systemImage: String
    private let description: Text?
    private let actions: Actions

    /// An empty state with localized keys and optional actions, such as Add Recording.
    public init(
        _ title: LocalizedStringKey, systemImage: String,
        description: LocalizedStringKey? = nil,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) {
        self.title = Text(title)
        self.systemImage = systemImage
        self.description = description.map { Text($0) }
        self.actions = actions()
    }

    /// An empty state with strings shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title, systemImage: String, description: String? = nil,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) {
        self.title = Text(title)
        self.systemImage = systemImage
        self.description = description.map { Text($0) }
        self.actions = actions()
    }

    public var body: some View {
        VStack(spacing: Spacing.small) {
            Image(systemName: systemImage)
                .textRole(.title)
                .imageScale(.large)
                .foregroundStyle(FieldColors.glyph(.quiet))
                .padding(.bottom, Spacing.xSmall)
                .accessibilityHidden(true)
            KitText(title, role: .heading)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            if let description {
                KitText(description, role: .label)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if Actions.self != EmptyView.self {
                HStack(spacing: FieldMetrics.columnGap) {
                    actions
                }
                .textRole(.body)
                .buttonStyle(.field)
                .padding(.top, Spacing.small)
            }
        }
        .padding(.horizontal, InspectorMetrics.sectionPadding)
        // Under the bar, where the first section would start, not floating mid-column: a
        // column's empty state reads with its bar; only a content pane centers one.
        .padding(.top, InspectorMetrics.emptyStateTopPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .accessibilityElement(children: .contain)
    }
}
