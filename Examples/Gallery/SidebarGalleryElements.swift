import SwiftUI
@_spi(Preview) import SwiftUIKit

// Pages for the sidebar elements. Rows are shown inside a real `List(.sidebar)` with a
// selection, so the system's row height, header style and selection highlight are visible, and in
// flat InspectorSections, the other column they live in. Every specimen is drawn at the toolbar's
// column width unless its title names another.

struct SidebarRowPage: View {
    @State private var isExpanded = true

    var body: some View {
        Specimen(title: "In a sidebar list", note: "\"Launch v2\" is selected. Today and Inbox carry the system badge; projects and goals show their percent as a badge on the same edge, in the same style; only Fitness and Reach 78 kg, off track, add a dot; a done goal dims. Hover a dot for its words.") {
            SidebarListSpecimen(rows: 9, sections: 2, selection: "launch") {
                Section {
                    SidebarRow("Today", systemImage: "sun.max", tint: .orange)
                        .badge(5)
                        .tag("today")
                    SidebarRow("Inbox", systemImage: "tray")
                        .badge(12)
                        .tag("inbox")
                }
                Section {
                    DisclosureGroup(isExpanded: $isExpanded) {
                        SidebarRow("Ship onboarding", systemImage: "flag.fill", tint: .blue, progress: 0.4)
                            .tag("onboarding")
                        SidebarRow("Pricing page", systemImage: "tag.fill", tint: .purple, progress: 0.8)
                            .tag("pricing")
                    } label: {
                        SidebarRow("Launch v2", systemImage: "paperplane.fill", tint: .blue, progress: 0.62)
                    }
                    .tag("launch")
                    SidebarRow("Fitness", systemImage: "figure.run", tint: .green, progress: 0, statusTint: .secondary, statusLabel: "Not started", statusStyle: .dashed)
                        .tag("fitness")
                } header: {
                    SidebarSectionHeader("Projects", count: 2) { SectionAddButton("New Project") {} }
                }
                Section {
                    SidebarRow("Reach 78 kg", systemImage: "scalemass.fill", tint: .teal, progress: 0.35, statusTint: .orange, statusLabel: "Behind")
                        .tag("weight")
                    SidebarRow("Run a half marathon", systemImage: "medal.fill", tint: .orange, progress: 1, isDone: true)
                        .tag("marathon")
                } header: {
                    SidebarSectionHeader("Goals", count: 2)
                }
            }
        }

        Specimen(title: "Narrow: 200 pt", note: "Long titles truncate; the badges keep their edge.") {
            SidebarListSpecimen(rows: 3, selection: "long") {
                SidebarRow("Redesign the onboarding flow for teams", systemImage: "person.3.fill", tint: .indigo, progress: 0.07, statusTint: .orange, statusLabel: "Behind")
                    .tag("long")
                SidebarRow("Read 12 books", systemImage: "book.fill", tint: .indigo, progress: 0.5)
                    .tag("books")
                SidebarRow("A very long goal title that keeps going", systemImage: "target", tint: .pink, progress: 1)
                    .tag("target")
            }
        }
        .environment(\.galleryColumnWidth, 200)

        Specimen(title: "Custom trailing content", note: "Any trailing view: a chip in a state's color, a quiet glyph.") {
            SidebarListSpecimen(rows: 2) {
                SidebarRow("Deadlines", systemImage: "calendar.badge.exclamationmark", tint: .red) {
                    Chip("2 overdue", tint: .red)
                }
                .tag("deadlines")
                SidebarRow("Shared with me", systemImage: "person.2") {
                    Image(systemName: "icloud").foregroundStyle(.secondary)
                }
                .tag("shared")
            }
        }

        Specimen(title: "Stress: longer strings, right to left", note: "Titles 30% longer, mirrored layout: badges move to the leading edge with the header's count.") {
            SidebarListSpecimen(rows: 3, sections: 1, selection: "a") {
                Section {
                    SidebarRow("Ship the onboarding redesign", systemImage: "flag.fill", tint: .blue, progress: 0.4, statusTint: .orange, statusLabel: "Behind")
                        .tag("a")
                    SidebarRow("Today's priorities", systemImage: "sun.max", tint: .orange)
                        .badge(15)
                        .tag("b")
                    SidebarRow("Reach 78 kg before summer", systemImage: "scalemass.fill", tint: .teal, progress: 0.35)
                        .tag("c")
                } header: {
                    SidebarSectionHeader("Projects and goals", count: 3) { SectionAddButton("New Project") {} }
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

struct SectionHeaderPage: View {
    var body: some View {
        Specimen(title: "In a sidebar list", note: "Title alone, with a count, with the quiet add, with a menu, with a detail. Counts end at the rows' badge edge, and so does the \"+\" glyph; the menu's \"+\" sits exactly where the button's does.") {
            SidebarListSpecimen(rows: 5, sections: 5) {
                Section {
                    MetaRow("Video 1", detail: "1.0× · 0:42", systemImage: "video").tag("v1")
                } header: {
                    SidebarSectionHeader("Video")
                }
                Section {
                    MetaRow("Zoom 1", detail: "2.0× · 0:03", systemImage: "plus.magnifyingglass").tag("z1")
                } header: {
                    SidebarSectionHeader("Zooms", count: 4)
                }
                Section {
                    SidebarRow("Launch v2", systemImage: "paperplane.fill", tint: .blue, progress: 0.62).tag("p")
                } header: {
                    SidebarSectionHeader("Projects") { SectionAddButton("New Project") {} }
                }
                Section {
                    SidebarRow("Steps", systemImage: "figure.walk", tint: .orange).badge(3).tag("h")
                } header: {
                    SidebarSectionHeader("Health") {
                        SectionAddMenu("Log a Value") {
                            Button("Weight", systemImage: "scalemass") {}
                            Button("Sleep", systemImage: "bed.double") {}
                        }
                    }
                }
                Section {
                    CheckRow("Morning run", tint: .green, isDone: true) {}.tag("c")
                } header: {
                    SidebarSectionHeader("Today", detail: "5 of 13")
                }
            }
        }

        Specimen(title: "Outside a sidebar list: InspectorSection's header", note: "Columns that aren't sidebar lists (Today, Analyze, an inspector) use the one section header: a heading title, a quiet detail, the quiet \"+\" or a menu in the accessory column.") {
            SectionsSpecimen {
                InspectorSection("Backlog", detail: "7", onAdd: {}) {
                    CheckRow("Write pricing FAQ", tint: .purple, isDone: false) {}
                }
                InspectorSection("Suggestions", detail: "1") {
                    SuggestionRow("Move two tasks to tomorrow.", actionTitle: "Move")
                } accessory: {
                    SectionAddMenu("Ask the Coach") { Button("Plan My Day") {} }
                }
            }
        }
    }
}

struct CheckboxPage: View {
    @State private var isDone = true
    @State private var count = 2

    var body: some View {
        Specimen(title: "Sizes", note: "Not done, done, counted 1 of 3, counted and reached, at each control size.") {
            SectionSpecimen {
                Grid(alignment: .leading, horizontalSpacing: Spacing.large, verticalSpacing: Spacing.small) {
                    ForEach(sizes, id: \.1) { size, name in
                        GridRow {
                            Text(name).textRole(.caption).foregroundStyle(.secondary)
                            Checkbox("Off", tint: .blue, isDone: false) {}
                            Checkbox("On", tint: .blue, isDone: true) {}
                            Checkbox("Counted", tint: .blue, count: 1, of: 3) {}
                            Checkbox("Counted, done", tint: .blue, count: 3, of: 3) {}
                        }
                        .controlSize(size)
                    }
                }
            }
        }

        Specimen(title: "Tints", note: "The item's color. The check is one rule on every hue: a deep shade of the tint, never white on some and dark on others; look in light and dark.") {
            SectionSpecimen {
                HStack(spacing: Spacing.medium) {
                    ForEach(Array(tints.enumerated()), id: \.offset) { _, tint in
                        VStack(spacing: Spacing.small) {
                            Checkbox("Off", tint: tint, isDone: false) {}
                            Checkbox("On", tint: tint, isDone: true) {}
                            Checkbox("Count", tint: tint, count: 1, of: 3) {}
                        }
                    }
                }
            }
        }

        Specimen(title: "Following .tint", note: "No tint passed: the fill follows the environment's .tint (pink, then orange). The check's shade can't read an environment tint and takes the accent color's: pass tint: for the item's color, as the orange row does.") {
            SectionSpecimen {
                VStack(alignment: .leading, spacing: Spacing.small) {
                    HStack(spacing: Spacing.medium) {
                        Checkbox("Off", isDone: false) {}
                        Checkbox("On", isDone: true) {}
                        Checkbox("Count", count: 2, of: 5) {}
                    }
                    .tint(.pink)
                    HStack(spacing: Spacing.medium) {
                        Checkbox("On", isDone: true) {}
                        Checkbox("On, tint passed", tint: .orange, isDone: true) {}
                    }
                    .tint(.orange)
                }
            }
        }

        Specimen(title: "Interactive", note: "Click to toggle; the counted one adds one per click, and its context menu removes one.") {
            SectionSpecimen {
                HStack(spacing: Spacing.large) {
                    Checkbox("Water the plants", tint: .mint, isDone: isDone) { isDone.toggle() }
                    Checkbox("Glasses of water", tint: .cyan, count: count, of: 8) {
                        count = min(count + 1, 8)
                    } onDecrement: {
                        count = max(count - 1, 0)
                    }
                    Text("\(count)/8").monospacedDigit().foregroundStyle(.secondary)
                }
            }
        }
    }

    private var sizes: [(ControlSize, String)] {
        [(.mini, "Mini"), (.small, "Small"), (.regular, "Regular"), (.large, "Large")]
    }

    private var tints: [Color] { [.yellow, .mint, .green, .blue, .orange, .pink, .red, .indigo] }
}

struct CheckRowPage: View {
    @State private var done: Set<String> = ["run", "inbox"]
    @State private var water = 3

    var body: some View {
        Specimen(title: "In a sidebar list", note: "One row selected; open, done, counted, with a subtitle, a time, chips and a glyph. The checkbox is each row's one color; facts are secondary, chips neutral unless in a state (overdue).") {
            SidebarListSpecimen(rows: 6, twoLineRows: 1, selection: "faq") {
                rows
            }
        }

        Specimen(title: "In an InspectorSection", note: "As the Today column lays them out: flat, the section's insets, trailing facts ending at the field columns' edge.") {
            SectionsSpecimen {
                InspectorSection("Today", detail: "\(done.count) of 7") {
                    rows
                }
            }
        }

        Specimen(title: "One rhythm", note: "A sidebar row, a meta row, a check row, a counted row and an add line in one list: single-line rows of every kind are the same height, and the add line's \"+\" and text sit on the check rows' columns.") {
            SidebarListSpecimen(rows: 5) {
                SidebarRow("Inbox", systemImage: "tray").badge(4).tag("a")
                MetaRow("Zoom 1", detail: "0:03", systemImage: "plus.magnifyingglass").tag("b")
                CheckRow("Write pricing FAQ", tint: .purple, isDone: false) {}.tag("c")
                CheckRow("Drink water", tint: .cyan, count: water, of: 8) { water += 1 }.tag("d")
                InlineAddField("New task…", text: .constant("")) {}
            }
        }

        Specimen(title: "Narrow: 200 pt", note: "Titles truncate on one line; the time and the chip stay.") {
            SidebarListSpecimen(rows: 2) {
                CheckRow("Review the onboarding copy with the design team", tint: .blue, isDone: false, action: {}) {
                    Chip("Mon", systemImage: "arrow.uturn.forward", tint: .red)
                }
                CheckRow("Plan next sprint with everyone", tint: .blue, isDone: false, action: {}) {
                    Image(systemName: "repeat")
                    Text("3:00")
                }
            }
        }
        .environment(\.galleryColumnWidth, 200)

        Specimen(title: "Stress: longer strings, right to left", note: "Titles and subtitles 30% longer, mirrored layout.") {
            SidebarListSpecimen(rows: 3, twoLineRows: 1) {
                CheckRow("Review the onboarding copy again", tint: .blue, isDone: false, action: {}) {
                    Chip("Monday", systemImage: "arrow.uturn.forward", tint: .red)
                }
                CheckRow("Call the bank this week", subtitle: "Ask about the daily transfer limit", tint: .gray, isDone: false) {}
                CheckRow("Drink eight glasses", tint: .cyan, count: 3, of: 8) {}
                CheckRow("Morning run in the park", tint: .green, isDone: true) {}
            }
            .environment(\.layoutDirection, .rightToLeft)
        }

        Specimen(title: "Stress: environment tint", note: "No tints passed under .tint(.orange): checkboxes follow it (their check assumes the accent color). Then mint and yellow passed explicitly.") {
            SidebarListSpecimen(rows: 5) {
                CheckRow("Standup with design", isDone: false) {}
                CheckRow("Inbox zero", isDone: true) {}
                CheckRow("Drink water", count: 5, of: 8) {}
                CheckRow("Water the plants", tint: .mint, isDone: true) {}
                CheckRow("Pay rent", tint: .yellow, isDone: true) {}
            }
            .tint(.orange)
        }
    }

    @ViewBuilder
    private var rows: some View {
        CheckRow("Review onboarding copy", tint: .blue, isDone: done.contains("copy"), action: { toggle("copy") }) {
            Chip("Mon", systemImage: "arrow.uturn.forward", tint: .red).help("Rolled over from Monday")
        }
        .tag("copy")
        CheckRow("Write pricing FAQ", tint: .purple, isDone: done.contains("faq"), action: { toggle("faq") }) {
            Chip("Fri")
        }
        .tag("faq")
        CheckRow("Drink water", tint: .cyan, count: water, of: 8) {
            water = min(water + 1, 8)
        } onDecrement: {
            water = max(water - 1, 0)
        }
        .tag("water")
        CheckRow("Stretch", tint: .green, isDone: done.contains("stretch"), action: { toggle("stretch") }) {
            Image(systemName: "repeat").help("Every day")
        }
        .tag("stretch")
        CheckRow("Call the bank", subtitle: "Ask about the transfer limit", tint: .gray, isDone: done.contains("bank"), action: { toggle("bank") })
            .tag("bank")
        CheckRow("Morning run", tint: .green, isDone: done.contains("run"), action: { toggle("run") }) {
            Text("7:00")
        }
        .tag("run")
        CheckRow("Inbox zero", tint: .orange, isDone: done.contains("inbox"), action: { toggle("inbox") })
            .tag("inbox")
    }

    private func toggle(_ id: String) {
        if done.contains(id) { done.remove(id) } else { done.insert(id) }
    }
}

struct InlineAddFieldPage: View {
    @State private var empty = ""
    @State private var typed = "Call mum fri 5pm"
    @State private var added: [String] = ["Buy flowers"]
    @State private var draft = ""

    var body: some View {
        Specimen(title: "In an InspectorSection: rest, hover, editing", note: "At rest a quiet \"+\" on the checkbox column and the placeholder on the title column, no box. Under the pointer the field's hover fill; while editing the field's fill and its accent border, the trailing slot showing what was parsed.") {
            SectionsSpecimen {
                InspectorSection("Today") {
                    CheckRow("Buy flowers", tint: .blue, isDone: false) {}
                    InlineAddField("Add a to-do…", text: $empty) {}
                    InlineAddField("Add a to-do…", text: .constant("")) {}
                        .previewFieldState(.hovered)
                    InlineAddField("Add a to-do…", text: $typed, onSubmit: { typed = "" }) {
                        if !typed.isEmpty { Chip("Fri 5 PM") }
                    }
                    .previewFieldState(.focused)
                }
            }
        }

        Specimen(title: "In a sidebar list", note: "Click the \"+\" or the line; Return adds the to-do and keeps focus; Escape clears and leaves.") {
            SidebarListSpecimen(rows: added.count + 1, sections: 1) {
                Section {
                    ForEach(added, id: \.self) { title in
                        CheckRow(title, tint: .blue, isDone: false) {}
                    }
                    InlineAddField("New task…", text: $draft) {
                        added.append(draft)
                        draft = ""
                    }
                } header: {
                    SidebarSectionHeader("Backlog", count: added.count)
                }
            }
        }
    }
}

struct MediaRowPage: View {
    var body: some View {
        Specimen(title: "In a sidebar list", note: "Video, audio and image; analyzing with and without known progress (a bar on the thumbnail); failed (the caption line). Every row is the same height; the kind's glyph is secondary. The second row is selected.") {
            SidebarListSpecimen(mediaRows: SampleMedia.all.count, selection: "b") {
                ForEach(SampleMedia.all) { item in
                    item.row.tag(item.id)
                }
            }
        }

        Specimen(title: "Selected", note: "A failed and an analyzing row selected together: the system's selection, nothing drawn by the row.") {
            MultiSelectList(selection: ["screen", "drone"]) {
                ForEach(SampleMedia.all.filter { ["drone", "tone", "screen"].contains($0.id) }) { item in
                    item.row.tag(item.id)
                }
            }
            .frame(minHeight: 3 * SpecimenHeights.mediaRow + SpecimenHeights.listChrome)
        }

        Specimen(title: "Narrow: 200 pt", note: "Names truncate in the middle so take numbers stay readable.") {
            SidebarListSpecimen(mediaRows: 2) {
                ForEach(SampleMedia.all.filter { $0.id == "drone" || $0.id == "screen" }) { item in
                    item.row.tag(item.id)
                }
            }
        }
        .environment(\.galleryColumnWidth, 200)

        Specimen(title: "Stress: longer names, right to left", note: "Names 30% longer, mirrored layout: the bar fills from the leading edge.") {
            SidebarListSpecimen(mediaRows: 2) {
                MediaRow("Interview A-cam 0012 extended take.mov", subtitle: "Video", detail: "12:48", systemImage: "film", status: .working(progress: 0.42)) {
                    Thumbnail { LinearGradient(colors: [.brown, .orange], startPoint: .topLeading, endPoint: .bottomTrailing) }
                }
                MediaRow("Voice-over take 3 (final).m4a", subtitle: "Audio", detail: "2:10", systemImage: "waveform", status: .failed("The file can't be read")) {
                    Thumbnail(systemImage: "waveform")
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
        }

        Specimen(title: "Thumbnails", note: "Placeholder (the field's fill), a picture, a symbol for media without one (audio): a field's corner and the picture edge on all three.") {
            SectionSpecimen {
                HStack(spacing: Spacing.medium) {
                    Captioned(caption: "Placeholder") { Thumbnail() }
                    Captioned(caption: "Picture") {
                        Thumbnail { LinearGradient(colors: [.indigo, .pink], startPoint: .topLeading, endPoint: .bottomTrailing) }
                    }
                    Captioned(caption: "Symbol") { Thumbnail(systemImage: "waveform") }
                }
            }
        }
    }
}

/// A sidebar list with several rows selected.
private struct MultiSelectList<Content: View>: View {
    @State var selection: Set<String>
    @ViewBuilder var content: Content

    var body: some View {
        List(selection: $selection) { content }
            .listStyle(.sidebar)
    }
}

struct MetaRowPage: View {
    var body: some View {
        Specimen(title: "One line", note: "Label and the metadata as the row's badge, in the list's badge style under the header's count. Lists in a sidebar column only: an inspector lists items with InspectorItemRow.") {
            SidebarListSpecimen(rows: 4, sections: 1, selection: "z2") {
                Section {
                    MetaRow("Zoom 1", detail: "2.0× · 0:03", systemImage: "plus.magnifyingglass").tag("z1")
                    MetaRow("Zoom on the settings panel", detail: "1.5× · 0:06", systemImage: "plus.magnifyingglass").tag("z2")
                    MetaRow("Voice-over 1", detail: "0:24", systemImage: "waveform").tag("vo")
                    MetaRow("Layout", systemImage: "rectangle.split.2x1").tag("l")
                } header: {
                    SidebarSectionHeader("Zooms", count: 4)
                }
            }
        }

        Specimen(title: "Two lines", note: "The title takes the full width; the subtitle truncated in the middle, then the metadata ending the second line on the badge edge, in a quiet caption, as in Screencap's recent projects. A title cut short shows whole in help.") {
            SidebarListSpecimen(twoLineRows: SampleRecents.all.count, selection: "r1") {
                ForEach(SampleRecents.all) { recent in
                    recent.row.tag(recent.id)
                }
            }
        }
    }
}

struct SuggestionRowPage: View {
    var body: some View {
        Specimen(title: "In an InspectorSection", note: "With an action, and advice only. In a column narrower than the text needs, the button moves under it. The glyph is quiet: a suggestion is advice, not a state.") {
            SectionsSpecimen {
                InspectorSection("Suggestions", detail: "3") {
                    SuggestionRow("Move \"Write pricing FAQ\" to tomorrow: today is already full.", actionTitle: "Move")
                    SuggestionRow("Block 45 minutes after lunch.", actionTitle: "Block")
                    SuggestionRow("You finish more on days that start with a run.", systemImage: "lightbulb")
                }
            }
        }

        Specimen(title: "Wide: 400 pt", note: "Room for the text beside the button.") {
            SectionSpecimen {
                SuggestionRow("Block 45 minutes for \"Plan next sprint\" after lunch.", actionTitle: "Block")
            }
        }
        .environment(\.galleryColumnWidth, 400)
    }
}

struct MonthGridPage: View {
    @State private var selection = Date.now
    @State private var later = Calendar.current.date(byAdding: .day, value: 20, to: .now) ?? .now

    var body: some View {
        Specimen(title: "In an InspectorSection, with its header", note: "The month as the section's heading with the chevrons in the accessory column; the grid on the column's 16 pt measure. Today selected on the accent's wash; a dot on busy days; done days' numbers secondary; only this month's weeks. Click a day, or focus the grid (Tab) and use the arrow keys.") {
            SectionsSpecimen {
                InspectorSection {
                    MonthGrid(selection: $selection, showsHeader: true, isBusy: SampleCalendar.isBusy, isDone: SampleCalendar.isDone)
                }
            }
        }

        Specimen(title: "Another day selected, no header", note: "Today keeps its red number; the selection takes the tile.") {
            SectionSpecimen {
                MonthGrid(selection: $later, isBusy: SampleCalendar.isBusy, isDone: SampleCalendar.isDone)
            }
        }

        Specimen(title: "Week starting Sunday, light tint", note: "Calendar with firstWeekday = 1; a yellow selection gets a dark number.") {
            SectionSpecimen {
                MonthGrid(selection: $selection, calendar: SampleCalendar.sundayFirst, tint: .yellow, isBusy: SampleCalendar.isBusy)
            }
        }

        Specimen(title: "Focused", note: "The grid's keyboard focus: the field's 1 pt accent border around it.") {
            SectionSpecimen {
                FocusedMonthGrid()
            }
        }

        Specimen(title: "Stress: right to left, .tint(.orange), larger text", note: "Mirrored columns, the environment's tint, and Dynamic Type xLarge: tiles grow with the text.") {
            SectionsSpecimen {
                InspectorSection {
                    MonthGrid(selection: $selection, showsHeader: true, isBusy: SampleCalendar.isBusy, isDone: SampleCalendar.isDone)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            .tint(.orange)
            .dynamicTypeSize(.xLarge)
        }
    }
}

/// A month grid that takes keyboard focus when it appears, to show its focus border.
private struct FocusedMonthGrid: View {
    @State private var selection = Date.now
    @FocusState private var isFocused: Bool

    var body: some View {
        MonthGrid(selection: $selection, isBusy: SampleCalendar.isBusy)
            .focused($isFocused)
            .onAppear { isFocused = true }
    }
}
