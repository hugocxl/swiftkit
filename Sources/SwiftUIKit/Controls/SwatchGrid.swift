import SwiftUI

/// A single choice among many swatches without captions; each swatch's title shows as help and
/// is read by VoiceOver. Two kinds, each with the kit's selection mark for it:
///
/// - Pictures (backgrounds, wallpapers): square swatches the picture fills edge to edge, clipped
///   to the field's corner; the chosen one carries the accent ring
///   (``SwiftUICore/View/pictureTile(isSelected:cornerRadius:)``).
///
///       SwatchGrid("Background", selection: $background, options: backgrounds, columns: 6,
///                  optionTitle: { Text($0.name) }) {
///           Image($0.thumbnail).resizable().scaledToFill()
///       }
///
/// - Glyphs (cursor styles): field-height tiles 2 pt apart, each a control glyph on a field's
///   fill; the chosen one is the raised tile with its glyph primary, as a segment
///   (``SwiftUICore/View/glyphTile(isSelected:cornerRadius:namespace:)``).
///
///       SwatchGrid("Cursor", selection: $cursor, options: Cursor.allCases,
///                  optionTitle: { Text($0.title) }, systemImage: { $0.systemImage })
///
/// The title isn't drawn; it names the grid for VoiceOver, which sees a native picker. The grid
/// is one stop for the keyboard: the arrow keys move the selection. Glyph choices that fit one
/// row are an ``IconSegmentedControl``; choices that need words, a ``DropdownField``.
public struct SwatchGrid<Value: Hashable, Swatch: View>: View {
    private let title: Text
    @Binding private var selection: Value
    private let options: [Value]
    private let columns: Int
    private let optionTitle: (Value) -> Text
    private let content: (Value) -> Swatch
    private var isGlyph = false

    /// A grid of `options` in `columns` columns, named with a localized key.
    public init(
        _ title: LocalizedStringKey,
        selection: Binding<Value>,
        options: [Value],
        columns: Int = 6,
        optionTitle: @escaping (Value) -> Text,
        @ViewBuilder content: @escaping (Value) -> Swatch
    ) {
        self.title = Text(title)
        _selection = selection
        self.options = options
        self.columns = columns
        self.optionTitle = optionTitle
        self.content = content
    }

    /// A grid named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        selection: Binding<Value>,
        options: [Value],
        columns: Int = 6,
        optionTitle: @escaping (Value) -> Text,
        @ViewBuilder content: @escaping (Value) -> Swatch
    ) {
        self.title = Text(title)
        _selection = selection
        self.options = options
        self.columns = columns
        self.optionTitle = optionTitle
        self.content = content
    }

    public var body: some View {
        if isGlyph {
            ChoiceGrid(
                title: title, selection: $selection, options: options,
                arrangement: .columns(max(1, columns)), spacing: FieldMetrics.tileGap,
                optionTitle: optionTitle
            ) { option, isSelected in
                content(option)
                    .controlGlyph()
                    .frame(maxWidth: .infinity, minHeight: FieldMetrics.height)
                    .glyphTile(isSelected: isSelected, cornerRadius: FieldMetrics.radius)
                    .fieldBackground(.rest)
            }
        } else {
            ChoiceGrid(
                title: title, selection: $selection, options: options,
                arrangement: .columns(max(1, columns)), optionTitle: optionTitle
            ) { option, isSelected in
                Color.clear
                    .aspectRatio(1, contentMode: .fit)
                    .overlay { content(option) }
                    .fieldBackground(.rest)
                    .pictureTile(isSelected: isSelected)
            }
        }
    }
}

extension SwatchGrid where Swatch == Image {
    /// A grid of glyph swatches, each `systemImage` on a field-height tile, in `columns`
    /// columns, named with a localized key.
    public init(
        _ title: LocalizedStringKey,
        selection: Binding<Value>,
        options: [Value],
        columns: Int = 6,
        optionTitle: @escaping (Value) -> Text,
        systemImage: @escaping (Value) -> String
    ) {
        self.init(title, selection: selection, options: options, columns: columns, optionTitle: optionTitle) {
            Image(systemName: systemImage($0))
        }
        isGlyph = true
    }

    /// A grid of glyph swatches named with a string shown as is.
    @_disfavoredOverload
    public init<Title: StringProtocol>(
        _ title: Title,
        selection: Binding<Value>,
        options: [Value],
        columns: Int = 6,
        optionTitle: @escaping (Value) -> Text,
        systemImage: @escaping (Value) -> String
    ) {
        self.init(title, selection: selection, options: options, columns: columns, optionTitle: optionTitle) {
            Image(systemName: systemImage($0))
        }
        isGlyph = true
    }
}
