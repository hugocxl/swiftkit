import SwiftUI
import SwiftUIKit

/// Sidebar elements, indicators and compositions. Owned by the sidebar family.
enum SidebarGallery {
    @MainActor static var entries: [GalleryEntry] {
        elements + indicators + compositions
    }

    @MainActor static var elements: [GalleryEntry] {
        [
            page(
                "sidebar-row", "Sidebar Row", "sidebar.left", .sidebarElements,
                "Use for navigation rows in a List(.sidebar): a Label with the item's tinted symbol, its one mark of color. Projects and goals pass progress and get a \"62%\" badge in the list's badge style, on the edge where counts end; a status dot (statusTint, statusLabel) joins it only while the item is off track. Add .badge(_:) for counts; isDone dims a finished item.\nReplaces SuperRoutine's ProjectNavigationRow, GoalNavigationRow and TodaySectionRow."
            ) { SidebarRowPage() },
            page(
                "sidebar-section-header", "Section Header", "text.alignleft", .sidebarElements,
                "Use as a List(.sidebar) Section's header: title, a count or detail, and one SectionAddButton or SectionAddMenu, the inspector's quiet \"+\". Its count and its \"+\" glyph end at the rows' badge edge. Outside a sidebar list the one header is InspectorSection's.\nReplaces SuperRoutine's SidebarHeader and its overlay counts, and Screencap's BrowserLaneSection header."
            ) { SectionHeaderPage() },
            page(
                "checkbox", "Checkbox", "checkmark.circle", .sidebarElements,
                "Use for checking off items: a circle in the item's color (or the environment's .tint), its check in white or a dark shade, whichever reads on the fill. Counted items fill a ring a step per count; onDecrement adds \"Remove One\" to its context menu. Sized by controlSize; the hit area grows to the kit's minimum without moving the layout.\nReplaces SuperRoutine's rounded-square Checkbox, TodayRow's hand-drawn circle and the iOS CheckButton."
            ) { CheckboxPage() },
            page(
                "check-row", "Check Row", "checklist", .sidebarElements,
                "Use for tasks, to-dos and habits in a List(.sidebar) or an InspectorSection: the checkbox (the row's one color), the title on one line, struck through when done, an optional subtitle, trailing facts (a time, a Chip, a glyph) in the caption style. Nothing between checkbox and title, so every title starts at one x.\nReplaces SuperRoutine's TaskRow, TodayRow and the iOS TodoRow."
            ) { CheckRowPage() },
            page(
                "inline-add-field", "Inline Add Field", "plus.circle", .sidebarElements,
                "Use at the end of a list of check rows to add items in place, as a design tool's addable line: a quiet \"+\" on the checkboxes' column and the placeholder where titles start, no box at rest; the field's hover fill under the pointer and the field itself (fill and accent border) while editing. Return adds and keeps focus, Escape clears; a trailing slot previews what was parsed.\nReplaces SuperRoutine's AddTaskField and DayQuickEntry."
            ) { InlineAddFieldPage() },
            page(
                "media-row", "Media Row", "film", .sidebarElements,
                "Use for imported media: a 16:9 thumbnail with a field's corner, the name truncated in the middle, a secondary caption with the kind's glyph, kind and duration; audio is a quiet glyph on the field's fill. Analysis draws a bar on the thumbnail and a failure replaces the caption, so the row never changes height.\nReplaces Filmatte's MediaRow and Thumbnail."
            ) { MediaRowPage() },
            page(
                "meta-row", "Meta Row", "list.bullet.rectangle", .sidebarElements,
                "Use for list rows with quiet metadata: on one line the detail is the row's badge, in the list's badge style and on the badge edge; with a subtitle it ends the second line on the same edge, so the title keeps the full width.\nReplaces Screencap's BrowserRow and RecentProjectRow."
            ) { MetaRowPage() },
            page(
                "suggestion-row", "Suggestion Row", "sparkles", .sidebarElements,
                "Use for a coach's one-click fix: a quiet glyph, the suggestion, a compact field button that moves under the text when the column is narrow. Without an action title it is advice only.\nReplaces SuperRoutine's RecommendationRow."
            ) { SuggestionRowPage() },
            page(
                "month-grid", "Month Grid", "calendar", .sidebarElements,
                "Use for picking a day in a column: a mini month with the selection on the accent's wash in a field-shaped tile, today in red, one neutral dot on a busy day and a secondary number once a day is done. Only the month's weeks are drawn (four to six). showsHeader adds the month as a section heading with chevron icon buttons in the accessory column; in an InspectorSection the grid spans the column's 16 pt measure. Arrow keys move the day; today moves on at midnight.\nReplaces SuperRoutine's SidebarCalendar."
            ) { MonthGridPage() },
        ]
    }

