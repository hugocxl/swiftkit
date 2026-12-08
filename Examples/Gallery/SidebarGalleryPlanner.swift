import SwiftUI
import SwiftUIKit

// SuperRoutine's Mac window rebuilt from the kit, like Mail: navigation sidebar, the Today
// column, the plan in the detail, and the Analyze inspector.

struct PlannerWindow: View {
    @State private var navigation: String? = "today"
    @State private var showsAnalyze = true
    @FocusState private var planFocused: Bool

    var body: some View {
        NavigationSplitView {
            PlannerNavigation(selection: $navigation)
                .navigationSplitViewColumnWidth(min: ColumnWidth.sidebar.min, ideal: ColumnWidth.sidebar.ideal, max: 300)
        } content: {
            TodayColumn()
                .navigationSplitViewColumnWidth(min: 300, ideal: 320, max: 400)
                .navigationTitle("Today")
                .navigationSubtitle(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
        } detail: {
            PlanPlaceholder()
                // The plan takes the window's first focus, not the Today column's add line.
                .focusable()
                .focusEffectDisabled()
                .focused($planFocused)
                .inspector(isPresented: $showsAnalyze) {
                    AnalyzeColumn()
                        .inspectorColumnWidth(min: ColumnWidth.inspector.min, ideal: 300, max: ColumnWidth.inspector.max)
                        .toolbar {
                            Button("Analyze", systemImage: "sidebar.trailing") { showsAnalyze.toggle() }
                                .help("Show or hide Analyze")
                        }
                }
        }
        .defaultFocus($planFocused, true)
        // AppKit hands a new window's first focus to its first text field before SwiftUI's default
        // focus applies; take it back once the window is up.
        .task { planFocused = true }
        .frame(minWidth: 1240, minHeight: 820)
    }
}

/// The left column: Today, projects with their goals nested, standalone goals.
struct PlannerNavigation: View {
    @Binding var selection: String?
    @State private var expanded: Set<String> = ["launch"]

    var body: some View {
        List(selection: $selection) {
            Section {
                SidebarRow("Today", systemImage: "sun.max", tint: .orange)
                    .badge(5)
                    .tag("today")
            }
            Section {
                DisclosureGroup(isExpanded: expansion("launch")) {
                    SidebarRow("Ship onboarding", systemImage: "flag.fill", tint: .blue, progress: 0.4)
                        .tag("onboarding")
                    SidebarRow("Pricing page", systemImage: "tag.fill", tint: .purple, progress: 0.8)
                        .tag("pricing")
                } label: {
                    SidebarRow("Launch v2", systemImage: "paperplane.fill", tint: .blue, progress: 0.62)
                }
                .tag("launch")
                SidebarRow("Fitness", systemImage: "figure.run", tint: .green, progress: 0.18, statusTint: .orange, statusLabel: "Behind: 3 workouts short this week")
                    .tag("fitness")
            } header: {
                SidebarSectionHeader("Projects") { SectionAddButton("New Project") {} }
            }
            Section {
                SidebarRow("Reach 78 kg", systemImage: "scalemass.fill", tint: .teal, progress: 0.35, statusTint: .orange, statusLabel: "Behind: 1.2 kg over this month's target")
                    .tag("weight")
                SidebarRow("Read 12 books", systemImage: "book.fill", tint: .indigo, progress: 0.5)
                    .tag("books")
                SidebarRow("Run a half marathon", systemImage: "medal.fill", tint: .orange, progress: 1, isDone: true)
                    .tag("marathon")
            } header: {
                SidebarSectionHeader("Goals") { SectionAddButton("New Goal") {} }
            }
        }
        .listStyle(.sidebar)
    }

    private func expansion(_ id: String) -> Binding<Bool> {
        Binding(
            get: { expanded.contains(id) },
            set: { if $0 { expanded.insert(id) } else { expanded.remove(id) } }
        )
    }
}

/// One entry of the day's checklist.
struct PlannerEntry: Identifiable {
    enum Accessory {
        case none, time(String), overdue(String), date(String), repeats
    }

