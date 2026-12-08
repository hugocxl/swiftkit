import SwiftUI
@_spi(Preview) import SwiftUIKit

extension InspectorGallery {
    @MainActor static var compositions: [GalleryEntry] {
        [figmaReference, filmatteProject, filmatteClip, screencapSettings, screencapSelection]
    }

    @MainActor static var figmaReference: GalleryEntry {
        composition(
            "figma-reference", "Figma Reference", systemImage: "square.on.square.dashed",
            summary: """
                The acceptance test of the inspector grammar: Figma's properties panel rebuilt from \
                the kit. Position (solid align groups, X/Y, rotation with rotate and flips), \
                Constraints, Auto layout (split W field, H dropdown, direction, 3×3 alignment, gap, \
                padding, an outlined select), Appearance (opacity, corner radius, blur), addable \
                Fill, Stroke and Effects, Selection colors, and an addable Layout grid. Every \
                control sits on one grid: two equal columns and the trailing accessory column.
                """
        ) {
            HStack(alignment: .top, spacing: Spacing.xLarge) {
                Specimen(title: "The panel") {
                    ColumnHost(height: 1180) { FigmaReferencePanel() }
                }
                Specimen(title: "Field states", note: "Rest, hover, focus and disabled, drawn with previewFieldState.") {
                    InspectorHost { FieldStatesSpecimen() }
                }
            }
        } window: {
            FigmaReferenceWindow()
        }
    }

    @MainActor static var filmatteProject: GalleryEntry {
        composition(
            "filmatte-project-inspector", "Filmatte Project Inspector", systemImage: "film.stack",
            summary: """
                A document's inspector with nothing selected, as Filmatte's: pages in the page bar; \
                the project's facts as plain rows; the aspect ratio as a dropdown with its shape as \
                the prefix; a section switched off; an action on the grid; a status row over a \
                level meter; footers only where they change a decision. The Graphics page is a \
                run of addable sections. Replaces Filmatte's ProjectInspector.
                """
        ) {
            HStack(alignment: .top, spacing: Spacing.xLarge) {
                Specimen(title: "Project page") {
                    ColumnHost(height: 1000) { FilmatteProjectInspector(initialPage: .project) }
                }
                Specimen(title: "Graphics page") {
                    ColumnHost(height: 1000) { FilmatteProjectInspector(initialPage: .graphics) }
                }
            }
        } window: {
            FilmatteWindow(title: "Untitled Project") { FilmatteProjectInspector(initialPage: .project) }
        }
    }

    @MainActor static var filmatteClip: GalleryEntry {
        composition(
            "filmatte-clip-inspector", "Filmatte Clip Inspector", systemImage: "film",
            summary: """
                A selected clip's inspector, as Filmatte's: Video with Transform (scale slider, \
                X/Y, rotation with rotate and flip actions, Fit and Fill), Cropping as four \
                prefixed fields, Composite as a blend dropdown beside an opacity field, Speed as a \
                split field with presets beside the duration it gives; Color with bipolar \
                sliders; Effects as an addable section. Every slider and field commits once per \
                gesture. Replaces Filmatte's ClipInspector.
                """
        ) {
            HStack(alignment: .top, spacing: Spacing.xLarge) {
                Specimen(title: "Video page") {
                    ColumnHost(height: 1000) { FilmatteClipInspector(initialPage: .video) }
                }
                Specimen(title: "Color page") {
                    ColumnHost(height: 1000) { FilmatteClipInspector(initialPage: .color) }
                }
                Specimen(title: "Effects page") {
                    ColumnHost(height: 1000) { FilmatteClipInspector(initialPage: .effects) }
                }
            }
        } window: {
            FilmatteWindow(title: "Untitled Project") { FilmatteClipInspector(initialPage: .video) }
        }
    }

    @MainActor static var screencapSettings: GalleryEntry {
        composition(
            "screencap-settings-sidebar", "Screencap Settings Sidebar", systemImage: "photo.artframe",
            summary: """
                A settings column of pages, as Screencap's left sidebar, in the same grammar as \
                Filmatte's inspector: Frame with the aspect-ratio dropdown, a fill dropdown over \
                swatches and its blur, a padding slider, corner tiles and a shadow that switches \
                off with its numbers side by side; Captions with progress, a warning, a color field \
                and a 3×3 position grid beside its fields. With nothing selected, the window's \
                inspector shows an empty state under its header bar. Replaces Screencap's \
                EditorSidebarLeft.
                """
        ) {
            HStack(alignment: .top, spacing: Spacing.xLarge) {
                Specimen(title: "Frame page") {
                    ColumnHost(height: 1000) { ScreencapSettingsSidebar(initialPage: .frame) }
                }
                Specimen(title: "Captions page") {
                    ColumnHost(height: 1000) { ScreencapSettingsSidebar(initialPage: .captions) }
                }
                Specimen(title: "Inspector, nothing selected") {
                    ColumnHost(height: 1000) { ScreencapNoSelection() }
                }
            }
        } window: {
            ScreencapWindow {
                ScreencapSettingsSidebar(initialPage: .frame)
            } inspector: {
                ScreencapNoSelection()
            }
        }
    }

