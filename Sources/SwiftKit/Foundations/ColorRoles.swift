import SwiftUI

extension Color {
    /// The tint darkened (light mode) or lightened (dark mode) toward `.primary`, for text and
    /// glyphs drawn on the tint's own wash.
    var ink: Color { mix(with: .primary, by: Opacity.inkMix) }
}

extension Optional where Wrapped == Color {
    /// The caller's color, or the environment's tint when there is none, so components follow
    /// `.tint(_:)` the way system controls do.
    var resolvedStyle: AnyShapeStyle {
        if let self { AnyShapeStyle(self) } else { AnyShapeStyle(.tint) }
    }
}
