import SwiftUI
import SwiftUIKit

// Filmatte's media sidebar and Screencap's element browser, rebuilt from the kit.

struct MediaWindow: View {
    let isEmpty: Bool
    @State private var settings = GallerySettings.shared

    var body: some View {
        NavigationSplitView {
            MediaSidebarSample(isEmpty: isEmpty)
                .navigationSplitViewColumnWidth(min: ColumnWidth.sidebar.min, ideal: 260, max: ColumnWidth.sidebar.max)
        } detail: {
            MediaViewerPlaceholder(isEmpty: isEmpty)
        }
        .navigationTitle("Harbour Film")
        // Filmatte is a dark app; an appearance chosen in the gallery still wins.
        .preferredColorScheme(settings.colorScheme ?? .dark)
    }
}

/// Filmatte's sidebar: searchable media, a bottom bar while clips analyze, or the empty state.
struct MediaSidebarSample: View {
    let isEmpty: Bool
    @State private var selection: Set<String> = ["a"]
    @State private var filter = ""

    var body: some View {
        Group {
            if isEmpty {
                InspectorEmptyState(
                    "No Media", systemImage: "photo.on.rectangle.angled",
                    description: "Drop video, images or audio here. They're copied into the project, so it keeps working if the originals move."
                ) {
                    Button("Import Media…", systemImage: "square.and.arrow.down") {}
                }
            } else {
                List(selection: $selection) {
                    ForEach(filtered) { item in
                        item.row.tag(item.id)
                    }
                }
                .listStyle(.sidebar)
                .contextMenu(forSelectionType: String.self) { ids in
                    Button(ids.count > 1 ? "Add \(ids.count) Items to Timeline" : "Add to Timeline") {}
                    Button("Analyze Again") {}
                    Divider()
                    Button("Remove from Project", role: .destructive) {}
                } primaryAction: { _ in }
                .overlay {
                    if filtered.isEmpty {
                        // A column's empty state, top-aligned; ContentUnavailableView is for
                        // content panes.
                        InspectorEmptyState("No Results", systemImage: "magnifyingglass", description: "No media matches \"\(filter)\".")
                    }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    HStack(spacing: Spacing.small) {
                        ProgressView().controlSize(.small)
                        Text("Analyzing 2 clips…")
                            .textRole(.body)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.horizontal, Spacing.large)
                    .padding(.vertical, Spacing.small)
                }
            }
        }
        .searchable(text: $filter, placement: .sidebar, prompt: "Filter Media")
        .toolbar {
            Button("Import Media", systemImage: "plus") {}
                .help("Import Media…")
        }
    }

    private var filtered: [SampleMedia] {
        let query = filter.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return SampleMedia.all }
        return SampleMedia.all.filter { $0.name.localizedStandardContains(query) }
    }
}

/// The source viewer, standing in for Filmatte's player.
struct MediaViewerPlaceholder: View {
    let isEmpty: Bool