    @MainActor static var screencapSelection: GalleryEntry {
        composition(
            "screencap-selection-inspector", "Screencap Selection Inspector",
            systemImage: "plus.magnifyingglass",
            summary: """
                A selection's inspector under a header bar, as Screencap's with a zoom selected: \
                a section switched off whose rows stay, disabled; options as checkboxes with \
                details; the easing as a dropdown whose menu says what each curve does; a \
                destructive action on the grid in a last, untitled section. Replaces Screencap's \
                EditorSidebarRight.
                """
        ) {
            Specimen(title: "The column at inspector width") {
                ColumnHost(height: 760) { ScreencapZoomInspector() }
            }
        } window: {
            ScreencapWindow {
                ScreencapSettingsSidebar(initialPage: .zoom)
            } inspector: {
                ScreencapZoomInspector()
            }
        }
    }
}

// MARK: - Figma reference

enum LayoutDirection3: String, CaseIterable, Hashable {
    case vertical, horizontal, wrap

    var title: LocalizedStringResource {
        switch self {
        case .vertical: "Vertical"
        case .horizontal: "Horizontal"
        case .wrap: "Wrap"
        }
    }

    var systemImage: String {
        switch self {
        case .vertical: "arrow.down"
        case .horizontal: "arrow.right"
        case .wrap: "arrow.turn.down.left"
        }
    }
}

struct FigmaReferencePanel: View {
    @State private var x = 10.0
    @State private var y = 504.0
    @State private var constrains = false
    @State private var rotation = 0.0
    @State private var pinned: Edge.Set = [.leading, .top]
    @State private var suggestions = true
    @State private var width = 370.0
    @State private var direction = LayoutDirection3.vertical
    @State private var alignment = AnchorPosition.top
    @State private var gap = 15.0
    @State private var paddingH = 0.0
    @State private var paddingV = 0.0
    @State private var independentPadding = false
    @State private var isVisible = true
    @State private var opacity = 1.0
    @State private var corner = 0.0
    @State private var independentCorners = false
    @State private var blur = ""
    @State private var blurAmount = 0.382

