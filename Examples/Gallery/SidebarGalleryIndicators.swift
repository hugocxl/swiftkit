import SwiftUI
import SwiftUIKit

// Pages for the indicators: every mark at 0, 0.35 and 1, plus out-of-range values to show they
// clamp, then tints, right to left and real rows, in flat InspectorSections.

private let sampleValues: [Double] = [0, 0.35, 1]
private let tints: [Color] = [.yellow, .mint, .green, .blue, .orange, .pink]

struct ProgressBarPage: View {
    var body: some View {
        Specimen(title: "Values", note: "0, 0.35 and 1; then -0.5, 1.7 and NaN, which clamp to 0, 1 and 0. The track is the slider's.") {
            SectionSpecimen {
                ForEach(Array([0, 0.35, 1, -0.5, 1.7, Double.nan].enumerated()), id: \.offset) { _, value in
                    HStack(spacing: Spacing.small) {
                        Text(verbatim: sampleCaption(value))
                            .textRole(.caption).foregroundStyle(.secondary).monospacedDigit()
                            .frame(width: SpecimenHeights.valueCaptionWidth, alignment: .leading)
                        ProgressBar(value: value)
                    }
                }
            }
        }

        Specimen(title: "Tints and a taller bar", note: "Yellow, mint, green, blue, orange, pink; height is a parameter (default 4 pt).") {
            SectionSpecimen {
                ForEach(Array(tints.enumerated()), id: \.offset) { index, tint in
                    ProgressBar(value: 0.2 + Double(index) * 0.15, tint: tint)
                }
                ProgressBar(value: 0.62, tint: .green, height: 8)
            }
        }

        Specimen(title: "Stress: right to left, .tint(.orange)", note: "Fills from the leading edge, here the right; no tint passed.") {
            SectionSpecimen {
                ProgressBar("Steps", value: 0.35)
                    .tint(.orange)
                    .environment(\.layoutDirection, .rightToLeft)
            }
        }

        Specimen(title: "In goal rows", note: "As the Analyze column shows goals: the title and its percent (a fact, body), the bar in the goal's color under them; a Behind chip only on the goal that is off track.") {
            SectionsSpecimen {
                InspectorSection("Goals", detail: "3 of 4 on track", onAdd: {}) {
                    SampleGoals.rows
                }
            }
        }
    }
}

