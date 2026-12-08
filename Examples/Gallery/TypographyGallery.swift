import SwiftUI
import SwiftUIKit

/// The text styles: the scale every component draws its text with.
enum TypographyGallery {
    @MainActor static var entries: [GalleryEntry] {
        [
            GalleryEntry(
                id: "typography", title: "Typography", systemImage: "textformat.size",
                section: .foundations,
                summary: """
                    Five text styles, three sizes, two weights. Heading, body and label share \
                    one size and differ only in weight and color. Use KitText(_:role:) for text, \
                    or .textRole(_:) on any Text, Label or row; figures add .monospacedDigit().
                    """,
                page: { AnyView(TypographyPage()) })
        ]
    }
}

private struct TypographyPage: View {
    var body: some View {
        if let entry = Catalog.entry("typography") {
            SpecimenPage(entry: entry) {
                Specimen(title: "The scale", note: "Each style with its system text style and weight.", surface: .wide) {
                    Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: Spacing.xLarge, verticalSpacing: Spacing.medium) {
                        ForEach(TextRole.allCases, id: \.self) { role in
                            GridRow {
                                KitText(role.sample, role: role)
                                Text(role.name).monospaced().foregroundStyle(.secondary)
                                Text(role.spec).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(Spacing.large)
                }

                Specimen(title: "In a column", note: "How the styles combine in an inspector and a sidebar row: a title, a section heading, a fact, a word label above its control, a row with a caption, a footer.") {
                    VStack(alignment: .leading, spacing: Spacing.medium) {
                        KitText("Interview A-cam", role: .title)
                        KitText("Canvas", role: .heading)
                        // A fact is the kit's value row: the name in column one, the value in two.
                        InspectorValueRow("Aspect Ratio", value: "16:9")
                        // The one way words label a control: caption-sized, secondary, above it.
                        VStack(alignment: .leading, spacing: FieldMetrics.labelSpacing) {
                            KitText("Language", role: .caption).foregroundStyle(.secondary)
                            KitText("English (United States)", role: .body)
                        }
                        HStack {
                            VStack(alignment: .leading, spacing: Spacing.xxSmall) {
                                KitText("Ship onboarding", role: .body)
                                KitText("Launch v2 · due Fri", role: .caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            KitText("40%", role: .body).monospacedDigit().foregroundStyle(.secondary)
                        }
                        KitText("Clips are fitted inside; use Transform › Fill to cover the frame.", role: .label)
                    }
                    .padding(Spacing.large)
                }

                Specimen(title: "Figures", note: "Any style with .monospacedDigit(): digits keep one width as they change.") {
                    VStack(alignment: .leading, spacing: Spacing.small) {
                        KitText("00:00:51:17", role: .title).monospacedDigit()
                        KitText("1920 × 1080", role: .body).monospacedDigit()
                        KitText("3/8", role: .caption).monospacedDigit()
                    }
                    .padding(Spacing.large)
                }
            }
        }
    }
}

private extension TextRole {
    var name: String {
        switch self {
        case .title: ".title"
        case .heading: ".heading"
        case .body: ".body"
        case .label: ".label"
        case .caption: ".caption"
        }
    }

    var spec: String {
        switch self {
        case .title: "title3 · semibold"
        case .heading: "body · semibold · primary"
        case .body: "body · regular · primary"
        case .label: "body · regular · secondary"
        case .caption: "subheadline · regular"
        }
    }

    var sample: String {
        switch self {
        case .title: "Untitled Project"
        case .heading: "Captions"
        case .body: "Generate Captions"
        case .label: "Frame Rate"
        case .caption: "Video · 12:48"
        }
    }
}