    var body: some View {
        Form {
            InspectorSection("Position") {
                FieldRow {
                    // The outline bars: thin as Figma's, in the panel's one outline weight.
                    IconActionGroup {
                        IconButton("Align Left", glyph: .alignLeft) {}
                        IconButton("Align Horizontal Centers", glyph: .alignHorizontalCenter) {}
                        IconButton("Align Right", glyph: .alignRight) {}
                    }
                    IconActionGroup {
                        IconButton("Align Top", glyph: .alignTop) {}
                        IconButton("Align Vertical Centers", glyph: .alignVerticalCenter) {}
                        IconButton("Align Bottom", glyph: .alignBottom) {}
                    }
                } accessory: {
                    IconButton("More Alignment Options", systemImage: "ellipsis") {}
                }
                FieldRow {
                    NumberField("X Position", prefix: "X", value: $x)
                    NumberField("Y Position", prefix: "Y", value: $y)
                } accessory: {
                    IconToggle("Constraints", systemImage: "plus.viewfinder", isOn: $constrains)
                }
                FieldRow {
                    NumberField("Rotation", prefix: .symbol("angle"), value: $rotation, in: -180...180, format: .value(unit: "°"))
                    IconActionGroup {
                        IconButton("Rotate 90°", systemImage: "rotate.right") { rotation = rotation + 90 > 180 ? rotation - 270 : rotation + 90 }
                        IconButton("Flip Horizontal", glyph: .flipHorizontal) {}
                        IconButton("Flip Vertical", glyph: .flipVertical) {}
                    }
                }
            }
            InspectorSection("Constraints") {
                FieldRow {
                    ConstraintsBox("Constraints", selection: $pinned)
                    VStack(spacing: FieldMetrics.rowGap) {
                        DropdownField("Horizontal Constraint", prefix: .symbol("arrow.left.to.line"), value: "Left") {
                            Button("Left") {}
                            Button("Right") {}
                            Button("Left and Right") {}
                            Button("Center") {}
                            Button("Scale") {}
                        }
                        DropdownField("Vertical Constraint", prefix: .symbol("arrow.up.to.line"), value: "Top") {
                            Button("Top") {}
                            Button("Bottom") {}
                            Button("Top and Bottom") {}
                            Button("Center") {}
                            Button("Scale") {}
                        }
                    }
                    .fieldVariant(.outlined)
                }
            }
            InspectorSection("Auto layout") {
                FieldRow {
                    NumberField("Width", prefix: "W", value: $width, in: 0...10_000) {
                        Button("Fixed Width") {}
                        Button("Hug Contents") {}
                        Button("Fill Container") {}
                    }
                    DropdownField("Height", prefix: "H", value: "Hug") {
                        Button("Fixed Height") {}
                        Button("Hug Contents") {}
                        Button("Fill Container") {}
                    }
                }
                FieldRow {
                    VStack(spacing: FieldMetrics.rowGap) {
                        IconSegmentedControl(
                            "Direction", selection: $direction, options: LayoutDirection3.allCases,
                            optionTitle: { Text($0.title) }, systemImage: { $0.systemImage })
                        NumberField("Gap", prefix: .symbol("line.3.horizontal"), value: $gap, in: 0...1000) {
                            Button("Auto") {}
                            Divider()
                            ForEach([0, 4, 8, 12, 16, 24], id: \.self) { preset in
                                Button("\(preset)") { gap = Double(preset) }
                            }
                        }
                    }
                    AlignmentGrid("Alignment", selection: $alignment)
                } accessory: {
                    IconButton("Auto Layout Settings", systemImage: "slider.vertical.3") {}
                }
                FieldRow {
                    NumberField("Horizontal Padding", prefix: .symbol("distribute.horizontal"), value: $paddingH, in: 0...1000)
                    NumberField("Vertical Padding", prefix: .symbol("distribute.vertical"), value: $paddingV, in: 0...1000)
                } accessory: {
                    IconToggle("Independent Padding", systemImage: "square.dashed", isOn: $independentPadding)
                }
                FieldRow {
                    DropdownField("Overflow", prefix: .symbol("crop"), value: "Show content") {
                        Button("Show Content") {}
                        Button("Clip Content") {}
                    }
                    .fieldVariant(.outlined)
                }
            } accessory: {
                IconButton("Collapse Auto Layout", glyph: .collapse) {}
                IconToggle("Auto Layout Suggestions", systemImage: "rectangle.badge.checkmark", isOn: $suggestions)
            }
            InspectorSection("Appearance") {
                FieldRow {
                    NumberField("Opacity", prefix: .symbol("checkerboard.rectangle"), value: $opacity, in: 0...1, format: .value(unit: "%", scale: 100))
                    NumberField("Corner Radius", prefix: .cornerRadius, value: $corner, in: 0...1000)
                } accessory: {
                    IconToggle("Independent Corners", systemImage: "viewfinder", isOn: $independentCorners)
                }
                FieldRow {
                    TextValueField("Blur", text: $blur, prefix: .symbol("asterisk"))
                    NumberField("Blur Amount", prefix: .symbol("play"), value: $blurAmount, in: 0...1, format: .value(unit: "%", fractionDigits: 1, scale: 100))
                }
            } accessory: {
                IconToggle("Visible", systemImage: "eye", offSystemImage: "eye.slash", isOn: $isVisible)
                IconButton("Blend Mode", systemImage: "drop") {}
            }
            InspectorSection("Fill", onAdd: {}) {}
            InspectorSection("Stroke", onAdd: {}) {}
            InspectorSection("Effects", onAdd: {}) {}
            InspectorSection("Selection colors") {
            } accessory: {
                HStack(spacing: Spacing.small) {
                    ForEach(SampleColor.selection.indices, id: \.self) { index in
                        Circle()
                            .fill(SampleColor.selection[index])
                            .frame(width: InspectorMetrics.Control.swatchDiameter, height: InspectorMetrics.Control.swatchDiameter)
                            .pictureTile(isSelected: false, in: Circle())
                    }
                    KitText("+4", role: .body)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .frame(minWidth: FieldMetrics.accessoryWidth)
                        .help("4 more colors")
                }
            }
            InspectorSection("Layout grid", onAdd: {}) {}
        }
        .formStyle(.inspector)
    }
}

/// The field states side by side, so rest, hover, focus and disabled can be compared at once.
struct FieldStatesSpecimen: View {
    var body: some View {
        InspectorSection("States") {
            ForEach(FieldState.allCases, id: \.self) { state in
                StateRow(String(describing: state).capitalized) {
                    FieldRow {
                        WithState(370.0) { NumberField("Width", prefix: "W", value: $0) }
                        DropdownField("Height", prefix: "H", value: "Hug") { Button("Fixed") {} }
                    }
                    .previewFieldState(state == .disabled ? nil : state)
                    .disabled(state == .disabled)
                }
            }
            StateRow("Outlined · rest, hover") {
                FieldRow {
                    DropdownField("Overflow", prefix: .symbol("crop"), value: "Clip") { Button("Show Content") {} }
                    DropdownField("Overflow", prefix: .symbol("crop"), value: "Clip") { Button("Show Content") {} }
                        .previewFieldState(.hovered)
                }
                .fieldVariant(.outlined)
            }
        }
    }
}