    @MainActor static var indicators: [GalleryEntry] {
        [
            page(
                "progress-bar", "Progress Bar", "minus", .indicators,
                "Use for a value against a target in a row: the slider's 4 pt pill track filled from the leading edge, clamped to 0…1, in the item's color or the environment's tint. Give it a title for VoiceOver.\nReplaces SuperRoutine's ProgressBar."
            ) { ProgressBarPage() },
            page(
                "progress-ring", "Progress Ring", "circle.dashed", .indicators,
                "The kit's one arc of progress, for one figure with content inside: a ring filled clockwise from the top, its stroke a tenth of its size. Text inside is the caption style below 48 pt and the heading style from 48 pt, on one line inside the stroke.\nReplaces SuperRoutine's ProgressRing, GlowProgressRing, TickGauge and the Analyze column's goal rings."
            ) { ProgressRingPage() },
            page(
                "status-dot", "Status Dot", "circle.fill", .indicators,
                "Use for a status that needs attention beside a name: one 6 pt dot, filled, or dashed for not started. Give it a title (\"Behind\") so it has words for VoiceOver and its tooltip. In a sidebar row it joins the percent badge only while the item is off track.\nReplaces SuperRoutine's 5, 6 and 7 pt dots."
            ) { StatusDotPage() },
            page(
                "chip", "Chip", "tag", .indicators,
                "The one tag: a short fact or a state in words, 20 pt tall with a 4 pt corner, in the caption style, with an optional glyph. Neutral by default (the field's grey, secondary text); a tint is a state's color only (overdue, behind, done): its ink on its wash. An item's own color never goes on its tags.\nReplaces SuperRoutine's DateChip, StatusPill and ProjectStatusPill."
            ) { ChipPage() },
            page(
                "week-dots", "Week Dots", "circle.grid.3x3", .indicators,
                "Use for a week at a fixed size where there is no column to stretch across: square day cells, the same as Heat Strip's: the tint when done, one step below it when partly done (paler in light, a deeper shade in dark), the track when not done, a small track dot on a day off so the row still reads as a week. Oldest at the leading end. Habit rows use Heat Strip, so both of SuperRoutine's columns show one mark.\nReplaces SuperRoutine's WeekDots."
            ) { WeekDotsPage() },
            page(
                "heat-strip", "Heat Strip", "square.grid.3x1.below.line.grid.1x2", .indicators,
                "The one habit mark: one cell per day, stretched across a field column (a week) or a row (a month), the tint when done, one step below it when partly done (paler in light, a deeper shade in dark), the track when not done, a small track dot on a day off. Cells are never narrower than tall; a strip too narrow for every day shows its newest whole weeks, and a week too narrow for its height draws smaller squares. In a habit row the tally follows the strip in column two, ending on the field edge.\nReplaces SuperRoutine's HeatStrip."
            ) { HeatStripPage() },
            page(
                "level-meter", "Level Meter", "waveform", .indicators,
                "Use under an input picker: the input level as segments on the track, green to yellow to red, with an optional held peak.\nFor Screencap's and Filmatte's microphone and voice-over inputs."
            ) { LevelMeterPage() },
            page(
                "figure-row", "Figure Row", "number", .indicators,
                "Use for a few key figures side by side in an InspectorSection: each value a heading (primary, tabular) with a quieter detail, its title under it in the caption style, one figure per field column so they line up with the grid.\nReplaces SuperRoutine's kpiColumn in Daily Completion."
            ) { FigureRowPage() },
        ]
    }

    @MainActor static var compositions: [GalleryEntry] {
        [
            page(
                "superroutine-planner", "SuperRoutine Planner", "calendar.day.timeline.left", .compositions,
                "SuperRoutine's Mac window rebuilt from the kit: the navigation sidebar (SidebarRow with percent badges and a dot only on what is behind, DisclosureGroup, SidebarSectionHeader with its quiet add), the Today column in the inspector's grammar (the MonthGrid on top, then InspectorSections of CheckRow, Chip, InlineAddField, SuggestionRow and habit rows of HeatStrip), the plan in the detail, and the Analyze inspector (FigureRow, ProgressRing, InspectorMessage, ProgressBar, HeatStrip).",
                window: { AnyView(PlannerWindow()) }
            ) { PlannerPage() },
            page(
                "filmatte-media-sidebar", "Filmatte Media Sidebar", "film.stack", .compositions,
                "Filmatte's media sidebar: a searchable List(.sidebar) of MediaRows with video, audio and image thumbnails, analysis in progress on the thumbnails, a failure in a caption, and the bottom bar while clips analyze. Dark by default, like Filmatte.",
                window: { AnyView(MediaWindow(isEmpty: false)) }
            ) { MediaPage(isEmpty: false) },
            page(
                "filmatte-media-empty", "Filmatte Media (Empty)", "photo.on.rectangle.angled", .compositions,
                "The same sidebar before anything is imported: the kit's empty state with an Import field button.",
                window: { AnyView(MediaWindow(isEmpty: true)) }
            ) { MediaPage(isEmpty: true) },
            page(
                "screencap-element-browser", "Screencap Element Browser", "rectangle.stack", .compositions,
                "Screencap's editor: recent projects in the sidebar (two-line MetaRow) and the timeline element browser in the inspector, in the inspector's grammar: InspectorSections with their counts as the detail, InspectorItemRows whose timecodes end on the counts' edge, the chosen element in the accent's wash.",
                window: { AnyView(ElementBrowserWindow()) }
            ) { ElementBrowserPage() },
        ]
    }

