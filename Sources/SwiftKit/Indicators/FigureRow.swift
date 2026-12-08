import SwiftUI

/// One key figure: a value over its title, like "3/5" over "Tasks".
public struct KeyFigure: Identifiable, Sendable {
    private enum Title: Sendable {
        case resource(LocalizedStringResource)
        case verbatim(String)
    }

    /// Unique per figure, so two figures with the same title ("Total") never collide.
    public let id: UUID
    private let titleStorage: Title
    /// The figure itself: "3", "62%", "4h 20m".
    public var value: String
    /// Quieter text right after the value, like "/5".
    public var detail: String?

    /// A figure titled `title` ("Tasks") reading `value` (then `detail`).
    public init(_ title: LocalizedStringResource, value: String, detail: String? = nil, id: UUID = UUID()) {
        self.init(title: .resource(title), value: value, detail: detail, id: id)
    }

    /// A figure titled by a runtime string.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, value: String, detail: String? = nil, id: UUID = UUID()) {
        self.init(title: .verbatim(String(title)), value: value, detail: detail, id: id)
    }

    private init(title: Title, value: String, detail: String?, id: UUID) {
        self.id = id
        self.titleStorage = title
        self.value = value
        self.detail = detail
    }

    /// What the figure counts, as text.
    var titleText: Text {
        switch titleStorage {
        case let .resource(resource): Text(resource)
        case let .verbatim(string): Text(verbatim: string)
        }
    }
}

/// Key figures side by side on the inspector's grid: each value in the heading style (primary,
/// tabular), a quieter detail after it, its title under it in the caption style. The figures take
/// the field columns of a ``FieldRow`` (one per figure, 8 pt apart) and keep the accessory column
/// free, so they line up with the rows above and below. Put it straight in an `InspectorSection`.
///
/// The one figure rule: headline figures (a row of key figures, a ring's center) are headings;
/// facts in rows (a tally, a percent beside a bar) are body text.
public struct FigureRow: View {
    private let figures: [KeyFigure]

    /// A row of `figures`, leading-aligned in equal columns.
    public init(_ figures: [KeyFigure]) {
        self.figures = figures
    }

    public var body: some View {
        FieldRow(
            title: nil,
            content: ForEach(figures) { figure in column(figure) },
            accessory: EmptyView())
    }

    private func column(_ figure: KeyFigure) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxSmall) {
            figureText(figure)
                .monospacedDigit()
                .lineLimit(1)
                .truncationMode(.tail)
                .contentTransition(.numericText())
            KitText(figure.titleText, role: .caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// The value and its detail as one text, so they share a baseline.
    private func figureText(_ figure: KeyFigure) -> Text {
        let value = Text(figure.value).textRole(.heading).foregroundStyle(.primary)
        guard let detail = figure.detail else { return value }
        let quiet = Text(detail).textRole(.heading).foregroundStyle(.secondary)
        return Text("\(value)\(quiet)")
    }
}
