import SwiftUI
import SwiftUIKit

/// The catalog window: entries by section in the sidebar, the selected entry's specimens in the
/// detail. The toolbar sets the appearance and the column width specimens are drawn at.
struct CatalogView: View {
    @State private var selection: String?
    @State private var columnWidth: CGFloat = LaunchOptions.current.columnWidth ?? 320
    @State private var settings = GallerySettings.shared
    @Environment(\.openWindow) private var openWindow
    /// The entry list takes focus on launch, so no specimen's value field starts selected.
    @FocusState private var listFocused: Bool

    init(initialEntry: String?) {
        _selection = State(initialValue: initialEntry ?? Catalog.entries.first?.id)
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach(GallerySection.allCases) { section in
                    let entries = Catalog.entries.filter { $0.section == section }
                    if !entries.isEmpty {
                        Section(section.rawValue) {
                            ForEach(entries) { entry in
                                Label(entry.title, systemImage: entry.systemImage).sidebarRowHeight().tag(entry.id)
                            }
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .focused($listFocused)
            .navigationSplitViewColumnWidth(min: 200, ideal: 240, max: 320)
        } detail: {
            if let id = selection, let entry = Catalog.entry(id) {
                entry.page()
                    .environment(\.galleryColumnWidth, columnWidth)
                    .id(entry.id)
                    .navigationTitle(entry.title)
                    .toolbar {
                        if entry.window != nil {
                            ToolbarItem {
                                Button("Open Window", systemImage: "macwindow") {
                                    openWindow(value: entry.id)
                                }
                                .help("Open this composition in a real window")
                            }
                        }
                    }
            } else {
                ContentUnavailableView("Select an entry", systemImage: "square.grid.2x2")
            }
        }
        .toolbar {
            ToolbarItem {
                Picker("Appearance", selection: $settings.colorScheme) {
                    Text("System").tag(ColorScheme?.none)
                    Text("Light").tag(ColorScheme?.some(.light))
                    Text("Dark").tag(ColorScheme?.some(.dark))
                }
                .pickerStyle(.segmented)
                .help("Appearance")
            }
            ToolbarItem {
                Picker("Column Width", selection: $columnWidth) {
                    Text("260").tag(CGFloat(260))
                    Text("320").tag(CGFloat(320))
                    Text("400").tag(CGFloat(400))
                }
                .pickerStyle(.segmented)
                .help("Width of the column specimens are drawn in")
            }
        }
        .defaultFocus($listFocused, true)
        // A page's first text field would otherwise take focus as it appears, drawing its focus
        // ring in every snapshot; the entry list keeps it.
        .task(id: selection) {
            try? await Task.sleep(for: .milliseconds(150))
            listFocused = true
        }
        .onAppear { OpenWindowBridge.open = { openWindow(value: $0) } }
    }
}
