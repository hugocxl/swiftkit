import SwiftUI

// The kit's one selection language and its one hover: a choice drawn as a glyph is chosen by
// the raised tile (`glyphTile`), a choice drawn as a picture by the accent ring (`pictureTile`),
// and anything a pointer can act on lifts with the same fill (`hoverHighlight`).

extension View {
    /// The selection mark of a choice drawn as a glyph (a segment, a glyph tile, a symbol
    /// swatch): chosen, the glyph sits on the raised tile (white with a hairline and a faint
    /// shadow in light, one step over the field in dark) and draws primary; otherwise it draws
    /// secondary, and a pointer lifts it with the hover fill and makes it primary.
    ///
    /// Put it inside the container the choices share (a field's fill): `tile.glyphTile(…)
    /// .fieldBackground(.rest)` for a tile standing alone. Disabled, the tile keeps its raised
    /// look; the control around it dims. Pass `namespace` to slide the tile between choices.
    public func glyphTile(
        isSelected: Bool, cornerRadius: CGFloat = FieldMetrics.segmentRadius, namespace: Namespace.ID? = nil
    ) -> some View {
        modifier(GlyphTile(isSelected: isSelected, cornerRadius: cornerRadius, namespace: namespace))
    }

    /// The selection mark of a choice drawn as a picture that fills its tile (a color circle, a
    /// picture swatch, a thumbnail tile): the picture clipped to `shape` with a hairline edge
    /// always, so a light picture keeps an edge, and when chosen an accent ring drawn outside
    /// with a gap, so it reads on a picture whose own color is close to the accent. Leave
    /// ``InspectorMetrics/Control/selectionRingReach`` around it.
    public func pictureTile<S: InsettableShape>(isSelected: Bool, in shape: S) -> some View {
        modifier(PictureTile(isSelected: isSelected, shape: shape))
    }

    /// ``pictureTile(isSelected:in:)`` on a continuous rounded rectangle, a field's by default.
    public func pictureTile(isSelected: Bool, cornerRadius: CGFloat = FieldMetrics.radius) -> some View {
        pictureTile(isSelected: isSelected, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    /// The one hover: ``FieldColors/hoverFill(colorScheme:)`` in a field's corner under a
    /// hoverable custom row or cell. Never the only way to see or reach something; it only
    /// answers the pointer.
    func hoverHighlight(_ isHovered: Bool) -> some View {
        modifier(HoverHighlight(isHovered: isHovered))
    }

    /// Grows a small control's hit area to ``HitArea/minimum`` without changing how it looks.
    func hitTarget() -> some View {
        modifier(HitTargetModifier())
    }
}

private struct GlyphTile: ViewModifier {
    let isSelected: Bool
    let cornerRadius: CGFloat
    let namespace: Namespace.ID?
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        let isHovering = isHovered && isEnabled
        content
            .foregroundStyle(FieldColors.glyph(isSelected || isHovering ? .action : .quiet))
            .background {
                if isSelected {
                    if let namespace {
                        RaisedTile(cornerRadius: cornerRadius)
                            .matchedGeometryEffect(id: "glyphTile", in: namespace)
                    } else {
                        RaisedTile(cornerRadius: cornerRadius)
                    }
                }
            }
            .hoverHighlight(!isSelected && isHovering, cornerRadius: cornerRadius)
            .contentShape(.rect)
            .onPointerHover { isHovered = $0 }
    }
}

/// The chosen glyph's tile: the raised fill and, in light, a hairline and a faint shadow, so it
/// reads as lifted off the field. Dark draws a thin highlight along the top edge instead: the
/// tile's fill is translucent there, and a shadow would show through it.
struct RaisedTile: View {
    var cornerRadius: CGFloat = FieldMetrics.segmentRadius
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let isDark = colorScheme == .dark
        shape
            .fill(FieldColors.raisedFill(colorScheme: colorScheme))
            .overlay {
                if isDark {
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(Opacity.tileHighlight), .clear], startPoint: .top,
                            endPoint: .center),
                        lineWidth: Stroke.highlight)
                } else {
                    shape.strokeBorder(.separator.opacity(Opacity.faint), lineWidth: Stroke.hairline)
                }
            }
            .shadow(
                color: .black.opacity(isDark ? 0 : Opacity.tileShadow), radius: FieldMetrics.tileShadowRadius,
                y: FieldMetrics.tileShadowOffset)
    }
}

private struct PictureTile<S: InsettableShape>: ViewModifier {
    let isSelected: Bool
    let shape: S
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(FieldColors.pictureEdge(colorScheme: colorScheme), lineWidth: Stroke.hairline)
            }
            .overlay {
                if isSelected {
                    shape.inset(by: -InspectorMetrics.Control.selectionRingReach)
                        .strokeBorder(.tint, lineWidth: Stroke.selection)
                }
            }
    }
}

private struct HoverHighlight: ViewModifier {
    let isHovered: Bool
    var cornerRadius: CGFloat = FieldMetrics.radius
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.background {
            if isHovered {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(FieldColors.hoverFill(colorScheme: colorScheme))
            }
        }
    }
}

extension View {
    /// The hover in another corner: a segment's smaller one, or square in a group that clips
    /// its tiles.
    func hoverHighlight(_ isHovered: Bool, cornerRadius: CGFloat) -> some View {
        modifier(HoverHighlight(isHovered: isHovered, cornerRadius: cornerRadius))
    }
}

private struct HitTargetModifier: ViewModifier {

    func body(content: Content) -> some View {
        content
            .frame(minWidth: HitArea.minimum, minHeight: HitArea.minimum)
            .contentShape(.rect)
    }
}

extension View {
    /// Shows `text` (a title in full) as help only while this one-line text is truncated, so a
    /// title cut short by a narrow column ("Run a half marath…") can still be read whole, and a
    /// title that fits gets no redundant tooltip. Put it after `.lineLimit(1)`.
    public func helpWhenTruncated(_ text: Text) -> some View {
        modifier(TruncationHelp(text: text))
    }
}

private struct TruncationHelp: ViewModifier {
    let text: Text

    func body(content: Content) -> some View {
        // The text whole when its ideal width fits the proposal; else truncated, with help.
        ViewThatFits(in: .horizontal) {
            content.fixedSize(horizontal: true, vertical: false)
            content.help(text)
        }
    }
}