struct ProgressRingPage: View {
    var body: some View {
        Specimen(title: "Values", note: "0, 0.35 and 1 at 56 pt, the percent inside in the heading style; the default stroke, a tenth of the side.") {
            SectionSpecimen {
                HStack(spacing: Spacing.xLarge) {
                    ForEach(sampleValues, id: \.self) { value in
                        Captioned(caption: sampleCaption(value)) {
                            ProgressRing(value: value) {
                                PercentText(value)
                            }
                            .frame(width: 56)
                        }
                    }
                }
            }
        }

        Specimen(title: "Sizes", note: "16, 32, 44, 48 and 80 pt with the default stroke: one mark at every size. Below 48 pt the center is the caption style, from 48 pt the heading style; it never reaches the stroke.") {
            SectionSpecimen {
                HStack(alignment: .bottom, spacing: Spacing.medium) {
                    Captioned(caption: "16") { ProgressRing("Launch v2", value: 0.62).frame(width: 16) }
                    Captioned(caption: "32") { ProgressRing(value: 0.4) { PercentText(0.4) }.frame(width: 32) }
                    Captioned(caption: "44") { ProgressRing(value: 0.8) { PercentText(0.8) }.frame(width: 44) }
                    Captioned(caption: "48") { ProgressRing(value: 1) { PercentText(1) }.frame(width: 48) }
                    Captioned(caption: "80") { ProgressRing(value: 0.72) { PercentText(0.72) }.frame(width: 80) }
                }
            }
        }

        Specimen(title: "In a section", note: "As the Analyze column's Focus: the ring and the figure beside it.") {
            SectionsSpecimen {
                InspectorSection("Focus", detail: "This week") {
                    HStack(spacing: Spacing.medium) {
                        ProgressRing("Focus", value: 0.72) { PercentText(0.72) }
                            .frame(width: 56)
                        VStack(alignment: .leading, spacing: Spacing.xxSmall) {
                            Text("18h 20m focused").textRole(.heading).monospacedDigit()
                            Text("Target 25h · 3 days left").textRole(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }

        Specimen(title: "Tints", note: "Green and orange passed in; the third has no tint and follows the environment's .tint (purple).") {
            SectionSpecimen {
                HStack(spacing: Spacing.medium) {
                    ProgressRing(value: 0.35, tint: .green).frame(width: 32)
                    ProgressRing(value: 0.35, tint: .orange).frame(width: 32)
                    ProgressRing(value: 0.35).frame(width: 32).tint(.purple)
                }
            }
        }
    }
}

struct StatusDotPage: View {
    var body: some View {
        Specimen(title: "Styles", note: "Filled in the status's color; dashed, drawn a little larger, for not started. Titled dots have a tooltip and a VoiceOver label.") {
            SectionSpecimen {
                Grid(alignment: .leading, horizontalSpacing: Spacing.large, verticalSpacing: Spacing.small) {
                    GridRow {
                        dot("Behind", .orange)
                        dot("At risk", .red)
                    }
                    GridRow {
                        dot("Not started", .secondary, style: .dashed)
                    }
                }
            }
        }

        Specimen(title: "In rows", note: "In a sidebar row the dot joins the percent badge only while the item needs attention, with its words in statusLabel; on-track items show the percent alone.") {
            SidebarListSpecimen(rows: 3, selection: "a") {
                SidebarRow("Launch v2", systemImage: "paperplane.fill", tint: .blue, progress: 0.62).tag("a")
                SidebarRow("Fitness", systemImage: "figure.run", tint: .green, progress: 0.18, statusTint: .orange, statusLabel: "Behind").tag("b")
                SidebarRow("Garden", systemImage: "leaf.fill", tint: .mint, progress: 0, statusTint: .secondary, statusLabel: "Not started", statusStyle: .dashed).tag("c")
            }
        }
    }

    private func dot(_ name: String, _ color: Color, style: StatusDot.Style = .filled) -> some View {
        HStack(spacing: Spacing.xSmall) {
            StatusDot(name, tint: color, style: style)
            Text(name).textRole(.caption).foregroundStyle(.secondary)
        }
    }
}

struct ChipPage: View {
    var body: some View {
        Specimen(title: "Neutral facts", note: "The default: the field's grey and secondary text, with or without a glyph. Dates, times, tags.") {
            SectionSpecimen {
                HStack(spacing: Spacing.small) {
                    Chip("Wed 10 AM")
                    Chip("Fri")
                    Chip("3 PM", systemImage: "clock")
                    Chip("Design", systemImage: "tag")
                }
            }
        }

        Specimen(title: "States", note: "A tint only for a state, its ink on its wash: overdue, behind, done, not started. Check the red and the yellow in dark.") {
            SectionSpecimen {
                VStack(alignment: .leading, spacing: Spacing.small) {
                    HStack(spacing: Spacing.small) {
                        Chip("Mon", systemImage: "arrow.uturn.forward", tint: .red)
                        Chip("Overdue", tint: .red)
                        Chip("Behind", systemImage: "arrow.down.right", tint: .orange)
                    }
                    HStack(spacing: Spacing.small) {
                        Chip("Done", systemImage: "checkmark", tint: .green)
                        Chip("Paused", tint: .yellow)
                        Chip("Ahead", systemImage: "arrow.up.right", tint: .blue)
                    }
                }
            }
        }

        Specimen(title: "In rows", note: "Trailing a check row and a sidebar row: the date neutral, the overdue one red. The item's own color stays on its checkbox and symbol.") {
            SidebarListSpecimen(rows: 3) {
                CheckRow("Write pricing FAQ", tint: .purple, isDone: false) {} trailing: { Chip("Fri") }
                CheckRow("Review onboarding copy", tint: .blue, isDone: false) {} trailing: {
                    Chip("Mon", systemImage: "arrow.uturn.forward", tint: .red)
                }
                SidebarRow("Deadlines", systemImage: "calendar.badge.exclamationmark", tint: .red) {
                    Chip("2 overdue", tint: .red)
                }
            }
        }
    }
}

struct WeekDotsPage: View {
    private static let every: [DayState] = [.done, .partial(0.35), .partial(0.7), .missed, .open, .off, .done]

    var body: some View {
        Specimen(title: "Every state", note: "Done (the tint), partly done at 35% and 70% (one step below done: paler in light, a deeper shade in dark), missed and open (the track), a day off (a small track dot), done; at 8 and 12 pt. The heat strip below draws the same week.") {
            SectionSpecimen {
                WeekDots(states: Self.every, tint: .green)
                WeekDots(states: Self.every, tint: .indigo, size: 12)
                HeatStrip(states: Self.every, tint: .indigo)
                    .frame(width: 140)
            }
        }

        Specimen(title: "From tallies", note: "DayState(count:target:isScheduled:isPast:): 3, 1 and 0 of 3 on past days, a scheduled day ahead, a day off.") {
            SectionSpecimen {
                WeekDots(states: [
                    DayState(count: 3, target: 3, isScheduled: true, isPast: true),
                    DayState(count: 1, target: 3, isScheduled: true, isPast: true),
                    DayState(count: 0, target: 3, isScheduled: true, isPast: true),
                    DayState(count: 0, target: 3, isScheduled: true, isPast: false),
                    DayState(count: 0, target: 3, isScheduled: false, isPast: false),
                ], tint: .orange)
            }
        }

        Specimen(title: "Stress: right to left", note: "Oldest day on the right, like the heat strip.") {
            SectionSpecimen {
                VStack(alignment: .leading, spacing: Spacing.medium) {
                    WeekDots(states: [.done, .partial(0.5), .missed, .open, .off, .open, .open], tint: .green)
                    HeatStrip(states: [.done, .partial(0.5), .missed, .open, .off, .open, .open], tint: .green).frame(width: 140)
                }
                .environment(\.layoutDirection, .rightToLeft)
            }
        }

        Specimen(title: "In habit rows", note: "Habit rows use a Heat Strip, not Week Dots: the title in column one, the week's cells and then the tally across column two, the tally ending on the field edge where goals' percents end; in a narrow column the cells shrink to smaller squares, as both of SuperRoutine's columns lay them out.") {
            SectionsSpecimen {
                InspectorSection("Habits", detail: "1 of \(SampleHabit.all.count)", onAdd: {}) {
                    ForEach(SampleHabit.all) { habit in
                        HabitSampleRow(habit: habit)
                    }
                }
            }
        }
    }
}

struct HeatStripPage: View {
    private static let week: [Double?] = [0, 0.35, 1, nil, 0.35, 1, 0]
    private static let month: [Double?] = (0..<30).map(monthValue)

    private nonisolated static func monthValue(_ day: Int) -> Double? {
        if day % 6 == 5 { return nil }
        let percent = (day * 37) % 100
        return Double(percent) / 100
    }

    var body: some View {
        Specimen(title: "Values", note: "0, 0.35 and 1 per cell, nil (a day off, a small track dot); then the states, open days ahead; a month; a month following .tint(.mint). Too narrow for a month, a strip shows its newest whole weeks.") {
            SectionSpecimen {
                HeatStrip(values: Self.week, tint: .green)
                HeatStrip(states: [.done, .partial(0.35), .missed, .off, .open, .open, .open], tint: .indigo)
                HeatStrip(values: Self.month, tint: .orange)
                HeatStrip("Last month", values: Self.month).tint(.mint)
            }
        }

        Specimen(title: "In habit rows", note: "The one habit mark, in the Today column and in Analyze alike: the title in column one, this week's cells in the habit's color then the tally across column two, ending on the field edge with every other figure; the accessory column stays the header's.") {
            SectionsSpecimen {
                InspectorSection("Habits", detail: "1 of 3", onAdd: {}) {
                    ForEach(SampleHabit.all) { habit in
                        HabitSampleRow(habit: habit)
                    }
                }
            }
        }
    }
}

struct LevelMeterPage: View {
    var body: some View {
        Specimen(title: "Levels", note: "0, 0.35 and 1; 0.6 with a held peak at 0.85; then right to left.") {
            SectionSpecimen {
                ForEach(sampleValues, id: \.self) { value in
                    LevelMeter(level: value)
                }
                LevelMeter(level: 0.6, peak: 0.85)
                LevelMeter(level: 0.6, peak: 0.85)
                    .environment(\.layoutDirection, .rightToLeft)
            }
        }

        Specimen(title: "In an inspector row", note: "Under a microphone picker, on the field grid: the meter spans the field columns, as the dropdown above it does, the accessory column left free.") {
            SectionsSpecimen {
                InspectorSection("Microphone") {
                    FieldRow {
                        DropdownField("Microphone", prefix: .symbol("mic"), value: "MacBook Pro Microphone") {
                            Button("MacBook Pro Microphone") {}
                            Button("Studio Display Microphone") {}
                        }
                    }
                    // A section's row spans the field columns, as the dropdown's row does.
                    LevelMeter("Microphone", level: 0.45, peak: 0.7)
                }
            }
        }
    }
}

struct FigureRowPage: View {
    var body: some View {
        Specimen(title: "Three and two figures", note: "Values in the heading style, primary and tabular, each with a quieter detail in the same text; the field columns shared equally (halves for two, thirds for three), the accessory column left free.") {
            SectionsSpecimen {
                InspectorSection("Daily Completion", detail: "5 of 13") {
                    FigureRow([
                        KeyFigure("Tasks", value: "3", detail: "/6"),
                        KeyFigure("Events", value: "1", detail: "/2"),
                        KeyFigure("Habits", value: "1", detail: "/5"),
                    ])
                }
                InspectorSection("Focus") {
                    FigureRow([
                        KeyFigure("Focused", value: "18h 20m"),
                        KeyFigure("Of target", value: "72%"),
                    ])
                }
                InspectorSection("Month", detail: "December") {
                    FigureRow([
                        KeyFigure("Completed", value: "86"),
                        KeyFigure("Streak", value: "12", detail: "d"),
                    ])
                }
            }
        }
    }
}

/// A habit as both columns show it, on the field grid: the title in column one, then column two
/// holds this week's cells in the habit's color (its one mark of color) and the tally, a fact,
/// ending on the field edge where goals' percents and the checklist's figures end. The accessory
/// column stays free under the header's add button; at 260 pt the week's cells shrink to
/// smaller squares beside the tally.
struct HabitSampleRow: View {
    let habit: SampleHabit

    var body: some View {
        FieldRow {
            Text(habit.title)
                .lineLimit(1)
                .truncationMode(.tail)
                .helpWhenTruncated(Text(habit.title))
                .frame(maxWidth: .infinity, minHeight: FieldMetrics.height, alignment: .leading)
            HStack(spacing: Spacing.small) {
                HeatStrip(habit.title, states: habit.week, tint: habit.tint)
                Text(habit.tally)
                    .monospacedDigit()
                    .fixedSize()
                    .help(habit.isMet ? "On target this week" : "Below target this week")
            }
            .frame(minHeight: FieldMetrics.height)
        }
    }
}

