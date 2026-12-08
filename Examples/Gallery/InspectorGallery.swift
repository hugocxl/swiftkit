import SwiftUI
import SwiftUIKit

/// Inspector elements and compositions. Owned by the inspector family.
enum InspectorGallery {
    @MainActor static var entries: [GalleryEntry] {
        elements + compositions
    }

    /// An element entry whose page is a `SpecimenPage` of `specimens`.
    @MainActor static func element<Specimens: View>(
        _ id: String, _ title: String, systemImage: String, summary: String,
        @ViewBuilder specimens: @escaping @MainActor () -> Specimens
    ) -> GalleryEntry {
        let header = GalleryEntry(
            id: id, title: title, systemImage: systemImage, section: .inspectorElements,
            summary: summary, page: { AnyView(EmptyView()) })
        return GalleryEntry(
            id: id, title: title, systemImage: systemImage, section: .inspectorElements,
            summary: summary,
            page: { AnyView(SpecimenPage(entry: header) { SpecimenGrid { specimens() } }) })
    }

    /// A composition entry: a page describing it with the column inline, and a real window.
    @MainActor static func composition<Page: View, Window: View>(
        _ id: String, _ title: String, systemImage: String, summary: String,
        @ViewBuilder page: @escaping @MainActor () -> Page,
        @ViewBuilder window: @escaping @MainActor () -> Window
    ) -> GalleryEntry {
        let header = GalleryEntry(
            id: id, title: title, systemImage: systemImage, section: .compositions,
            summary: summary, page: { AnyView(EmptyView()) })
        return GalleryEntry(
            id: id, title: title, systemImage: systemImage, section: .compositions,
            summary: summary,
            page: { AnyView(SpecimenPage(entry: header) { page() }) },
            window: { AnyView(window()) })
    }
}

// MARK: - Specimen hosts

/// Specimens side by side as the page allows, so a page shows most of its variants at once.
struct SpecimenGrid<Content: View>: View {
    @ViewBuilder var content: Content
    @Environment(\.galleryColumnWidth) private var columnWidth

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: columnWidth + 24), spacing: 28, alignment: .top)],
            alignment: .leading, spacing: 28
        ) {
            content
        }
    }
}

/// Specimen content drawn exactly as in the inspector column: an inspector form that sizes to
/// its sections instead of scrolling, since the gallery page already scrolls.
struct InspectorHost<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        Form { content }
            .formStyle(.inspector(scrolls: false))
    }
}

/// A whole column (bars pinned over a scrolling form) at a fixed height, as it sits in a window.
struct ColumnHost<Content: View>: View {
    var height: CGFloat = 640
    @ViewBuilder var content: Content

    var body: some View {
        content.frame(height: height)
    }
}

/// A gallery note naming the state or variant a row shows: caption-sized and tertiary, a step
/// quieter than a field's own word label (secondary), and never the accent, which marks state.
struct StateCaption: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        KitText(text, role: .caption)
            .foregroundStyle(.tertiary)
            .lineLimit(1)
            .accessibilityHidden(true)
    }
}

/// A specimen row under a ``StateCaption``.
struct StateRow<Content: View>: View {
    let state: String
    let content: Content

    init(_ state: String, @ViewBuilder content: () -> Content) {
        self.state = state
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: FieldMetrics.labelSpacing) {
            StateCaption(state)
            content
        }
    }
}

/// Holds a value for a specimen, so specimens can be written inline and still respond.
struct WithState<Value, Content: View>: View {
    @State private var value: Value
    private let content: (Binding<Value>) -> Content

    init(_ initial: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
        _value = State(initialValue: initial)
        self.content = content
    }

    var body: some View { content($value) }
}

// MARK: - Sample data

/// Placeholder pictures made of system colors, for tiles, swatches and viewers.
enum SampleArt {
    static let gradients: [[Color]] = [
        [.pink, .orange], [.orange, .yellow], [.green, .mint], [.teal, .blue],
        [.blue, .indigo], [.indigo, .purple], [.purple, .pink], [.red, .pink],
        [.mint, .cyan], [.cyan, .blue], [.brown, .orange], [.gray, .black],
    ]

    static func gradient(_ index: Int) -> LinearGradient {
        LinearGradient(
            colors: gradients[index % gradients.count], startPoint: .topLeading,
            endPoint: .bottomTrailing)
    }

    static let gradientNames = [
        "Sunset", "Citrus", "Meadow", "Lagoon", "Twilight", "Dusk", "Orchid", "Ember", "Glacier",
        "Ocean", "Canyon", "Graphite",
    ]
}

/// Fixed sRGB colors for color specimens, so a hex reads the same in light and dark.
enum SampleColor {
    static let orange = Color(.sRGB, red: 1, green: 0.58, blue: 0)
    static let white = Color(.sRGB, red: 1, green: 1, blue: 1)
    static let blue = Color(.sRGB, red: 0, green: 0.48, blue: 1, opacity: 0.5)
    static let green = Color(.sRGB, red: 0.2, green: 0.78, blue: 0.35)
    static let yellow = Color(.sRGB, red: 1, green: 0.8, blue: 0)
    /// Figma's selection colors: white, green, blue.
    static let selection: [Color] = [
        white, Color(.sRGB, red: 0.4, green: 0.65, blue: 0.43), Color(.sRGB, red: 0.33, green: 0.6, blue: 0.85),
    ]
}

