import SwiftUI

/// A button drawn as a field: the field's height, radius and fill, its title centered in the body
/// style. A section's actions and a status row's action use it, so buttons sit on the control grid
/// at the height of every field beside them.
///
///     Button("Generate Captions", systemImage: "captions.bubble") { … }
///         .buttonStyle(.field)
///     Button("Export") { … }
///         .buttonStyle(.field(prominent: true))
///
/// Prominent buttons fill with the tint (at most one per column). Buttons with
/// `role: .destructive` draw their title in red. In a ``FieldRow`` a button fills its column;
/// elsewhere it hugs its title.
public struct FieldButtonStyle: ButtonStyle {
    /// Whether the button fills with the tint, for the one primary action of a column.
    public var isProminent: Bool

    /// A field button, quiet or prominent.
    public init(prominent: Bool = false) {
        self.isProminent = prominent
    }

    public func makeBody(configuration: Configuration) -> some View {
        FieldButtonBody(configuration: configuration, isProminent: isProminent)
    }
}

extension ButtonStyle where Self == FieldButtonStyle {
    /// A quiet button drawn as a field.
    public static var field: FieldButtonStyle { FieldButtonStyle() }

    /// A button drawn as a field, filled with the tint when `prominent`.
    public static func field(prominent: Bool) -> FieldButtonStyle { FieldButtonStyle(prominent: prominent) }
}

private struct FieldButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let isProminent: Bool
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.fieldButtonFillsWidth) private var fillsWidth
    @Environment(\.controlSize) private var controlSize

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.forHeight(height), style: .continuous)
        configuration.label
            .labelStyle(FieldButtonLabelStyle())
            .textRole(.body)
            .lineLimit(1)
            .foregroundStyle(foreground)
            .padding(.horizontal, FieldMetrics.padding + Spacing.xSmall)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            .frame(height: height)
            .background(background, in: shape)
            .opacity(isEnabled ? 1 : Opacity.faint)
            .contentShape(shape)
            .onPointerHover { isHovered = $0 }
    }

    /// A field's height; small and mini, a row's compact button (a suggestion's).
    private var height: CGFloat {
        switch controlSize {
        case .mini, .small: FieldMetrics.compactHeight
        default: FieldMetrics.height
        }
    }

    private var foreground: AnyShapeStyle {
        if isProminent { return AnyShapeStyle(.white) }
        if configuration.role == .destructive { return AnyShapeStyle(.red) }
        return AnyShapeStyle(.primary)
    }

    private var background: AnyShapeStyle {
        if isProminent {
            let pressed = configuration.isPressed && isEnabled
            return AnyShapeStyle(.tint.opacity(pressed ? Opacity.pressed : 1))
        }
        if configuration.isPressed, isEnabled { return FieldColors.pressedFill(colorScheme: colorScheme) }
        if isHovered, isEnabled { return FieldColors.fill(.hovered, colorScheme: colorScheme) }
        return FieldColors.fill(.rest, colorScheme: colorScheme)
    }
}

/// A button's symbol and title, the symbol a step smaller so the title leads.
private struct FieldButtonLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Spacing.xSmall + Spacing.xxSmall) {
            configuration.icon.imageScale(.small)
            configuration.title
        }
    }
}

extension EnvironmentValues {
    /// Set inside a field row, where a field button fills its column.
    @Entry var fieldButtonFillsWidth = false
}