    let id: String
    let title: String
    var subtitle: String?
    let tint: Color
    var isDone = false
    var count: (Int, Int)?
    var accessory: Accessory = .none

    var isComplete: Bool {
        if let count { return count.0 >= count.1 }
        return isDone
    }
}

/// The middle column in the inspector's grammar: the month on top, then the day's checklist,
/// suggestions and habits as flat sections.
struct TodayColumn: View {
    @State private var day = Date.now
    @State private var entries = TodayColumn.sample
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            InspectorSection {
                MonthGrid(selection: $day, showsHeader: true, isBusy: SampleCalendar.isBusy, isDone: SampleCalendar.isDone)
            }
            Form {
                checklist
                InspectorSection("Suggestions") {
                    SuggestionRow("Move \"Write pricing FAQ\" to tomorrow: today is already full.", actionTitle: "Move") {}
                    SuggestionRow("Block 45 minutes for \"Plan next sprint\" after lunch.", actionTitle: "Block") {}
                }
                InspectorSection("Habits", detail: "1 of \(SampleHabit.all.count)") {
                    ForEach(SampleHabit.all) { habit in
                        HabitSampleRow(habit: habit)
                    }
                } accessory: {
                    SectionAddMenu("New Habit") {
                        Button("Daily Habit", systemImage: "sun.max") {}
                        Button("Weekly Habit", systemImage: "calendar") {}
                    }
                }
            }
            .formStyle(.inspector)
        }
    }

    @ViewBuilder
    private var checklist: some View {
        let open = entries.filter { !$0.isComplete }
        let done = entries.filter(\.isComplete)
        InspectorSection("Today", detail: "\(done.count) of \(entries.count)") {
            InlineAddField("Add a to-do…", text: $draft, onSubmit: add) {
                if draft.localizedCaseInsensitiveContains("fri") {
                    Chip("Fri")
                }
            }
            ForEach(open) { entry in row(entry) }
            ForEach(done) { entry in row(entry) }
        }
    }

    @ViewBuilder
    private func row(_ entry: PlannerEntry) -> some View {
        if let count = entry.count {
            CheckRow(entry.title, tint: entry.tint, count: count.0, of: count.1) {
                step(entry.id, by: 1)
            } onDecrement: {
                step(entry.id, by: -1)
            }
        } else {
            CheckRow(entry.title, subtitle: entry.subtitle, tint: entry.tint, isDone: entry.isDone) {
                toggle(entry.id)
            } trailing: {
                switch entry.accessory {
                case let .time(time) where !entry.isDone:
                    Text(time)
                case let .overdue(day) where !entry.isDone:
                    Chip(day, systemImage: "arrow.uturn.forward", tint: .red).help("Rolled over from \(day)")
                case let .date(day) where !entry.isDone:
                    Chip(day)
                case .repeats:
                    Image(systemName: "repeat").help("Repeats every day")
                default:
                    EmptyView()
                }
            }
        }
    }

    private func toggle(_ id: String) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.interface) { entries[index].isDone.toggle() }
    }

    private func step(_ id: String, by delta: Int) {
        guard let index = entries.firstIndex(where: { $0.id == id }), let count = entries[index].count else { return }
        withAnimation(.interface) { entries[index].count = (min(max(count.0 + delta, 0), count.1), count.1) }
    }

    private func add() {
        entries.insert(PlannerEntry(id: UUID().uuidString, title: draft, tint: .blue), at: 0)
        draft = ""
    }

    static let sample: [PlannerEntry] = [
        .init(id: "standup", title: "Standup with design", tint: .orange, accessory: .time("9:30")),
        .init(id: "copy", title: "Review onboarding copy", tint: .blue, accessory: .overdue("Mon")),
        .init(id: "water", title: "Drink water", tint: .cyan, count: (3, 8)),
        .init(id: "faq", title: "Write pricing FAQ", tint: .purple, accessory: .date("Fri")),
        .init(id: "stretch", title: "Stretch", tint: .green, accessory: .repeats),
        .init(id: "bank", title: "Call the bank", subtitle: "Ask about the transfer limit", tint: .gray),
        .init(id: "sprint", title: "Plan next sprint", tint: .blue, accessory: .time("3:00")),
        .init(id: "read", title: "Read 20 pages", tint: .indigo, accessory: .repeats),
        .init(id: "run", title: "Morning run", tint: .green, isDone: true, accessory: .repeats),
        .init(id: "inbox", title: "Inbox zero", tint: .orange, isDone: true),
        .init(id: "vitamins", title: "Vitamins", tint: .mint, isDone: true, accessory: .repeats),
        .init(id: "ana", title: "Reply to Ana", tint: .blue, isDone: true),
        .init(id: "meditate", title: "Meditate", tint: .purple, count: (2, 2)),
    ]
}