/// A design tool's window: layers in the sidebar, the canvas, the properties panel trailing.
struct FigmaReferenceWindow: View {
    @State private var layer: String? = "Card"
    @FocusState private var canvasFocused: Bool

    var body: some View {
        NavigationSplitView {
            List(selection: $layer) {
                Section("Layers") {
                    ForEach(["Card", "Title", "Body", "Button", "Background"], id: \.self) { name in
                        SidebarRow(name, systemImage: name == "Card" ? "square.grid.3x1.below.line.grid.1x2" : "textformat").tag(name)
                    }
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: ColumnWidth.sidebar.min, ideal: ColumnWidth.sidebar.ideal, max: ColumnWidth.sidebar.max)
        } detail: {
            ZStack {
                Rectangle().fill(.background.secondary)
                RoundedRectangle(cornerRadius: Radius.card)
                    .fill(.background)
                    .overlay { RoundedRectangle(cornerRadius: Radius.card).strokeBorder(.tint, lineWidth: 1) }
                    .frame(width: 370, height: 260)
            }
            .focusable()
            .focusEffectDisabled()
            .focused($canvasFocused)
        }
        .navigationTitle("Card")
        .defaultFocus($canvasFocused, true)
        .inspector(isPresented: .constant(true)) {
            FigmaReferencePanel()
                .inspectorColumnWidth(min: ColumnWidth.inspector.min, ideal: ColumnWidth.inspector.ideal, max: ColumnWidth.inspector.max)
        }
    }
}

// MARK: - Filmatte

struct FilmatteProjectInspector: View {
    @State private var page: FilmatteProjectPage
    @State private var aspect = CanvasAspect.widescreen
    @State private var dialogue = false
    @State private var isolation = 0.6
    @State private var language = "English (United States)"

    init(initialPage: FilmatteProjectPage) {
        _page = State(initialValue: initialPage)
    }

    var body: some View {
        Form {
            switch page {
            case .project: projectPage
            case .graphics: graphicsPage
            }
        }
        .formStyle(.inspector)
        .inspectorPageBar(selection: $page, pages: FilmatteProjectPage.allCases)
    }

    @ViewBuilder private var projectPage: some View {
        InspectorSection("Project") {
            InspectorValueList([
                "Name": "Untitled Project", "Duration": "00:00:51:17", "Size": "1920 × 1080",
                "Frame Rate": "24 fps", "Clips": "46", "Video Tracks": "1", "Audio Tracks": "2",
            ])
        }
        InspectorSection("Canvas") {
            FieldRow {
                DropdownField("Aspect Ratio", prefix: .symbol(aspect.systemImage), selection: $aspect) {
                    CanvasAspectChoices()
                }
            }
        } footer: {
            Text("Clips are fitted inside the frame; use Transform › Fill to cover it.")
        }
        InspectorSection("Dialogue Processing", isOn: $dialogue) {
            SliderField("Isolation", prefix: .symbol("waveform"), value: $isolation, in: 0...1, format: .value(unit: "%", scale: 100), defaultValue: 0.6)
        } footer: {
            Text("Treats dialogue and voiceovers; music keeps its character.")
        }
        InspectorSection("Captions") {
            FieldRow {
                DropdownField("Language", prefix: .symbol("globe"), selection: $language) {
                    ForEach(["English (United States)", "English (United Kingdom)", "French (France)", "Spanish (Spain)"], id: \.self) {
                        Text($0).tag($0)
                    }
                }
            }
        } actions: {
            Button("Generate Captions", systemImage: "captions.bubble") {}
        }
        InspectorSection("Voiceover") {
            InspectorStatusRow(status: "Ready") {
                Button("Record", systemImage: "record.circle") {}
            }
            LevelMeter("Input Level", level: 0.08)
        } footer: {
            Text("Use headphones so the video’s sound isn’t recorded.")
        }
    }

    /// Lists that gain items are addable sections, never an empty state.
    @ViewBuilder private var graphicsPage: some View {
        InspectorSection("Titles", onAdd: {}) {}
        InspectorSection("Lower Thirds", onAdd: {}) {}
        InspectorSection("Callouts", onAdd: {}) {}
    }
}

struct FilmatteClipInspector: View {
    /// The clip's length at normal speed, in seconds.
    private static let sourceDuration = 72.1