enum CornerStyle: String, CaseIterable, Hashable {
    case square = "Square", rounded = "Rounded", squircle = "Squircle"

    /// The kit's corner glyph for the style, for an icon segmented control.
    var glyph: KitGlyph {
        switch self {
        case .square: .cornerSquare
        case .rounded: .cornerRounded
        case .squircle: .cornerSquircle
        }
    }
}

enum BlendMode: String, CaseIterable, Hashable {
    case normal = "Normal", multiply = "Multiply", screen = "Screen", overlay = "Overlay"
    case softLight = "Soft Light", difference = "Difference"
}

enum Easing: String, CaseIterable, Hashable {
    case smooth = "Smooth", linear = "Linear", easeIn = "Ease In", easeOut = "Ease Out"
    case spring = "Spring"

    /// What the curve does, as the menu's second line.
    var detail: String {
        switch self {
        case .smooth: "Eases into the zoom and out of it"
        case .linear: "Moves at one speed"
        case .easeIn: "Starts slowly, ends at speed"
        case .easeOut: "Starts at speed, ends slowly"
        case .spring: "Overshoots a little and settles"
        }
    }
}

/// The easing curves as picker choices, each saying what it does in the menu.
struct EasingChoices: View {
    var body: some View {
        ForEach(Easing.allCases, id: \.self) { easing in
            Label {
                Text(easing.rawValue)
                Text(easing.detail)
            } icon: {
                EmptyView()
            }
            .tag(easing)
        }
    }
}

enum CanvasAspect: String, CaseIterable, Hashable {
    case original = "Original"
    case widescreen = "16:9", cinema = "2.39:1", classic = "4:3"
    case square = "1:1"
    case vertical = "9:16", portrait = "4:5"

    var purpose: String? {
        switch self {
        case .original: nil
        case .widescreen: "YouTube, TV"
        case .cinema: "Cinema"
        case .classic: "Presentations"
        case .square: "Feeds"
        case .vertical: "Reels, Shorts, TikTok"
        case .portrait: "Instagram posts"
        }
    }

    var systemImage: String {
        switch self {
        case .original: "film"
        case .widescreen, .cinema, .classic: "rectangle"
        case .square: "square"
        case .vertical, .portrait: "rectangle.portrait"
        }
    }
}

/// The canvas shapes as picker choices grouped by orientation, each saying where it's used.
struct CanvasAspectChoices: View {
    var body: some View {
        choice(.original)
        Section("Landscape") { ForEach([CanvasAspect.widescreen, .cinema, .classic], id: \.self, content: choice) }
        Section("Square") { choice(.square) }
        Section("Portrait") { ForEach([CanvasAspect.vertical, .portrait], id: \.self, content: choice) }
    }

    private func choice(_ aspect: CanvasAspect) -> some View {
        Label {
            Text(aspect.rawValue)
            if let purpose = aspect.purpose { Text(purpose) }
        } icon: {
            Image(systemName: aspect.systemImage)
        }
        .tag(aspect)
    }
}

enum FilmatteProjectPage: String, CaseIterable, InspectorPageItem {
    case project, graphics

    var title: LocalizedStringResource {
        switch self {
        case .project: "Project"
        case .graphics: "Graphics"
        }
    }

    var systemImage: String {
        switch self {
        case .project: "film"
        case .graphics: "rectangle.3.group"
        }
    }
}

enum FilmatteClipPage: String, CaseIterable, InspectorPageItem {
    case video, color, effects, audio, file

    var title: LocalizedStringResource {
        switch self {
        case .video: "Video"
        case .color: "Color"
        case .effects: "Effects"
        case .audio: "Audio"
        case .file: "File"
        }
    }

    var systemImage: String {
        switch self {
        case .video: "film"
        case .color: "camera.filters"
        case .effects: "sparkles"
        case .audio: "waveform"
        case .file: "doc.text"
        }
    }
}

enum ScreencapSettingsPage: String, CaseIterable, InspectorPageItem {
    case frame, cursor, zoom, captions, audio, animation

    var title: LocalizedStringResource {
        switch self {
        case .frame: "Frame"
        case .cursor: "Cursor"
        case .zoom: "Zoom"
        case .captions: "Captions"
        case .audio: "Audio"
        case .animation: "Animations"
        }
    }

    var systemImage: String {
        switch self {
        case .frame: "photo.artframe"
        case .cursor: "cursorarrow.rays"
        case .zoom: "plus.magnifyingglass"
        case .captions: "captions.bubble"
        case .audio: "speaker.wave.2"
        case .animation: "wand.and.stars"
        }
    }
}
