import SwiftUI

/// A dropdown field showing the current value of a visual choice (a preview, the value, a quiet
/// detail) that opens a gallery of them, usually in a popover anchored to it. Use it when the
/// choices need pictures (wallpapers, looks); a plain list of choices is a ``DropdownField``.
///
///     GalleryButton("Aspect Ratio", value: format.name, detail: "1920 × 1080") {
///         showsGallery = true
///     } preview: {
///         Image(systemName: "rectangle")
///     }
///     .popover(isPresented: $showsGallery) { … }
///
/// The title names the choice and isn't drawn (the button sits in a section that says it);
/// VoiceOver reads it as the button's label and the value and detail as its value.
///
/// One shape whatever it holds: a field's height, fill and chevron, with the preview in a field's
/// prefix slot (a 14 pt square swatch with a hairline edge), so its value starts where every
/// other field's value starts. The detail follows the
/// value, secondary, and drops out when the field is too narrow for both.
public struct GalleryButton<Preview: View>: View {
    private let title: Text
    private let value: Text
    private let detail: Text?
    private let action: () -> Void
    private let preview: Preview
    @Environment(\.colorScheme) private var colorScheme

    /// A button for the choice `title`, showing its current `value`, with localized keys.
    public init(
        _ title: LocalizedStringKey,
        value: LocalizedStringKey,
        detail: LocalizedStringKey? = nil,
        action: @escaping () -> Void,
        @ViewBuilder preview: () -> Preview = { EmptyView() }
    ) {
        self.title = Text(title)
        self.value = Text(value)
        self.detail = detail.map { Text($0) }
        self.action = action
        self.preview = preview()
    }

    /// A button with a value and detail shown as is, such as a format's name and its size.
    @_disfavoredOverload
    public init<Title: StringProtocol, Value: StringProtocol>(
        _ title: Title,
        value: Value,
        detail: String? = nil,
        action: @escaping () -> Void,
        @ViewBuilder preview: () -> Preview = { EmptyView() }
    ) {
        self.title = Text(title)
        self.value = Text(value)
        self.detail = detail.map { Text($0) }
        self.action = action
        self.preview = preview()
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: FieldMetrics.prefixSpacing) {
                if Preview.self != EmptyView.self {
                    let shape = RoundedRectangle(cornerRadius: FieldMetrics.colorSwatchRadius, style: .continuous)
                    preview
                        .frame(
                            width: InspectorMetrics.Control.galleryPreviewSize.width,
                            height: InspectorMetrics.Control.galleryPreviewSize.height)
                        .clipShape(shape)
                        .overlay { shape.strokeBorder(FieldColors.pictureEdge(colorScheme: colorScheme), lineWidth: Stroke.hairline) }
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Spacing.small) {
                        valueText
                        if let detail {
                            KitText(detail, role: .body)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                                .lineLimit(1)
                        }
                    }
                    valueText
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                FieldChevron()
            }
        }
        .buttonStyle(GalleryButtonStyle())
        .accessibilityLabel(title)
        .accessibilityValue(detail.map { Text("\(value), \($0)") } ?? value)
        .accessibilityHint(Text("Shows the choices"))
    }

    private var valueText: some View {
        KitText(value, role: .body)
            .lineLimit(1)
            .truncationMode(.tail)
    }
}

/// The field look for a button: the field's chrome, its hover, and its focused state while pressed.
private struct GalleryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        GalleryButtonBody(configuration: configuration)
    }
}

private struct GalleryButtonBody: View {
    let configuration: ButtonStyleConfiguration
    @State private var isHovered = false

    var body: some View {
        configuration.label
            .fieldChrome(isFocused: configuration.isPressed, isHovered: isHovered)
            .onPointerHover { isHovered = $0 }
    }
}