    @State private var page: FilmatteClipPage
    @State private var transform = true
    @State private var scale = 1.18
    @State private var horizontal = 0.0
    @State private var vertical = -64.0
    @State private var rotation = 0.0
    @State private var cropping = true
    @State private var crop = (left: 0.0, right: 0.0, top: 0.1, bottom: 0.1)
    @State private var composite = true
    @State private var blend = BlendMode.normal
    @State private var opacity = 1.0
    @State private var speed = 1.5
    @State private var exposure = 0.3
    @State private var contrast = 0.0
    @State private var saturation = 1.0
    @State private var volume = -3.0

    init(initialPage: FilmatteClipPage) {
        _page = State(initialValue: initialPage)
    }

    var body: some View {
        Form { pageContent }
            .formStyle(.inspector)
            .inspectorPageBar(selection: $page, pages: FilmatteClipPage.allCases)
    }

    @ViewBuilder private var pageContent: some View {
        switch page {
        case .video: videoPage
        case .color:
            InspectorSection("Color Adjustments", isOn: .constant(true), isDefault: exposure == 0 && contrast == 0 && saturation == 1, onReset: { exposure = 0; contrast = 0; saturation = 1 }) {
                SliderField("Exposure", prefix: .symbol("sun.max"), value: $exposure, in: -2...2, step: 0.1, format: .value(fractionDigits: 1), defaultValue: 0)
                SliderField("Contrast", prefix: .symbol("circle.righthalf.filled"), value: $contrast, in: -1...1, format: .value(scale: 100), defaultValue: 0)
                SliderField("Saturation", prefix: .symbol("drop.halffull"), value: $saturation, in: 0...2, format: .value(unit: "%", scale: 100), defaultValue: 1)
            }
            InspectorSection("Look", onAdd: {}) {}
        case .effects:
            InspectorSection("Effects", onAdd: {}) {}
        case .audio:
            InspectorSection("Volume", isDefault: volume == 0, onReset: { volume = 0 }) {
                SliderField("Volume", prefix: .symbol("speaker.wave.2"), value: $volume, in: -60...12, step: 0.5, format: .value(unit: "dB", fractionDigits: 1), defaultValue: 0)
            }
        case .file:
            InspectorSection("Clip") {
                InspectorValueList(["Name": "Interview A", "Start": "00:00:04:12", "End": "00:01:16:16", "Duration": "00:00:48:03", "Speed": "1.5×"])
            }
        }
    }