    /// An entry whose page is a `SpecimenPage` around `content`.
    @MainActor
    private static func page<Content: View>(
        _ id: String,
        _ title: String,
        _ systemImage: String,
        _ section: GallerySection,
        _ summary: String,
        window: (@MainActor () -> AnyView)? = nil,
        @ViewBuilder content: @escaping @MainActor () -> Content
    ) -> GalleryEntry {
        let header = GalleryEntry(id: id, title: title, systemImage: systemImage, section: section, summary: summary, page: { AnyView(EmptyView()) })
        return GalleryEntry(
            id: id, title: title, systemImage: systemImage, section: section, summary: summary,
            page: { AnyView(SpecimenPage(entry: header) { content() }) },
            window: window
        )
    }
}

// MARK: - Shared specimen helpers

/// Heights the specimens size their lists and forms by, measured on macOS 26 captures, so a
/// specimen shows all of its rows without clipping or scrolling.
enum SpecimenHeights {
    /// A single-line row of a `List(.sidebar)`.
    static let sidebarRow: CGFloat = 26
    /// A two-line row (a subtitle).
    static let twoLineRow: CGFloat = 44
    /// A media row: its thumbnail sets the height.
    static let mediaRow: CGFloat = 58
    /// A section header and the gap before it.
    static let sidebarSection: CGFloat = 34
    /// A list's own top and bottom insets.
    static let listChrome: CGFloat = 24
    /// The caption naming a sample value beside its mark ("0.35", "NaN").
    static let valueCaptionWidth: CGFloat = 36
}

/// A real `List(.sidebar)` with a selection, as tall as its rows, so specimens show the system's
/// row height, header font and selection highlight.
struct SidebarListSpecimen<Content: View>: View {
    let height: CGFloat
    @State private var selection: String?
    private let content: Content

    /// A list of `rows` single-line rows, `twoLineRows` taller ones and `sections` headers.
    init(rows: Int = 0, twoLineRows: Int = 0, mediaRows: Int = 0, sections: Int = 0, selection: String? = nil, @ViewBuilder content: () -> Content) {
        self.height = CGFloat(rows) * SpecimenHeights.sidebarRow
            + CGFloat(twoLineRows) * SpecimenHeights.twoLineRow
            + CGFloat(mediaRows) * SpecimenHeights.mediaRow
            + CGFloat(sections) * SpecimenHeights.sidebarSection
            + SpecimenHeights.listChrome
        self._selection = State(initialValue: selection)
        self.content = content()
    }

    var body: some View {
        List(selection: $selection) {
            content
        }
        .listStyle(.sidebar)
        .frame(minHeight: height)
    }
}

/// Sections in the inspector's grammar, as the Today and Analyze columns lay them out: flat
/// sections on the 16/8 insets with full-width dividers between, sized to their content.
struct SectionsSpecimen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        Form {
            content
        }
        .formStyle(.inspector(scrolls: false))
    }
}

/// One untitled section around marks that aren't rows: the column's insets and grid, so a mark
/// sits where it would in an inspector.
struct SectionSpecimen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        SectionsSpecimen {
            InspectorSection {
                content
            }
        }
    }
}

/// A small caption over a mark, to say which value or variant it shows.
struct Captioned<Content: View>: View {
    let caption: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: Spacing.xSmall) {
            content
            Text(verbatim: caption)
                .textRole(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}

/// A sample value as the notes write it ("0.35", "1", "NaN"), whatever the locale, so captions
/// match the notes above them.
func sampleCaption(_ value: Double) -> String {
    if value.isNaN { return "NaN" }
    return value == value.rounded() ? String(Int(value)) : String(value)
}