/// The detail column: the day's plan, out of scope for the kit.
struct PlanPlaceholder: View {
    var body: some View {
        ContentUnavailableView {
            Label("Plan", systemImage: "calendar.day.timeline.left")
        } description: {
            Text("The day's timeline lives here. Drag to-dos onto it to plan them.")
        }
    }
}

/// The right column: Analyze, in the inspector grammar every app's inspector uses: sections
/// separated by dividers, headings with a quiet detail and a trailing add button, no boxes; the
/// figures on the field grid, an item's color only on its bar or strip.
struct AnalyzeColumn: View {
    var body: some View {
        Form {
            InspectorSection("Daily Completion", detail: "5 of 13") {
                FigureRow([
                    KeyFigure("Tasks", value: "3", detail: "/6"),
                    KeyFigure("Events", value: "1", detail: "/2"),
                    KeyFigure("Habits", value: "1", detail: "/5"),
                ])
            }
            InspectorSection("Focus", detail: "This week") {
                HStack(spacing: Spacing.medium) {
                    ProgressRing("Focus", value: 0.72) {
                        PercentText(0.72)
                    }
                    .frame(width: 56)
                    VStack(alignment: .leading, spacing: Spacing.xxSmall) {
                        Text("18h 20m focused").textRole(.heading).monospacedDigit()
                        Text("Target 25h · 3 days left").textRole(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            InspectorSection("Coach") {
                InspectorMessage("Fitness is 3 workouts short this week. Two short runs would catch up.", kind: .warning)
            }
            InspectorSection("Goals", detail: "3 of 4 on track", onAdd: {}) {
                SampleGoals.rows
            }
            InspectorSection("Habits", detail: "1 of 3 on target", onAdd: {}) {
                ForEach(SampleHabit.all) { habit in
                    HabitSampleRow(habit: habit)
                }
            }
            InspectorSection("Month", detail: Date.now.formatted(.dateTime.month(.wide))) {
                FigureRow([
                    KeyFigure("Completed", value: "86"),
                    KeyFigure("Avg. mood", value: "4.1"),
                    KeyFigure("Streak", value: "12", detail: "d"),
                ])
            }
        }
        .formStyle(.inspector)
    }
}

/// The composition's page: what it is, then each column inline.
struct PlannerPage: View {
    @State private var navigation: String? = "launch"

    var body: some View {
        Specimen(title: "Navigation sidebar", note: "Today with its badge; percents as badges, a dot only on what is behind (Fitness, and Reach 78 kg, as Analyze says); Projects and Goals with the quiet add; Launch v2 expanded and selected.") {
            PlannerNavigation(selection: $navigation)
                .frame(minHeight: 9 * SpecimenHeights.sidebarRow + 2 * SpecimenHeights.sidebarSection + SpecimenHeights.listChrome)
        }

        Specimen(title: "Today column", note: "The MonthGrid in a section pinned on top, then flat InspectorSections: the checklist (the add line, open, then done), suggestions, habits.") {
            TodayColumn()
                .frame(minHeight: 1180)
        }

        Specimen(title: "Analyze inspector", note: "The inspector grammar: InspectorSections with a detail and an add button, dividers between, no boxes; figures on the field grid, one ring, bars and week strips in the items' colors; habits in the same rows as the Today column.") {
            AnalyzeColumn()
                .frame(minHeight: 1180)
        }
    }
}