    @ViewBuilder private var videoPage: some View {
        InspectorSection("Transform", isOn: $transform, isDefault: scale == 1 && horizontal == 0 && vertical == 0 && rotation == 0, onReset: resetTransform) {
            SliderField("Scale", prefix: .symbol("arrow.up.left.and.arrow.down.right"), value: $scale, in: 0.1...4, format: .value(unit: "%", scale: 100), defaultValue: 1)
            FieldRow {
                // Pixels, as every position in the app: the unit is in the help, not the field.
                NumberField("Horizontal Position", prefix: "X", value: $horizontal)
                    .help("Horizontal position, in pixels")
                NumberField("Vertical Position", prefix: "Y", value: $vertical)
                    .help("Vertical position, in pixels")
            }
            FieldRow {
                NumberField("Rotation", prefix: .symbol("angle"), value: $rotation, in: -180...180, format: .value(unit: "°"))
                IconActionGroup {
                    IconButton("Rotate 90°", systemImage: "rotate.right") { rotation = rotation + 90 > 180 ? rotation - 270 : rotation + 90 }
                    IconButton("Flip Horizontal", glyph: .flipHorizontal) {}
                    IconButton("Flip Vertical", glyph: .flipVertical) {}
                }
            }
        } actions: {
            Button("Fit", systemImage: "arrow.down.right.and.arrow.up.left.rectangle") {}
            Button("Fill", systemImage: "arrow.up.left.and.arrow.down.right.rectangle") {}
        }
        InspectorSection("Cropping", isOn: $cropping, isDefault: crop == (0, 0, 0, 0), onReset: { crop = (0, 0, 0, 0) }) {
            FieldRow {
                NumberField("Left", prefix: "L", value: $crop.left, in: 0...0.9, format: .value(unit: "%", scale: 100))
                NumberField("Right", prefix: "R", value: $crop.right, in: 0...0.9, format: .value(unit: "%", scale: 100))
            }
            FieldRow {
                NumberField("Top", prefix: "T", value: $crop.top, in: 0...0.9, format: .value(unit: "%", scale: 100))
                NumberField("Bottom", prefix: "B", value: $crop.bottom, in: 0...0.9, format: .value(unit: "%", scale: 100))
            }
        }
        InspectorSection("Composite", isOn: $composite, isDefault: blend == .normal && opacity == 1, onReset: { blend = .normal; opacity = 1 }) {
            // On the grid, as Figma's opacity and radius: in a narrow column the blend field
            // drops its prefix glyph before "Normal" would truncate.
            FieldRow {
                DropdownField("Blend Mode", prefix: .symbol("drop"), selection: $blend) {
                    ForEach(BlendMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                NumberField("Opacity", prefix: .symbol("checkerboard.rectangle"), value: $opacity, in: 0...1, format: .value(unit: "%", scale: 100))
            }
        }
        InspectorSection("Speed", isDefault: speed == 1, onReset: { speed = 1 }) {
            FieldRow {
                NumberField("Speed", prefix: .symbol("gauge.with.dots.needle.50percent"), value: $speed, in: 0.1...10, step: 0.05, format: .value(unit: "×", fractionDigits: 2)) {
                    ForEach([0.25, 0.5, 1, 1.5, 2, 4], id: \.self) { preset in
                        Button(UnitValueFormatStyle(unit: "×", fractionDigits: 2).format(preset)) { speed = preset }
                    }
                }
                NumberField("Duration", prefix: .symbol("clock"), value: duration, in: 1...721, step: 0.1, format: .value(unit: "s", fractionDigits: 1))
            }
        }
    }

    /// The clip's playing time at its speed; typing a time sets the speed that gives it.
    private var duration: Binding<Double> {
        Binding(
            get: { Self.sourceDuration / speed },
            set: { speed = min(max(Self.sourceDuration / $0, 0.1), 10) })
    }

    private func resetTransform() {
        scale = 1
        horizontal = 0
        vertical = 0
        rotation = 0
    }
}

/// Filmatte's window: media in the sidebar, the viewer over a timeline, the inspector trailing.
struct FilmatteWindow<Inspector: View>: View {
    let title: String
    @ViewBuilder var inspector: Inspector
    @State private var media: String? = "Interview A"
    @FocusState private var canvasFocused: Bool

    var body: some View {
        NavigationSplitView {
            List(selection: $media) {
                Section("Media") {
                    ForEach(["Interview A", "Interview B", "B-Roll Street", "B-Roll Office", "Drone Intro"], id: \.self) { name in
                        SidebarRow(name, systemImage: "film").tag(name)
                    }
                }
                Section("Audio") {
                    SidebarRow("Music Bed", systemImage: "music.note").tag("Music Bed")
                    SidebarRow("Room Tone", systemImage: "waveform").tag("Room Tone")
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: ColumnWidth.sidebar.min, ideal: ColumnWidth.sidebar.ideal, max: ColumnWidth.sidebar.max)
        } detail: {
            VStack(spacing: 0) {
                ViewerPlaceholder(gradient: 3, symbol: "person.2.fill")
                    .focusable()
                    .focusEffectDisabled()
                    .focused($canvasFocused)
                Divider()
                TimelinePlaceholder()
            }
        }
        .navigationTitle(title)
        // The canvas takes focus when the window opens, not the inspector's first value field.
        .defaultFocus($canvasFocused, true)
        .toolbar {
            ToolbarItem {
                Button("Export", systemImage: "square.and.arrow.up") {}
                    .help("Export")
            }
        }
        .inspector(isPresented: .constant(true)) {
            inspector
                .inspectorColumnWidth(min: ColumnWidth.inspector.min, ideal: ColumnWidth.inspector.ideal, max: ColumnWidth.inspector.max)
        }
    }
}

// MARK: - Screencap

struct ScreencapSettingsSidebar: View {
    @State private var page: ScreencapSettingsPage
    @State private var aspect = CanvasAspect.widescreen
    @State private var fill = "Gradient"
    @State private var gradient = 3
    @State private var blur = 0.0
    @State private var padding = 64.0
    @State private var corners = CornerStyle.rounded
    @State private var shadow = true
    @State private var shadowOpacity = 0.35
    @State private var shadowRadius = 24.0
    @State private var position = AnchorPosition.bottom
    @State private var margin = 48.0
    @State private var textSize = 32.0
    @State private var textColor = SampleColor.white
    @State private var weight = "Bold"
    @State private var showCaptions = true
    @State private var cursorScale = 1.5
    @State private var autoZoom = true
    @State private var zoomLevel = 2.0
    @State private var systemAudio = true
    @State private var systemVolume = 0.0
    @State private var microphone = true
    @State private var micVolume = -6.0
    @State private var reduceNoise = true
    @State private var easing = Easing.smooth
    @State private var animationDuration = 0.6

    init(initialPage: ScreencapSettingsPage) {
        _page = State(initialValue: initialPage)
    }

    var body: some View {
        Form { pageContent }
            .formStyle(.inspector)
            .inspectorPageBar(selection: $page, pages: ScreencapSettingsPage.allCases)
    }

    @ViewBuilder private var pageContent: some View {
        switch page {
        case .frame: framePage
        case .captions: captionsPage
        case .cursor:
            InspectorSection("Cursor", isDefault: cursorScale == 1, onReset: { cursorScale = 1 }) {
                SliderField("Size", prefix: .symbol("arrow.up.left.and.arrow.down.right"), value: $cursorScale, in: 0.5...3, step: 0.1, format: .value(unit: "×", fractionDigits: 1), defaultValue: 1)
            }
        case .zoom:
            InspectorSection("Auto Zoom", isOn: $autoZoom) {
                SliderField("Zoom Level", prefix: .symbol("plus.magnifyingglass"), value: $zoomLevel, in: 1...4, step: 0.1, format: .value(unit: "×", fractionDigits: 1), defaultValue: 2)
            }
        case .audio:
            InspectorSection("System Audio", isOn: $systemAudio) {
                SliderField("Volume", prefix: .symbol("speaker.wave.2"), value: $systemVolume, in: -60...12, step: 0.5, format: .value(unit: "dB", fractionDigits: 1), defaultValue: 0)
            }
            InspectorSection("Microphone", isOn: $microphone) {
                SliderField("Volume", prefix: .symbol("mic"), value: $micVolume, in: -60...12, step: 0.5, format: .value(unit: "dB", fractionDigits: 1), defaultValue: 0)
                InspectorToggle("Reduce Noise", isOn: $reduceNoise)
            }
        case .animation:
            InspectorSection("Transitions") {
                FieldRow {
                    DropdownField("Easing", prefix: .symbol("point.bottomleft.forward.to.point.topright.scurvepath"), selection: $easing) {
                        EasingChoices()
                    }
                    NumberField("Duration", prefix: .symbol("clock"), value: $animationDuration, in: 0.1...3, format: .value(unit: "s", fractionDigits: 1))
                }
            }
        }
    }

    @ViewBuilder private var framePage: some View {
        InspectorSection("Canvas") {
            FieldRow {
                DropdownField("Aspect Ratio", prefix: .symbol(aspect.systemImage), selection: $aspect) {
                    CanvasAspectChoices()
                }
            }
        }
        InspectorSection("Background") {
            FieldRow {
                DropdownField("Fill", prefix: .symbol("paintbrush"), selection: $fill) {
                    ForEach(["Wallpaper", "Gradient", "Color", "Image"], id: \.self) { Text($0).tag($0) }
                    Divider()
                    Text("None").tag("None")
                }
            }
            SwatchGrid("Background", selection: $gradient, options: Array(0..<12), optionTitle: { Text(SampleArt.gradientNames[$0]) }) {
                SampleArt.gradient($0)
            }
            FieldRow {
                NumberField("Background Blur", prefix: .symbol("asterisk"), value: $blur, in: 0...100)
                    .help("Background blur, in pixels")
                Spacer()
            }
        }
        InspectorSection("Window", isDefault: padding == 64 && corners == .rounded, onReset: { padding = 64; corners = .rounded }) {
            // Pixels, as every length in the app: the unit is in the help, not the field.
            SliderField("Padding", prefix: .symbol("distribute.horizontal"), value: $padding, in: 0...200, defaultValue: 64)
                .help("Padding around the window, in pixels")
            FieldRow {
                IconSegmentedControl("Corners", selection: $corners, options: CornerStyle.allCases, optionTitle: { Text($0.rawValue) }, glyph: \.glyph)
                Spacer()
            }
        }
        InspectorSection("Shadow", isOn: $shadow) {
            FieldRow {
                NumberField("Shadow Opacity", prefix: .symbol("checkerboard.rectangle"), value: $shadowOpacity, in: 0...1, format: .value(unit: "%", scale: 100))
                NumberField("Shadow Blur", prefix: .symbol("asterisk"), value: $shadowRadius, in: 0...100)
                    .help("Shadow blur, in pixels")
            }
        }
    }

    @ViewBuilder private var captionsPage: some View {
        InspectorSection("Transcript") {
            InspectorProgressRow("Transcribing…", value: 0.62, onCancel: {})
            InspectorMessage("The microphone was muted for part of the recording.", kind: .warning)
        } actions: {
            Button("Clear Captions", systemImage: "trash", role: .destructive) {}
        }
        InspectorSection("Captions", isOn: $showCaptions) {
            FieldRow {
                ColorField("Text Color", selection: $textColor, palette: [.white, .black, .yellow, .orange])
            }
            FieldRow {
                NumberField("Text Size", prefix: .symbol("textformat.size"), value: $textSize, in: 8...120, format: .value(unit: "pt"))
                DropdownField("Weight", prefix: .symbol("bold"), selection: $weight) {
                    ForEach(["Regular", "Bold", "Heavy"], id: \.self) { Text($0).tag($0) }
                }
            }
        }
        InspectorSection("Placement") {
            FieldRow {
                AlignmentGrid("Position", selection: $position, axis: .vertical)
                VStack(spacing: FieldMetrics.rowGap) {
                    NumberField("Margin", prefix: .symbol("distribute.vertical"), value: $margin, in: 0...400)
                        .help("Margin from the frame's edge, in pixels")
                    DropdownField("Width", prefix: .symbol("arrow.left.and.right"), value: "Auto") {
                        Button("Auto") {}
                        Button("Full Width") {}
                    }
                }
            }
        }
    }
}

/// Screencap's inspector with nothing selected: the empty state instead of a form.
struct ScreencapNoSelection: View {
    var body: some View {
        InspectorEmptyState(
            "No Selection", systemImage: "cursorarrow.rays",
            description: "Select a zoom, layout or mask on the timeline to edit it.")
            .inspectorHeaderBar(title: "Timeline")
    }
}

struct ScreencapZoomInspector: View {
    @State private var enabled = false
    @State private var follow = true
    @State private var scale = 2.0
    @State private var easing = Easing.smooth
    @State private var skipStart = false
    @State private var skipEnd = false

    var body: some View {
        Form {
            InspectorSection("Magnification", isOn: $enabled) {
                SliderField("Zoom Level", prefix: .symbol("plus.magnifyingglass"), value: $scale, in: 1...4, step: 0.1, format: .value(unit: "×", fractionDigits: 1), defaultValue: 2)
                InspectorToggle("Follow Cursor", detail: "Off, the zoom holds where it starts.", isOn: $follow)
            }
            InspectorSection("Easing") {
                FieldRow {
                    DropdownField("Curve", prefix: .symbol("point.bottomleft.forward.to.point.topright.scurvepath"), selection: $easing) {
                        EasingChoices()
                    }
                }
            }
            InspectorSection("Transitions") {
                InspectorToggle("Skip Start Animation", isOn: $skipStart)
                InspectorToggle("Skip End Animation", isOn: $skipEnd)
            }
            InspectorSection {
            } actions: {
                Button("Delete Zoom", systemImage: "trash", role: .destructive) {}
            }
        }
        .formStyle(.inspector)
        .inspectorHeaderBar(title: "Zoom", onBack: {})
    }
}

/// Screencap's window: settings in the sidebar, the recording on black, the selection trailing.
struct ScreencapWindow<Sidebar: View, Inspector: View>: View {
    @ViewBuilder var sidebar: Sidebar
    @ViewBuilder var inspector: Inspector
    @FocusState private var canvasFocused: Bool

    var body: some View {
        NavigationSplitView {
            sidebar
                .navigationSplitViewColumnWidth(min: ColumnWidth.sidebar.min, ideal: ColumnWidth.sidebar.ideal, max: ColumnWidth.sidebar.max)
        } detail: {
            VStack(spacing: 0) {
                ViewerPlaceholder(gradient: 3, symbol: "macwindow")
                    .focusable()
                    .focusEffectDisabled()
                    .focused($canvasFocused)
                Divider()
                TimelinePlaceholder()
            }
        }
        .navigationTitle("Product Demo")
        // The canvas takes focus when the window opens, not the sidebar's first value field.
        .defaultFocus($canvasFocused, true)
        .toolbar {
            ToolbarItem {
                Button("Export", systemImage: "square.and.arrow.up") {}
                    .help("Export")
            }
        }
        .inspector(isPresented: .constant(true)) {
            inspector
                .inspectorColumnWidth(min: ColumnWidth.inspector.min, ideal: ColumnWidth.inspector.ideal, max: ColumnWidth.inspector.max)
        }
    }
}

// MARK: - Placeholders

/// The viewer on black, edge to edge, with a picture made of a gradient and a symbol.
struct ViewerPlaceholder: View {
    let gradient: Int
    let symbol: String

    var body: some View {
        ZStack {
            Color.black
            SampleArt.gradient(gradient)
                .aspectRatio(16 / 9, contentMode: .fit)
                .overlay {
                    Image(systemName: symbol)
                        .textRole(.title).imageScale(.large)
                        .imageScale(.large)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(Spacing.xLarge)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// A few tracks of clips in system colors, so the window reads as an editor.
struct TimelinePlaceholder: View {
    private let tracks: [(color: Color, widths: [CGFloat])] = [
        (.purple, [90, 140, 60]), (.indigo, [220, 120, 180, 90]), (.green, [300, 160]),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            ForEach(tracks.indices, id: \.self) { index in
                HStack(spacing: Spacing.xxSmall) {
                    ForEach(tracks[index].widths.indices, id: \.self) { clip in
                        RoundedRectangle(cornerRadius: Radius.small)
                            .fill(tracks[index].color.opacity(0.55))
                            .frame(width: tracks[index].widths[clip], height: 26)
                    }
                }
            }
        }
        .padding(Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 140, alignment: .top)
    }
}
