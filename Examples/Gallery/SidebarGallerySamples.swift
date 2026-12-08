import SwiftUI
import SwiftUIKit

// Placeholder data for the sidebar family's pages and compositions: system colors, gradients
// and SF Symbols only.

struct SampleMedia: Identifiable {
    enum Kind {
        case video, audio, image

        var name: String {
            switch self {
            case .video: "Video"
            case .audio: "Audio"
            case .image: "Image"
            }
        }

        var symbol: String {
            switch self {
            case .video: "film"
            case .audio: "waveform"
            case .image: "photo"
            }
        }
    }

    let id: String
    let name: String
    let kind: Kind
    let duration: String?
    let colors: [Color]
    var status: MediaStatus = .none

    @MainActor @ViewBuilder
    var row: some View {
        MediaRow(name, subtitle: kind.name, detail: duration, systemImage: kind.symbol, status: status) {
            if kind == .audio {
                Thumbnail(systemImage: "waveform")
            } else {
                Thumbnail {
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                }
            }
        }
    }

    static let all: [SampleMedia] = [
        .init(id: "a", name: "Interview A-cam 0012.mov", kind: .video, duration: "12:48", colors: [.brown, .orange]),
        .init(id: "b", name: "Interview B-cam 0012.mov", kind: .video, duration: "12:51", colors: [.brown, .yellow], status: .working(progress: 0.42)),
        .init(id: "drone", name: "Drone sunset over the harbour, final grade 0003.mp4", kind: .video, duration: "0:38", colors: [.orange, .pink, .purple], status: .working(progress: nil)),
        .init(id: "tone", name: "Room tone.wav", kind: .audio, duration: "0:45", colors: []),
        .init(id: "vo", name: "Voice-over take 3.m4a", kind: .audio, duration: "2:10", colors: []),
        .init(id: "title", name: "Title card.png", kind: .image, duration: nil, colors: [.mint, .teal, .blue]),
        .init(id: "screen", name: "Screen Recording 2026-12-04 at 10.32.18.mov", kind: .video, duration: "4:02", colors: [.gray, .blue], status: .failed("Analysis failed")),
        .init(id: "broll", name: "B-roll street 04.mov", kind: .video, duration: "0:18", colors: [.cyan, .indigo]),
    ]
}

struct SampleRecents: Identifiable {
    let id: String
    let name: String
    let path: String
    let modified: Date

    @MainActor @ViewBuilder
    var row: some View {
        MetaRow(
            name,
            subtitle: path,
            detail: modified.formatted(.relative(presentation: .named, unitsStyle: .abbreviated)),
            systemImage: "film.stack"
        )
        .help(path)
    }

    static let all: [SampleRecents] = [
        .init(id: "r1", name: "Product tour", path: "~/Movies/Screencap/Product tour.screencap", modified: .now.addingTimeInterval(-60 * 40)),
        .init(id: "r2", name: "Recording 2026-12-04", path: "~/Movies/Screencap/Client demos/December/Recording 2026-12-04.screencap", modified: .now.addingTimeInterval(-3600 * 26)),
        .init(id: "r3", name: "Bug report: export stalls", path: "~/Desktop/Bug report.screencap", modified: .now.addingTimeInterval(-3600 * 24 * 9)),
    ]
}

enum SampleCalendar {
    static var sundayFirst: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 1
        return calendar
    }

    /// A stable pattern of busy days, keyed on the day of the month.
    static func isBusy(_ day: Date) -> Bool {
        let number = Calendar.current.component(.day, from: day)
        return number % 5 != 0 && number % 7 != 3
    }

    /// Past days of the month every so often, so done days show.
    static func isDone(_ day: Date) -> Bool {
        let calendar = Calendar.current
        guard day < calendar.startOfDay(for: .now) else { return false }
        return calendar.component(.day, from: day) % 3 != 0
    }
}

struct SampleGoal: Identifiable {
    let id: String
    let title: String
    let tint: Color
    let progress: Double
    /// The status in words while the goal is off track; nil while it's on track.
    var offTrack: String? = nil

    static let all: [SampleGoal] = [
        .init(id: "onboarding", title: "Ship onboarding", tint: .blue, progress: 0.4),
        .init(id: "pricing", title: "Pricing page", tint: .purple, progress: 0.8),
        .init(id: "weight", title: "Reach 78 kg", tint: .teal, progress: 0.35, offTrack: "Behind"),
        .init(id: "books", title: "Read 12 books", tint: .indigo, progress: 0.5),
    ]
}

enum SampleGoals {
    /// Goal rows for an Analyze section: the title and its percent, a Behind chip only while off
    /// track, the bar in the goal's color under them. Bar and percent, no dot.
    @MainActor @ViewBuilder
    static var rows: some View {
        ForEach(SampleGoal.all) { goal in
            GoalSampleRow(goal: goal)
        }
    }
}

/// One goal in an inspector: title, state, percent, then its bar.
struct GoalSampleRow: View {
    let goal: SampleGoal

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            HStack(spacing: Spacing.small) {
                Text(goal.title).lineLimit(1).truncationMode(.tail)
                Spacer(minLength: Spacing.xSmall)
                if let offTrack = goal.offTrack {
                    Chip(offTrack, tint: .orange)
                }
                PercentText(goal.progress)
            }
            ProgressBar(goal.title, value: goal.progress, tint: goal.tint)
        }
    }
}

struct SampleHabit: Identifiable {
    let id: String
    let title: String
    let schedule: String
    let tint: Color
    let week: [DayState]
    let tally: String
    let isMet: Bool

    static let all: [SampleHabit] = [
        .init(id: "run", title: "Morning run", schedule: "Mon, Wed, Fri · 7:00", tint: .green,
              week: [.done, .off, .done, .off, .done, .off, .off], tally: "3/3", isMet: true),
        .init(id: "read", title: "Read 20 pages", schedule: "Daily", tint: .indigo,
              week: [.done, .done, .missed, .done, .partial(0.5), .open, .open], tally: "3/7", isMet: false),
        .init(id: "water", title: "Drink water", schedule: "8 glasses a day", tint: .cyan,
              week: [.done, .partial(0.75), .done, .missed, .partial(0.375), .open, .open], tally: "2/7", isMet: false),
    ]

}
