import SwiftUI
import SwiftUIKit

/// Where an entry sits in the gallery's sidebar.
enum GallerySection: String, CaseIterable, Identifiable {
    case foundations = "Foundations"
    case inspectorElements = "Inspector elements"
    case sidebarElements = "Sidebar elements"
    case indicators = "Indicators"
    case compositions = "Compositions"

    var id: String { rawValue }
}

/// One page of the gallery: a component's specimens, or a whole composition.
struct GalleryEntry: Identifiable {
    /// Stable, kebab-case; used by `--entry <id>` and `--composition <id>`.
    let id: String
    let title: String
    let systemImage: String
    let section: GallerySection
    /// What the page shows and which apps it replaces code in.
    let summary: String
    /// The specimens, drawn in the catalog's detail column.
    let page: @MainActor () -> AnyView
    /// For compositions: a real window (`NavigationSplitView`, `.inspector`) to open on its own.
    var window: (@MainActor () -> AnyView)? = nil
}

enum Catalog {
    @MainActor static var entries: [GalleryEntry] {
        TypographyGallery.entries + InspectorGallery.entries + SidebarGallery.entries
    }

    @MainActor static func entry(_ id: String) -> GalleryEntry? {
        entries.first { $0.id == id }
    }
}

// MARK: - Specimen layout

/// A titled specimen: a caption that says which variant it is, then the component drawn in a
/// column as wide as the inspector, on the column's own surface.
struct Specimen<Content: View>: View {
    let title: String
    var note: String? = nil
    var surface: SpecimenSurface = .inspector
    @ViewBuilder var content: Content

    @Environment(\.galleryColumnWidth) private var columnWidth

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                KitText(title, role: .heading)
                if let note {
                    KitText(note, role: .label)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            content
                .frame(width: surface == .wide ? nil : columnWidth, alignment: .topLeading)
                .frame(maxWidth: surface == .wide ? .infinity : nil, alignment: .topLeading)
                .background(.background.secondary, in: .rect(cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10).strokeBorder(.separator)
                }
                .clipShape(.rect(cornerRadius: 10))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum SpecimenSurface {
    /// The inspector or sidebar column width chosen in the toolbar.
    case inspector
    /// The page's full width, for things that are not column-bound.
    case wide
}

/// A page of specimens with the entry's summary on top.
struct SpecimenPage<Content: View>: View {
    let entry: GalleryEntry
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 4) {
                    KitText(entry.title, role: .title)
                    KitText(entry.summary, role: .body).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                content
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

extension EnvironmentValues {
    @Entry var galleryColumnWidth: CGFloat = 320
}