    var body: some View {
        VStack(spacing: Spacing.medium) {
            if isEmpty {
                ContentUnavailableView("No Clip Open", systemImage: "play.rectangle", description: Text("Import media, then click it to preview it here."))
            } else {
                RoundedRectangle(cornerRadius: Radius.container)
                    .fill(LinearGradient(colors: [.brown, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .overlay {
                        Image(systemName: "play.fill").textRole(.title).imageScale(.large).foregroundStyle(.white.opacity(0.8))
                    }
                Text("Interview A-cam 0012.mov · 12:48")
                    .textRole(.body)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .padding(Spacing.xLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MediaPage: View {
    let isEmpty: Bool

    var body: some View {
        Specimen(title: isEmpty ? "Empty sidebar" : "Media sidebar", note: isEmpty ? "Before anything is imported." : "Searchable; the first item selected; two analyzing, one failed; the bottom bar while analysis runs. Right-click for the selection's menu.") {
            NavigationStack {
                MediaSidebarSample(isEmpty: isEmpty)
            }
            .frame(minHeight: isEmpty ? 360 : 560)
        }
    }
}

// MARK: - Screencap

struct ElementBrowserWindow: View {
    @State private var recent: String? = "r1"
    @State private var showsInspector = true

    var body: some View {
        NavigationSplitView {
            RecentsSidebar(selection: $recent)
                .navigationSplitViewColumnWidth(min: ColumnWidth.sidebar.min, ideal: 260, max: ColumnWidth.sidebar.max)
        } detail: {
            ContentUnavailableView {
                Label("Product tour", systemImage: "film")
            } description: {
                Text("The editor's canvas and timeline live here.")
            }
            .inspector(isPresented: $showsInspector) {
                ElementBrowser()
                    .inspectorColumnWidth(min: ColumnWidth.inspector.min, ideal: 300, max: ColumnWidth.inspector.max)
            }
        }
        .navigationTitle("Product tour")
    }
}

/// Screencap's recent projects: name over location and date.
struct RecentsSidebar: View {
    @Binding var selection: String?

    var body: some View {
        List(selection: $selection) {
            Section {
                ForEach(SampleRecents.all) { recent in
                    recent.row.tag(recent.id)
                }
            } header: {
                SidebarSectionHeader("Recent Projects", count: SampleRecents.all.count)
            }
        }
        .listStyle(.sidebar)
    }
}

/// Screencap's timeline element browser in the inspector: every element by lane, in the
/// inspector's grammar (sections with their counts as the detail, item rows), not a sidebar list.
struct ElementBrowser: View {
    @State private var selection: String? = "zoom-2"

    var body: some View {
        Form {
            InspectorSection("Video", detail: "3") {
                item("Video 1", detail: "1.0× · 0:42", systemImage: "video", id: "video-1")
                item("Video 2", detail: "1.5× · 1:08", systemImage: "video", id: "video-2")
                item("Video 3", detail: "1.0× · 0:16", systemImage: "video", id: "video-3")
            }
            InspectorSection("Zoom", detail: "4") {
                item("Zoom 1", detail: "2.0× · 0:03", systemImage: "plus.magnifyingglass", id: "zoom-1")
                item("Zoom on the settings panel", detail: "1.5× · 0:06", systemImage: "plus.magnifyingglass", id: "zoom-2")
                item("Zoom 3", detail: "2.5× · 0:02", systemImage: "plus.magnifyingglass", id: "zoom-3")
                item("Zoom 4", detail: "1.8× · 0:04", systemImage: "plus.magnifyingglass", id: "zoom-4")
            }
            InspectorSection("Captions", detail: "2") {
                item("Welcome to the tour", detail: "0:04", systemImage: "captions.bubble", id: "caption-1")
                item("Open Settings", detail: "0:12", systemImage: "captions.bubble", id: "caption-2")
            }
            InspectorSection("Voiceover", detail: "1") {
                item("Voice-over 1", detail: "0:24", systemImage: "waveform", id: "vo-1")
            }
        }
        .formStyle(.inspector)
    }

    private func item(_ title: String, detail: String, systemImage: String, id: String) -> some View {
        InspectorItemRow(title, detail: detail, systemImage: systemImage, value: id, selection: $selection)
    }
}

struct ElementBrowserPage: View {
    @State private var recent: String? = "r1"

    var body: some View {
        Specimen(title: "Element browser (inspector)", note: "InspectorSections with their counts as the detail; InspectorItemRows whose timecodes end under the counts; a zoom chosen, on the accent's wash.") {
            ElementBrowser()
                .frame(minHeight: 620)
        }

        Specimen(title: "Recent projects (sidebar)", note: "Two-line MetaRows: name, then path truncated in the middle and the relative date.") {
            RecentsSidebar(selection: $recent)
                .frame(minHeight: CGFloat(SampleRecents.all.count) * SpecimenHeights.twoLineRow + SpecimenHeights.sidebarSection + SpecimenHeights.listChrome)
        }
    }
}
