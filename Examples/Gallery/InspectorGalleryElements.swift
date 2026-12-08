import SwiftUI
@_spi(Preview) import SwiftUIKit

extension InspectorGallery {
    @MainActor static var elements: [GalleryEntry] {
        [
            fieldGrid, numberField, textValueField, dropdownField, iconControls, segmented,
            alignmentGrid, constraintsBox, sliderField, colorField, colorSwatches, swatchGrid,
            galleryButton, fieldButton,
            form, section, valueRow, itemRow, subheading, picker, toggle, disclosure, textField, message,
            progressRow, statusRow, emptyState, pageBar, headerBar, stress,
        ]
    }

    // MARK: Fields

    @MainActor static var fieldGrid: GalleryEntry {
        element(
            "field-grid", "Field Grid", systemImage: "square.grid.3x2",
            summary: """
                The one grid of the inspector: FieldRow puts controls in two equal columns. When a \
                row of the section has an accessory, every row keeps the narrow trailing accessory \
                column, so left edges, field ends and accessories line up down the section; when \
                none has, every row runs to the trailing edge, where the header's last icon ends \
                (a slider always does). A title is the one way words label controls: caption-sized, \
                secondary, above the row. Sections lay out the grid; FieldGrid does it anywhere else \
                (a popover).
                """
        ) {
            Specimen(title: "Rows in a section", note: "Two fields, two fields with an accessory, a word-labeled wide control, one field and an empty column (Spacer).") {
                InspectorHost {
                    InspectorSection("Layout") {
                        WithState((10.0, 504.0)) { v in
                            FieldRow { NumberField("X", prefix: "X", value: v.0); NumberField("Y", prefix: "Y", value: v.1) }
                        }
                        WithState(true) { on in
                            FieldRow {
                                WithState(370.0) { NumberField("Width", prefix: "W", value: $0) }
                                WithState(240.0) { NumberField("Height", prefix: "H", value: $0) }
                            } accessory: {
                                IconToggle("Constrain Proportions", systemImage: "link", isOn: on)
                            }
                        }
                        FieldRow("Overflow") {
                            DropdownField("Overflow", value: "Show content") { Button("Clip Content") {} }
                        }
                        FieldRow {
                            WithState(12.0) { NumberField("Gap", prefix: .symbol("line.3.horizontal"), value: $0) }
                            Spacer()
                        }
                    }
                }
            }
            Specimen(title: "FieldGrid outside a section", note: "Same columns and accessory column in any container.") {
                FieldGrid {
                    FieldRow { WithState(0.0) { NumberField("X", prefix: "X", value: $0) }; WithState(0.0) { NumberField("Y", prefix: "Y", value: $0) } }
                    FieldRow("Blend") {
                        WithState(BlendMode.normal) { DropdownField("Blend", selection: $0) { ForEach(BlendMode.allCases, id: \.self) { Text($0.rawValue).tag($0) } } }
                    } accessory: {
                        IconButton("Remove", systemImage: "minus") {}
                    }
                }
                .padding(Spacing.large)
            }
            Specimen(title: "Right to left", note: "The grid mirrors: the accessory column leads.") {
                InspectorHost {
                    InspectorSection("Position") {
                        FieldRow { WithState(10.0) { NumberField("X", prefix: "X", value: $0) }; WithState(504.0) { NumberField("Y", prefix: "Y", value: $0) } } accessory: {
                            WithState(false) { IconToggle("Constraints", systemImage: "square.dashed", isOn: $0) }
                        }
                    }
                }
                .environment(\.layoutDirection, .rightToLeft)
            }
        }
    }

    @MainActor static var numberField: GalleryEntry {
        element(
            "number-field", "Number Field", systemImage: "number",
            summary: """
                A number in a filled field with a prefix (a letter or a glyph). Click to type; \
                Return commits, Escape cancels; ↑/↓ step (⇧ ×10); drag the prefix sideways to \
                scrub (resize cursor on the Mac), committing once when the drag ends. Units parse \
                with or without the unit. Without a step, arrows step by the smallest change the \
                format shows. A value too long for its field drops its unit, then truncates; it \
                never clips. With presets the field splits: "W 370 | ⌄". In right to left the \
                figures sit beside the prefix. VoiceOver reads an adjustable value.
                """
        ) {
            Specimen(title: "Prefixes and units") {
                InspectorHost {
                    InspectorSection {
                        FieldRow {
                            WithState(10.0) { NumberField("X", prefix: "X", value: $0) }
                            WithState(45.0) { NumberField("Rotation", prefix: .symbol("angle"), value: $0, in: -180...180, format: .value(unit: "°")) }
                        }
                        FieldRow {
                            WithState(0.38) { NumberField("Opacity", prefix: .symbol("checkerboard.rectangle"), value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }
                            WithState(1.5) { NumberField("Speed", value: $0, step: 0.05, format: .value(unit: "×", fractionDigits: 2)) }
                        }
                    }
                }
            }
            Specimen(title: "Split with presets", note: "The chevron opens a menu; the number stays typeable.") {
                InspectorHost {
                    InspectorSection {
                        FieldRow {
                            WithState(370.0) { w in
                                NumberField("Width", prefix: "W", value: w) {
                                    Button("Fixed Width") {}
                                    Button("Hug Contents") {}
                                    Button("Fill Container") {}
                                }
                            }
                            WithState(15.0) { g in
                                NumberField("Gap", prefix: .symbol("line.3.horizontal"), value: g) {
                                    ForEach([0, 8, 16, 24], id: \.self) { p in Button("\(p)") { g.wrappedValue = Double(p) } }
                                }
                            }
                        }
                    }
                }
            }
            Specimen(title: "States", note: "Rest, hover, focus (accent border on the background), disabled.") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Rest · Hover") {
                            FieldRow { WithState(370.0) { NumberField("Rest", prefix: "W", value: $0) }; WithState(370.0) { NumberField("Hover", prefix: "W", value: $0) }.previewFieldState(.hovered) }
                        }
                        StateRow("Focus · Disabled") {
                            FieldRow { WithState(370.0) { NumberField("Focus", prefix: "W", value: $0) }.previewFieldState(.focused); WithState(370.0) { NumberField("Disabled", prefix: "W", value: $0) }.disabled(true) }
                        }
                    }
                }
            }
            Specimen(title: "Long values, right to left", note: "Too long, a value drops its unit, then truncates. Right to left, the figures sit beside the prefix.") {
                InspectorHost {
                    InspectorSection {
                        FieldRow { WithState(-23.75) { NumberField("Loudness", prefix: .symbol("speaker.wave.2"), value: $0, format: .value(unit: "LUFS", fractionDigits: 2)) }; WithState(123456789.0) { NumberField("Frames", prefix: "F", value: $0) } }
                    }
                    InspectorSection {
                        FieldRow { WithState(10.0) { NumberField("X", prefix: "X", value: $0) }; WithState(504.0) { NumberField("Y", prefix: "Y", value: $0) } }
                    }
                    .environment(\.layoutDirection, .rightToLeft)
                }
            }
        }
    }

    @MainActor static var textValueField: GalleryEntry {
        element(
            "text-value-field", "Text Value Field", systemImage: "character.cursor.ibeam",
            summary: """
                Text in a filled field that edits a draft and commits once, on Return or when \
                focus leaves: it writes its binding, then calls onCommit. Escape puts the text \
                back. Optional prefix and prompt; vertical axis for notes.
                """
        ) {
            Specimen(title: "Variants") {
                InspectorHost {
                    InspectorSection {
                        FieldRow("Name") { WithState("Interview A") { TextValueField("Name", text: $0) } }
                        FieldRow { WithState("") { TextValueField("Search", text: $0, prefix: .symbol("magnifyingglass"), prompt: Text("Find a layer")) } }
                        FieldRow("Note") { WithState("Cut the first breath before the answer, then hold on the reaction.") { TextValueField("Note", text: $0, axis: .vertical) } }
                    }
                }
            }
            Specimen(title: "States") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Hover") { FieldRow { WithState("Interview A") { TextValueField("Name", text: $0) } }.previewFieldState(.hovered) }
                        StateRow("Focus") { FieldRow { WithState("Interview A") { TextValueField("Name", text: $0) } }.previewFieldState(.focused) }
                        StateRow("Disabled") { FieldRow { WithState("Interview A") { TextValueField("Name", text: $0) } }.disabled(true) }
                    }
                }
            }
        }
    }

    @MainActor static var dropdownField: GalleryEntry {
        element(
            "dropdown-field", "Dropdown Field", systemImage: "chevron.down.square",
            summary: """
                A choice drawn as a field: optional prefix, the value, a small chevron; the system \
                menu opens on click. A picker (the menu checks the chosen option) or a menu of \
                actions showing a value. .fieldVariant(.outlined) is the quieter select with a \
                hairline and no fill.
                """
        ) {
            Specimen(title: "Filled") {
                InspectorHost {
                    InspectorSection {
                        FieldRow {
                            WithState(BlendMode.normal) { DropdownField("Blend Mode", prefix: .symbol("drop"), selection: $0) { ForEach(BlendMode.allCases, id: \.self) { Text($0.rawValue).tag($0) } } }
                            DropdownField("Height", prefix: "H", value: "Hug") { Button("Fixed Height") {}; Button("Hug Contents") {} }
                        }
                        FieldRow {
                            WithState(CanvasAspect.vertical) { a in
                                DropdownField("Aspect Ratio", prefix: .symbol(a.wrappedValue.systemImage), selection: a) { CanvasAspectChoices() }
                            }
                        }
                        StateRow("Long value") {
                            FieldRow {
                                WithState("English (United Kingdom, Scotland)") { DropdownField("Language", prefix: .symbol("globe"), selection: $0) { Text("English (United Kingdom, Scotland)").tag("English (United Kingdom, Scotland)") } }
                            }
                        }
                    }
                }
            }
            Specimen(title: "Outlined, and states") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Outlined · rest") {
                            FieldRow {
                                DropdownField("Horizontal", prefix: .symbol("arrow.left.to.line"), value: "Left") { Button("Left") {}; Button("Right") {} }
                                DropdownField("Vertical", prefix: .symbol("arrow.up.to.line"), value: "Top") { Button("Top") {}; Button("Bottom") {} }
                            }
                            .fieldVariant(.outlined)
                        }
                        StateRow("Filled · hover, disabled") {
                            FieldRow {
                                DropdownField("Blend", value: "Normal") { Button("A") {} }.previewFieldState(.hovered)
                                DropdownField("Blend", value: "Normal") { Button("A") {} }.disabled(true)
                            }
                        }
                        StateRow("Outlined · hover, disabled") {
                            FieldRow {
                                DropdownField("Overflow", value: "Clip") { Button("A") {} }.previewFieldState(.hovered)
                                DropdownField("Overflow", value: "Clip") { Button("A") {} }.disabled(true)
                            }
                            .fieldVariant(.outlined)
                        }
                    }
                }
            }
        }
    }

    @MainActor static var iconControls: GalleryEntry {
        element(
            "icon-controls", "Icon Controls", systemImage: "square.on.circle",
            summary: """
                IconButton: a bare primary glyph the size of a field's height, lifted by a fill on \
                hover and one step more while pressed (quiet emphasis, secondary, only for add). \
                IconToggle as a mode: off is that glyph; on is the accent's wash with the glyph \
                in the accent. As a state (offSystemImage, the eye): no wash, primary on, \
                secondary off. Both darken while pressed. IconActionGroup: field tiles 2 pt \
                apart, the column showing through. Titles are help and VoiceOver labels. \
                IconButton(glyph:) draws a KitGlyph where SF Symbols has no match to Figma: \
                collapse (four arrows in), the flip pair (▷|◁, turned for vertical), the \
                alignment actions (solid bars against a hairline).
                """
        ) {
            Specimen(title: "Buttons and toggles") {
                InspectorHost {
                    InspectorSection("Header actions") {
                        StateRow("IconButton · action, quiet, disabled") {
                            HStack(spacing: 0) {
                                IconButton("More", systemImage: "ellipsis") {}
                                IconButton("Remove", systemImage: "minus") {}
                                IconButton("Add", systemImage: "plus", emphasis: .quiet) {}
                                IconButton("Delete", systemImage: "trash") {}.disabled(true)
                            }
                        }
                        StateRow("Mode toggle · off, on, disabled") {
                            HStack(spacing: 0) {
                                WithState(false) { IconToggle("Link", systemImage: "link", isOn: $0) }
                                WithState(true) { IconToggle("Link", systemImage: "link", isOn: $0) }
                                WithState(true) { IconToggle("Link", systemImage: "link", isOn: $0) }.disabled(true)
                            }
                        }
                        StateRow("State toggle · on, off") {
                            HStack(spacing: 0) {
                                WithState(true) { IconToggle("Visible", systemImage: "eye", offSystemImage: "eye.slash", isOn: $0) }
                                WithState(false) { IconToggle("Visible", systemImage: "eye", offSystemImage: "eye.slash", isOn: $0) }
                            }
                        }
                    } accessory: {
                        WithState(true) { IconToggle("Suggestions", systemImage: "rectangle.badge.checkmark", isOn: $0) }
                        IconButton("Remove", systemImage: "minus") {}
                    }
                }
            }
            Specimen(title: "Action groups") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Align · rotate and flip") {
                            FieldRow {
                                IconActionGroup {
                                    IconButton("Align Left", glyph: .alignLeft) {}
                                    IconButton("Align Center", glyph: .alignHorizontalCenter) {}
                                    IconButton("Align Right", glyph: .alignRight) {}
                                }
                                IconActionGroup {
                                    IconButton("Rotate 90°", systemImage: "rotate.right") {}
                                    IconButton("Flip Horizontal", glyph: .flipHorizontal) {}
                                    IconButton("Flip Vertical", glyph: .flipVertical) {}
                                }
                            } accessory: {
                                IconButton("More", systemImage: "ellipsis") {}
                            }
                        }
                        StateRow("Drawn collapse and flips beside SF rotate, minus") {
                            HStack(spacing: 0) {
                                IconButton("Collapse", glyph: .collapse) {}
                                IconButton("Flip Horizontal", glyph: .flipHorizontal) {}
                                IconButton("Flip Vertical", glyph: .flipVertical) {}
                                IconButton("Rotate 90°", systemImage: "rotate.right") {}
                                IconButton("Remove", systemImage: "minus") {}
                            }
                        }
                        StateRow("Align · top, middle, bottom") {
                            FieldRow {
                                IconActionGroup {
                                    IconButton("Align Top", glyph: .alignTop) {}
                                    IconButton("Align Middle", glyph: .alignVerticalCenter) {}
                                    IconButton("Align Bottom", glyph: .alignBottom) {}
                                }
                                Spacer()
                            }
                        }
                        StateRow("Disabled") {
                            FieldRow {
                                IconActionGroup {
                                    IconButton("Align Top", glyph: .alignTop) {}
                                    IconButton("Align Middle", glyph: .alignVerticalCenter) {}
                                    IconButton("Align Bottom", glyph: .alignBottom) {}
                                }
                                .disabled(true)
                                Spacer()
                            }
                        }
                    }
                }
            }
        }
    }

    @MainActor static var segmented: GalleryEntry {
        element(
            "icon-segmented-control", "Icon Segmented Control", systemImage: "rectangle.split.3x1",
            summary: """
                A single choice among two to five glyphs in one filled container: the chosen \
                segment is a raised tile (glyphTile: white, hairline, faint shadow in light; one \
                step over the field in dark) with its glyph primary; the others are secondary. One \
                keyboard stop, arrows move the choice, focus draws the field's accent border; \
                VoiceOver reads a native picker; each segment's title is its help. Glyphs are SF \
                Symbols (systemImage:) or the kit's drawn KitGlyphs (glyph:), such as the corner \
                styles that replace a tile picker.
                """
        ) {
            Specimen(title: "Two, three, five segments; disabled, focused") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Three · two segments") {
                            FieldRow {
                                WithState(LayoutDirection3.vertical) { IconSegmentedControl("Direction", selection: $0, options: LayoutDirection3.allCases, optionTitle: { Text($0.title) }, systemImage: { $0.systemImage }) }
                                WithState(0) { IconSegmentedControl("Wrap", selection: $0, options: [0, 1], optionTitle: { Text($0 == 0 ? "No Wrap" : "Wrap") }, systemImage: { $0 == 0 ? "arrow.right" : "arrow.turn.down.left" }) }
                            }
                        }
                        StateRow("Five segments") {
                            FieldRow {
                                WithState(FilmatteClipPage.video) { IconSegmentedControl("Page", selection: $0, options: FilmatteClipPage.allCases) }
                            }
                        }
                        StateRow("Drawn glyphs: corner styles") {
                            FieldRow {
                                WithState(CornerStyle.rounded) { IconSegmentedControl("Corners", selection: $0, options: CornerStyle.allCases, optionTitle: { Text($0.rawValue) }, glyph: \.glyph) }
                                Spacer()
                            }
                        }
                        StateRow("Disabled · Focused") {
                            FieldRow {
                                WithState(LayoutDirection3.horizontal) { IconSegmentedControl("Direction", selection: $0, options: LayoutDirection3.allCases, optionTitle: { Text($0.title) }, systemImage: { $0.systemImage }) }
                                    .disabled(true)
                                WithState(LayoutDirection3.vertical) { IconSegmentedControl("Direction", selection: $0, options: LayoutDirection3.allCases, optionTitle: { Text($0.title) }, systemImage: { $0.systemImage }) }
                                    .previewFieldState(.focused)
                            }
                        }
                    }
                }
            }
        }
    }

    @MainActor static var alignmentGrid: GalleryEntry {
        element(
            "alignment-grid", "Alignment Grid", systemImage: "square.grid.3x3",
            summary: """
                One of nine points as a 3×3 box: grey dots, the chosen point drawn as short accent \
                bars standing for the aligned content, the hovered point as secondary bars. Two \
                field rows tall, beside two stacked fields. Arrow keys move the point; VoiceOver \
                reads a picker. Mirrors right to left.
                """
        ) {
            Specimen(title: "Beside fields, vertical and horizontal stacks") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Vertical stack, beside fields") {
                            FieldRow {
                                WithState(AnchorPosition.top) { AlignmentGrid("Alignment", selection: $0) }
                                VStack(spacing: FieldMetrics.rowGap) {
                                    WithState(15.0) { NumberField("Gap", prefix: .symbol("line.3.horizontal"), value: $0) }
                                    WithState(16.0) { NumberField("Padding", prefix: .symbol("distribute.horizontal"), value: $0) }
                                }
                            }
                        }
                        StateRow("Horizontal stack · Disabled") {
                            FieldRow {
                                WithState(AnchorPosition.center) { AlignmentGrid("Alignment", selection: $0, axis: .horizontal) }
                                WithState(AnchorPosition.bottomTrailing) { AlignmentGrid("Alignment", selection: $0) }.disabled(true)
                            }
                        }
                    }
                }
            }
            Specimen(title: "Right to left", note: "The grid mirrors with its fields: top leading is the top right point.") {
                InspectorHost {
                    InspectorSection {
                        FieldRow {
                            WithState(AnchorPosition.topLeading) { AlignmentGrid("Alignment", selection: $0) }
                            VStack(spacing: FieldMetrics.rowGap) {
                                WithState(15.0) { NumberField("Gap", prefix: .symbol("line.3.horizontal"), value: $0) }
                                WithState(16.0) { NumberField("Padding", prefix: .symbol("distribute.horizontal"), value: $0) }
                            }
                        }
                    }
                }
                .environment(\.layoutDirection, .rightToLeft)
            }
        }
    }

    @MainActor static var constraintsBox: GalleryEntry {
        element(
            "constraints-box", "Constraints Box", systemImage: "square.dashed",
            summary: """
                Which edges a layer is pinned to: a filled box with the layer as a landscape \
                outline marked "+", and a mark to each edge: pinned edges a bold accent bar, the \
                others a hairline. Click a mark to toggle it; VoiceOver reads four toggles. Two \
                field rows tall, beside two outlined selects with glyph prefixes.
                """
        ) {
            Specimen(title: "Beside its selects") {
                InspectorHost {
                    InspectorSection("Constraints") {
                        FieldRow {
                            WithState(Edge.Set([.leading, .top])) { ConstraintsBox("Constraints", selection: $0) }
                            VStack(spacing: FieldMetrics.rowGap) {
                                DropdownField("Horizontal Constraint", prefix: .symbol("arrow.left.to.line"), value: "Left") { Button("Left") {} }
                                DropdownField("Vertical Constraint", prefix: .symbol("arrow.up.to.line"), value: "Top") { Button("Top") {} }
                            }
                            .fieldVariant(.outlined)
                        }
                        StateRow("All pinned · Disabled") {
                            FieldRow {
                                WithState(Edge.Set.all) { ConstraintsBox("Constraints", selection: $0) }
                                WithState(Edge.Set()) { ConstraintsBox("Constraints", selection: $0) }.disabled(true)
                            }
                        }
                    }
                }
            }
        }
    }

    @MainActor static var sliderField: GalleryEntry {
        element(
            "slider-field", "Slider Field", systemImage: "slider.horizontal.3",
            summary: """
                An optional glyph, a capsule track in the field's fill with a hairline edge and a \
                white thumb inside it, no fill, taking all the room up to a compact number field \
                at the row's end, the row running to the section's edge. The title shows above the \
                row only when there is no glyph; it is always the VoiceOver name. Drag, click the \
                track, type, step or scrub: each gesture commits once, only when the value \
                changed. A detent (zero on a bipolar range, or detent:) is a dot on the track that \
                drags settle on. Without a step, \
                drags snap to the smallest change the format shows. Reset to Default in the \
                context menu.
                """
        ) {
            Specimen(title: "Titled, bipolar, with glyphs, a detent") {
                InspectorHost {
                    InspectorSection {
                        WithState(0.382) { SliderField("Blur", value: $0, in: 0...1, format: .value(unit: "%", fractionDigits: 1, scale: 100), defaultValue: 0) }
                        WithState(0.3) { SliderField("Exposure", value: $0, in: -2...2, step: 0.1, format: .value(fractionDigits: 1), defaultValue: 0) }
                        WithState(0.0) { SliderField("Contrast", prefix: .symbol("circle.righthalf.filled"), value: $0, in: -1...1, format: .value(scale: 100), defaultValue: 0) }
                        WithState(1.0) { SliderField("Opacity", prefix: .symbol("checkerboard.rectangle"), value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }
                        WithState(64.0) { SliderField("Padding", prefix: .symbol("distribute.horizontal"), value: $0, in: 0...200, format: .value(unit: "px")) }
                        WithState(0.0) { SliderField("Progressive Blur", prefix: .symbol("righttriangle"), value: $0, in: 0...1, format: .value(unit: "%", scale: 100), detent: 0.5) }
                    }
                }
            }
            Specimen(title: "Committed value, disabled, right to left", note: "The first previews through onChange and lands in onCommit.") {
                InspectorHost {
                    InspectorSection {
                        CommittedSliderSample()
                        StateRow("Disabled") {
                            WithState(0.6) { SliderField("Quality", prefix: .symbol("sparkles"), value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }.disabled(true)
                        }
                        StateRow("Right to left") {
                            WithState(-0.4) { SliderField("Balance", prefix: .symbol("speaker.wave.2"), value: $0, in: -1...1, format: .value(scale: 100), defaultValue: 0) }
                                .environment(\.layoutDirection, .rightToLeft)
                        }
                    }
                }
            }
        }
    }

    @MainActor static var colorField: GalleryEntry {
        element(
            "color-field", "Color Field", systemImage: "paintpalette",
            summary: """
                A color as a design tool writes a fill: swatch, hex and opacity in one field. The \
                swatch opens a popover with the palette's circles and the system color picker; hex \
                (3 or 6 digits, # optional) and opacity commit on Return. Like every field it \
                writes its binding and calls onCommit once per change (a popover visit is one). \
                Numbers are left-aligned; right to left they sit beside the swatch.
                """
        ) {
            Specimen(title: "With and without opacity") {
                InspectorHost {
                    InspectorSection {
                        FieldRow { WithState(SampleColor.orange) { ColorField("Fill", selection: $0) } }
                        FieldRow {
                            WithState(SampleColor.white) { ColorField("Text Color", selection: $0, supportsOpacity: false) }
                            WithState(32.0) { NumberField("Size", prefix: .symbol("textformat.size"), value: $0, format: .value(unit: "pt")) }
                        }
                    }
                }
            }
            Specimen(title: "States, right to left") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Focus (the hex)") { FieldRow { WithState(SampleColor.blue) { ColorField("Stroke", selection: $0) } }.previewFieldState(.focused) }
                        StateRow("Disabled") { FieldRow { WithState(SampleColor.green) { ColorField("Shadow", selection: $0) } }.disabled(true) }
                        StateRow("Right to left") {
                            FieldRow { WithState(SampleColor.orange) { ColorField("Fill", selection: $0) } }
                                .environment(\.layoutDirection, .rightToLeft)
                        }
                    }
                }
            }
        }
    }

    @MainActor static var colorSwatches: GalleryEntry {
        element(
            "color-swatches", "Color Swatches", systemImage: "circle.grid.3x3",
            summary: """
                A palette as color circles with the accent selection ring, wrapping as the width \
                runs out. Lives inside a color field's popover and anywhere a palette alone is \
                enough. Arrow keys move the choice; VoiceOver reads color names.
                """
        ) {
            Specimen(title: "Standard and long palettes") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Standard palette") {
                            WithState(Color.red) { ColorSwatches("Text Color", selection: $0) }
                        }
                        StateRow("Long palette, wrapping") {
                            WithState(Color.teal) { ColorSwatches("Highlight", selection: $0, palette: [.white, .black, .gray, .red, .orange, .yellow, .green, .mint, .teal, .cyan, .blue, .indigo, .purple, .pink, .brown]) }
                        }
                        StateRow("Disabled") {
                            WithState(Color.blue) { ColorSwatches("Text Color", selection: $0) }.disabled(true)
                        }
                    }
                }
            }
        }
    }

    @MainActor static var swatchGrid: GalleryEntry {
        element(
            "swatch-grid", "Swatch Grid", systemImage: "square.grid.4x3.fill",
            summary: """
                Many swatches without captions; titles are help and VoiceOver names. Pictures \
                fill square swatches and the chosen one takes the accent ring (pictureTile); \
                glyphs sit on field-height tiles 2 pt apart and the chosen one is the raised \
                tile (glyphTile), as a segment. One keyboard stop.
                """
        ) {
            Specimen(title: "Pictures, six columns; glyphs, six") {
                InspectorHost {
                    InspectorSection {
                        StateRow("Pictures") {
                            WithState(3) { SwatchGrid("Background", selection: $0, options: Array(0..<12), optionTitle: { Text(SampleArt.gradientNames[$0]) }) { SampleArt.gradient($0) } }
                        }
                        StateRow("Glyphs") {
                            WithState("Arrow") { SwatchGrid("Cursor", selection: $0, options: CursorSample.names, optionTitle: { Text($0) }, systemImage: CursorSample.symbol) }
                        }
                        StateRow("Glyphs · disabled") {
                            WithState("I-Beam") { SwatchGrid("Cursor", selection: $0, options: CursorSample.names, optionTitle: { Text($0) }, systemImage: CursorSample.symbol) }
                                .disabled(true)
                        }
                    }
                }
            }
        }
    }

    @MainActor static var galleryButton: GalleryEntry {
        element(
            "gallery-button", "Gallery Button", systemImage: "photo.on.rectangle",
            summary: """
                A dropdown field with its preview in the prefix slot (a 14 pt swatch), for choices \
                that need a gallery of pictures in a popover (wallpapers, looks); its value starts \
                where every field's value starts. The detail follows the value and drops out \
                when the field is narrow. A plain list of choices is a DropdownField.
                """
        ) {
            Specimen(title: "Preview, detail, long value, disabled") {
                InspectorHost {
                    InspectorSection {
                        FieldRow {
                            GalleryButton("Wallpaper", value: "Lagoon", detail: "Gradient", action: {}) { SampleArt.gradient(3) }
                        }
                        StateRow("Beside a prefixed field") {
                            FieldRow {
                                GalleryButton("Look", value: "Warm Film Emulation With Grain", action: {}) { SampleArt.gradient(10) }
                                WithState(0.8) { NumberField("Strength", prefix: .symbol("sparkles"), value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }
                            }
                        }
                        StateRow("No preview") {
                            FieldRow { GalleryButton("Preset", value: "Default", action: {}) }
                        }
                        StateRow("Disabled") {
                            FieldRow { GalleryButton("Wallpaper", value: "Lagoon", action: {}) { SampleArt.gradient(3) } }
                                .disabled(true)
                        }
                    }
                }
            }
        }
    }

    @MainActor static var fieldButton: GalleryEntry {
        element(
            "field-button", "Field Button", systemImage: "button.horizontal",
            summary: """
                .buttonStyle(.field): a button drawn as a field, at a field's height on the grid. \
                One spans the row, two share it. .field(prominent: true) fills with the tint (one \
                per column); role: .destructive draws the title red. A section's actions use it. \
                Every field button carries a glyph before its title.
                """
        ) {
            Specimen(title: "Quiet, prominent, destructive, disabled") {
                InspectorHost {
                    InspectorSection {
                        FieldRow { Button("Generate Captions", systemImage: "captions.bubble") {} }
                        FieldRow { Button("Fit", systemImage: "arrow.down.right.and.arrow.up.left.rectangle") {}; Button("Fill", systemImage: "arrow.up.left.and.arrow.down.right.rectangle") {} }
                        FieldRow { Button("Export", systemImage: "square.and.arrow.up") {}.buttonStyle(.field(prominent: true)) }
                        FieldRow { Button("Delete Zoom", systemImage: "trash", role: .destructive) {}; Button("Record", systemImage: "record.circle") {}.disabled(true) }
                    }
                    .buttonStyle(.field)
                }
            }
        }
    }

    // MARK: Structure

    @MainActor static var form: GalleryEntry {
        element(
            "inspector-form", "Inspector Form", systemImage: "sidebar.right",
            summary: """
                The host of every inspector column: Form { … }.formStyle(.inspector). Sections one \
                after another, a full-width divider between them, no boxes. A LabeledContent draws \
                its label above its control, the same as a titled FieldRow. Give the window's \
                canvas default focus so a value field doesn't take it.
                """
        ) {
            Specimen(title: "LabeledContent and kit rows read as one") {
                InspectorHost {
                    InspectorSection("Background") {
                        LabeledContent("Fill") {
                            WithState("Gradient") { DropdownField("Fill", selection: $0) { ForEach(["Gradient", "Color", "Image"], id: \.self) { Text($0).tag($0) } } }
                        }
                        WithState(40.0) { SliderField("Blur", value: $0, in: 0...100, step: 1) }
                    }
                    InspectorSection("Last section") {
                        InspectorValueRow("Ends", value: "Without a rule")
                    }
                }
            }
            Specimen(title: "Disabled", note: "Labels, values and fields dim together.") {
                InspectorHost {
                    InspectorSection("Export") {
                        WithState("H.264") { InspectorPicker("Codec", selection: $0) { ForEach(["H.264", "HEVC", "ProRes"], id: \.self) { Text($0).tag($0) } } }
                        WithState(0.8) { SliderField("Quality", value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }
                        WithState(true) { InspectorToggle("Include Audio", isOn: $0) }
                    } footer: {
                        Text("Exports use the project's frame rate.")
                    }
                    .disabled(true)
                }
            }
        }
    }

    @MainActor static var section: GalleryEntry {
        element(
            "inspector-section", "Inspector Section", systemImage: "rectangle.split.1x2",
            summary: """
                A header (title, detail, icon actions, add, reset, the eye on/off toggle), rows on the \
                grid, actions as field buttons, a footer. Off keeps rows, disabled. Reset shows \
                only while the section differs from its defaults. onAdd with no content is an \
                empty, addable section: a grey title and a "+".
                """
        ) {
            Specimen(title: "On/off, reset, header actions") {
                InspectorHost {
                    WithState(true) { on in
                        InspectorSection("Shadow", isOn: on, isDefault: false, onReset: {}) {
                            WithState(0.35) { SliderField("Opacity", value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }
                        } accessory: {
                            IconButton("Shadow Styles", systemImage: "square.stack") {}
                        } footer: {
                            Text("A shadow widens the exported frame.")
                        }
                    }
                    WithState(false) { on in
                        InspectorSection("Shadow (off)", isOn: on) {
                            WithState(0.35) { SliderField("Opacity", value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }
                        }
                    }
                    InspectorSection("Goals", detail: "3 of 4 on track", onAdd: {}) {
                        InspectorValueRow("Fitness", value: "2 of 5")
                    }
                }
            }
            Specimen(title: "Addable, actions, untitled, long title") {
                InspectorHost {
                    InspectorSection("Fill", onAdd: {}) {}
                    InspectorSection("Effects", onAdd: {}) {} footer: { Text("Drag an effect onto the clip.") }
                    InspectorSection("Captions") {
                        WithState("English") { InspectorPicker("Language", selection: $0) { Text("English").tag("English") } }
                    } actions: {
                        Button("Generate Captions", systemImage: "captions.bubble") {}
                    }
                    InspectorSection("A very long section title that has to truncate somewhere", isOn: .constant(true)) {
                        InspectorValueRow("Value", value: "1")
                    }
                    InspectorSection {} actions: {
                        Button("Delete Zoom", systemImage: "trash", role: .destructive) {}
                    }
                }
            }
        }
    }

    @MainActor static var valueRow: GalleryEntry {
        element(
            "inspector-value-row", "Value Row", systemImage: "list.bullet.rectangle",
            summary: """
                Read-only facts as plain rows: the name secondary in the first column, the value \
                primary in the second, selectable, tabular digits. No box, no rules: values share \
                one left edge. InspectorValueList sets a run tight.
                """
        ) {
            Specimen(title: "A list and long values") {
                InspectorHost {
                    InspectorSection("Project") {
                        InspectorValueList(["Name": "Untitled Project", "Duration": "00:00:51:17", "Size": "1920 × 1080", "Frame Rate": "24 fps", "Tracks": "1 video, 2 audio"])
                    }
                    InspectorSection("Metadata") {
                        InspectorValueList(["com.apple.quicktime.make": "Apple", "com.apple.quicktime.model": "iPhone 17 Pro", "Location": "+41.3851+002.1734/"] as KeyValuePairs<String, String>)
                    }
                }
            }
        }
    }

    @MainActor static var itemRow: GalleryEntry {
        element(
            "inspector-item-row", "Item Row", systemImage: "list.bullet.indent",
            summary: """
                A list inside an inspector section (timeline elements, layers, markers): the \
                kind glyph quiet where the title starts, the name, a secondary figure ending under \
                the header's detail; the chosen item on the accent's wash in a field's shape, the \
                others lifted by the one hover. Sidebars keep List(.sidebar) and MetaRow.
                """
        ) {
            Specimen(title: "Chosen, at rest, long names, disabled") {
                InspectorHost {
                    WithState(Optional("zoom-2")) { selection in
                        InspectorSection("Zoom", detail: "3") {
                            InspectorItemRow("Zoom 1", detail: "2.0× · 0:03", systemImage: "plus.magnifyingglass", value: "zoom-1", selection: selection)
                            InspectorItemRow("Zoom on the settings panel of the app", detail: "1.5× · 0:06", systemImage: "plus.magnifyingglass", value: "zoom-2", selection: selection)
                            InspectorItemRow("Zoom 3", detail: "2.5× · 0:02", systemImage: "plus.magnifyingglass", value: "zoom-3", selection: selection)
                        }
                        InspectorSection("Captions", detail: "1", isOn: .constant(false)) {
                            InspectorItemRow("Welcome to the tour", detail: "0:04", systemImage: "captions.bubble", value: "caption-1", selection: selection)
                        }
                    }
                }
            }
        }
    }

    @MainActor static var subheading: GalleryEntry {
        element(
            "inspector-subheading", "Subheading", systemImage: "textformat.size.smaller",
            summary: "A title for a run of rows inside a section: body size, regular, quieter than the section's semibold title."
        ) {
            Specimen(title: "Runs of rows") {
                InspectorHost {
                    InspectorSection("Audio") {
                        InspectorSubheading("Fades")
                        FieldRow { WithState(0.5) { NumberField("Fade In", prefix: "In", value: $0, format: .value(unit: "s", fractionDigits: 1)) }; WithState(1.0) { NumberField("Fade Out", prefix: "Out", value: $0, format: .value(unit: "s", fractionDigits: 1)) } }
                        InspectorSubheading("Levels")
                        WithState(-3.0) { SliderField("Volume", value: $0, in: -60...12, format: .value(unit: "dB", fractionDigits: 1), defaultValue: 0) }
                    }
                }
            }
        }
    }

    @MainActor static var picker: GalleryEntry {
        element(
            "inspector-picker", "Picker", systemImage: "filemenu.and.selection",
            summary: "InspectorPicker: the word-labeled dropdown, its title above and a DropdownField across the field columns, with an optional prefix."
        ) {
            Specimen(title: "Plain, prefixed, sections in the menu") {
                InspectorHost {
                    InspectorSection("Captions") {
                        WithState("English (United States)") { InspectorPicker("Language", selection: $0) { ForEach(["English (United States)", "French (France)"], id: \.self) { Text($0).tag($0) } } }
                        WithState(CanvasAspect.widescreen) { a in InspectorPicker("Aspect Ratio", prefix: .symbol(a.wrappedValue.systemImage), selection: a) { CanvasAspectChoices() } }
                        WithState(Easing.smooth) { InspectorPicker("Easing", selection: $0) { ForEach(Easing.allCases, id: \.self) { Text($0.rawValue).tag($0) } } }.disabled(true)
                    }
                }
            }
        }
    }

    @MainActor static var toggle: GalleryEntry {
        element(
            "inspector-toggle", "Toggle", systemImage: "checkmark.square",
            summary: """
                InspectorToggle: an option as a field checkbox before its title (a small square \
                on the field fill, the tint with a white check when on; a switch on iOS), with an \
                optional explanation in the label style, the same as a footer (ToggleTitle). \
                Options are always worded this way; section and group on/off use the eye.
                """
        ) {
            Specimen(title: "With and without detail, disabled, long") {
                InspectorHost {
                    InspectorSection("Transitions") {
                        WithState(true) { InspectorToggle("Follow Cursor", detail: "Off, the zoom holds where it starts.", isOn: $0) }
                        WithState(false) { InspectorToggle("Snap to Beats", isOn: $0) }
                        WithState(true) { InspectorToggle("Disabled", detail: "Dims with its detail.", isOn: $0) }.disabled(true)
                        WithState(false) { InspectorToggle("Skip the start animation so the zoom snaps in instead of easing", detail: "Off, the zoom eases in over the block's first half second.", isOn: $0) }
                        WithState(true) { on in Toggle(isOn: on) { ToggleTitle("ToggleTitle in a Toggle", detail: "For a Toggle of your own.") }.toggleStyle(FieldCheckboxToggleStyle()) }
                    }
                }
            }
        }
    }

    @MainActor static var disclosure: GalleryEntry {
        element(
            "toggle-disclosure-group", "Toggle Disclosure Group", systemImage: "chevron.right.square",
            summary: "A run of rows that opens and closes and can be switched: chevron and title leading, the eye toggle in the accessory column; rows disabled while off."
        ) {
            Specimen(title: "Open and on, closed, open and off") {
                InspectorHost {
                    InspectorSection("Audio") {
                        WithState(true) { on in
                            ToggleDisclosureGroup("Noise Reduction", isOn: on, isExpanded: .constant(true)) {
                                WithState(0.5) { SliderField("Amount", value: $0, in: 0...1, format: .value(unit: "%", scale: 100)) }
                            }
                        }
                        WithState(true) { ToggleDisclosureGroup("Equalizer", isOn: $0) { EmptyView() } }
                        WithState(false) { on in
                            ToggleDisclosureGroup("Compressor", isOn: on, isExpanded: .constant(true)) {
                                WithState(-18.0) { SliderField("Threshold", value: $0, in: -60...0, format: .value(unit: "dB")) }
                            }
                        }
                        ToggleDisclosureGroup("Always on, no toggle", isExpanded: .constant(true)) {
                            InspectorValueRow("Latency", value: "12 ms")
                        }
                    }
                }
            }
        }
    }

    @MainActor static var textField: GalleryEntry {
        element(
            "inspector-text-field", "Text Field", systemImage: "character.textbox",
            summary: "InspectorTextField: a word-labeled TextValueField that writes its binding and calls onCommit once per edit."
        ) {
            Specimen(title: "Single line, prompt, multi-line, disabled") {
                InspectorHost {
                    InspectorSection("Clip") {
                        WithState("Interview A") { InspectorTextField("Name", text: $0) }
                        WithState("") { InspectorTextField("Marker", text: $0, prompt: Text("Untitled")) }
                        WithState("Cut the first breath before the answer.") { InspectorTextField("Note", text: $0, axis: .vertical) }
                        WithState("Read only") { InspectorTextField("Locked", text: $0) }.disabled(true)
                    }
                }
            }
        }
    }

    // MARK: Status

    @MainActor static var message: GalleryEntry {
        element(
            "inspector-message", "Message", systemImage: "exclamationmark.bubble",
            summary: "A short info, warning or error inside a section: a filled symbol in a fixed slot carries the color, so every kind's text starts on one x; the text is in the label style, as footers and toggle details, running to the text measure."
        ) {
            Specimen(title: "Kinds, long text") {
                InspectorHost {
                    InspectorSection("Transcript") {
                        InspectorMessage("Transcription runs on this Mac.")
                        InspectorMessage("The microphone was muted for part of the recording.", kind: .warning)
                        InspectorMessage("The file couldn't be read. It may have moved, or the disk it's on may not be connected.", kind: .error)
                    }
                }
            }
        }
    }

    @MainActor static var progressRow: GalleryEntry {
        element(
            "inspector-progress-row", "Progress Row", systemImage: "progress.indicator",
            summary: "A running task: title and percentage over a slider's 4 pt pill track filled with the tint, cancel (a bare xmark) in the accessory column. Indeterminate rows sweep a segment along the track (still with Reduce Motion) and are the same height."
        ) {
            Specimen(title: "Determinate, indeterminate, no cancel, long title") {
                InspectorHost {
                    InspectorSection("Tasks") {
                        InspectorProgressRow("Transcribing…", value: 0.62, onCancel: {})
                        InspectorProgressRow("Preparing…", value: nil, onCancel: {})
                        InspectorProgressRow("Analyzing audio", value: 0.2)
                        InspectorProgressRow("Exporting “Interview with the director, take 3”", value: 0.9, onCancel: {})
                    }
                }
            }
        }
    }

    @MainActor static var statusRow: GalleryEntry {
        element(
            "inspector-status-row", "Status Row", systemImage: "record.circle",
            summary: "A state and the action that changes it on the grid: status in the first column, a field button in the second; a live status takes a tint."
        ) {
            Specimen(title: "At rest and live") {
                InspectorHost {
                    InspectorSection("Voiceover") {
                        InspectorStatusRow(status: "Ready") { Button("Record", systemImage: "record.circle") {} }
                        InspectorStatusRow(status: String("00:12.4"), tint: .red) { Button("Stop", systemImage: "stop.fill") {} }
                        LevelMeter("Input Level", level: 0.55, peak: 0.8)
                    }
                }
            }
        }
    }

    @MainActor static var emptyState: GalleryEntry {
        element(
            "inspector-empty-state", "Empty State", systemImage: "square.dashed",
            summary: "What an inspector shows with nothing to inspect, in the column's grammar: a secondary glyph, a heading, a label-style description, its actions as field buttons, centered. Shown instead of the form, under the same bar. A list that can gain items is an addable section instead."
        ) {
            Specimen(title: "With an action") {
                ColumnHost(height: 320) {
                    InspectorEmptyState("No Recording", systemImage: "record.circle", description: "Record your screen to start a project.") {
                        Button("New Recording", systemImage: "record.circle") {}
                    }
                    .inspectorHeaderBar(title: "Project")
                }
            }
            Specimen(title: "Under a header bar") {
                ColumnHost(height: 320) {
                    InspectorEmptyState("No Selection", systemImage: "cursorarrow.rays", description: "Select a zoom on the timeline to edit it.")
                        .inspectorHeaderBar(title: "Timeline")
                }
            }
        }
    }

    // MARK: Bars

    @MainActor static var pageBar: GalleryEntry {
        element(
            "inspector-page-bar", "Page Bar", systemImage: "menubar.rectangle",
            summary: """
                A column's pages as one full-width icon segmented control pinned at the top with \
                .inspectorPageBar(selection:pages:), as tall as the header bar. Too narrow for \
                every segment, it becomes a dropdown of the pages.
                """
        ) {
            Specimen(title: "Two, five, six and nine pages", note: "Nine pages don't fit a 260 pt column: the bar becomes a dropdown.") {
                VStack(spacing: 0) {
                    WithState(FilmatteProjectPage.project) { InspectorPageBar(selection: $0, pages: FilmatteProjectPage.allCases) }
                    Divider()
                    WithState(FilmatteClipPage.video) { InspectorPageBar(selection: $0, pages: FilmatteClipPage.allCases) }
                    Divider()
                    WithState(ScreencapSettingsPage.frame) { InspectorPageBar(selection: $0, pages: ScreencapSettingsPage.allCases) }
                    Divider()
                    WithState(ManyPages.layout) { InspectorPageBar(selection: $0, pages: ManyPages.allCases) }
                }
            }
            Specimen(title: "Pinned over a scrolling column") {
                ColumnHost(height: 360) {
                    WithState(FilmatteClipPage.audio) { page in
                        Form {
                            InspectorSection("Volume", isDefault: false, onReset: {}) {
                                WithState(-3.0) { SliderField("Volume", prefix: .symbol("speaker.wave.2"), value: $0, in: -60...12, step: 0.5, format: .value(unit: "dB", fractionDigits: 1), defaultValue: 0) }
                            }
                            InspectorSection("Fades") {
                                FieldRow { WithState(0.5) { NumberField("Fade In", prefix: "In", value: $0, format: .value(unit: "s", fractionDigits: 1)) }; WithState(1.0) { NumberField("Fade Out", prefix: "Out", value: $0, format: .value(unit: "s", fractionDigits: 1)) } }
                            }
                        }
                        .formStyle(.inspector)
                        .inspectorPageBar(selection: page, pages: FilmatteClipPage.allCases)
                    }
                }
            }
        }
    }

    @MainActor static var headerBar: GalleryEntry {
        element(
            "inspector-header-bar", "Header Bar", systemImage: "chevron.backward.square",
            summary: "A selection's name centered with a back icon button, pinned with .inspectorHeaderBar(title:onBack:), as tall as the page bar. Long names truncate in the middle."
        ) {
            Specimen(title: "With and without back, long title") {
                VStack(spacing: 0) {
                    InspectorHeaderBar(title: "Zoom", onBack: {})
                    Divider()
                    InspectorHeaderBar(title: "Timeline")
                    Divider()
                    InspectorHeaderBar(title: String("Interview with the director, take 3.mov"), onBack: {})
                }
            }
        }
    }

    // MARK: Stress

    @MainActor static var stress: GalleryEntry {
        element(
            "inspector-stress", "Stress Tests", systemImage: "exclamationmark.triangle",
            summary: """
                The same column under the conditions apps meet: strings 30% longer; right to \
                left; a custom tint; everything disabled. Check a \
                change here at every column width.
                """
        ) {
            Specimen(title: "Longer strings") { InspectorHost { StressColumn(long: true) } }
            Specimen(title: "Right to left") { InspectorHost { StressColumn() }.environment(\.layoutDirection, .rightToLeft) }
            Specimen(title: "Orange tint") { InspectorHost { StressColumn() }.tint(.orange) }
            Specimen(title: "Disabled") { InspectorHost { StressColumn() }.disabled(true) }
        }
    }
}

/// A slider over a committed value: drags preview, the release commits.
struct CommittedSliderSample: View {
    @State private var committed = 0.5
    @State private var commits = 0

    var body: some View {
        SliderField("Committed (\(commits) commits)", value: committed, in: 0...1, format: .value(unit: "%", scale: 100), defaultValue: 0.5) { value in
            committed = value
            commits += 1
        }
    }
}

/// One of every kind of row, for the stress tests. `long` makes every string about 30% longer.
struct StressColumn: View {
    var long = false
    @State private var isOn = true
    @State private var corners = CornerStyle.rounded
    @State private var opacity = 0.35
    @State private var blend = BlendMode.normal
    @State private var position = AnchorPosition.topLeading
    @State private var color = SampleColor.yellow
    @State private var follow = true
    @State private var x = 10.0
    @State private var link = true

    private func text(_ short: String, _ longer: String) -> String { long ? longer : short }

    var body: some View {
        InspectorSection(text("Shadow", "Schlagschatten"), isOn: $isOn, isDefault: false, onReset: {}) {
            InspectorPicker(text("Blend", "Mischmodus"), selection: $blend) {
                ForEach(BlendMode.allCases, id: \.self) { Text(text($0.rawValue, $0.rawValue + " (erweitert)")).tag($0) }
            }
            SliderField(text("Opacity", "Deckkraft der Ebene"), value: $opacity, in: 0...1, format: .value(unit: "%", scale: 100), defaultValue: 0.5)
            FieldRow(text("Offset", "Versatz des Schattens")) {
                NumberField("X", prefix: "X", value: $x, format: .value(unit: text("px", "Pixel")))
                DropdownField(text("Unit", "Einheit"), value: text("Points", "Bildschirmpunkte")) { Button("Points") {} }
            } accessory: {
                IconToggle(text("Link", "Verknüpfen"), systemImage: "link", isOn: $link)
            }
            InspectorToggle(text("Follow Cursor", "Dem Mauszeiger folgen"), detail: text("Off, the zoom holds where it starts.", "Aus: Der Zoom bleibt dort, wo er beginnt, statt dem Zeiger zu folgen."), isOn: $follow)
        } accessory: {
            IconButton(text("Remove Shadow", "Schatten entfernen"), systemImage: "minus") {}
        } footer: {
            Text(text("A shadow widens the exported frame.", "Ein Schatten vergrößert das exportierte Bild über das Fenster hinaus."))
        }
        InspectorSection(text("Corners", "Fensterecken")) {
            FieldRow {
                IconSegmentedControl(text("Corners", "Fensterecken"), selection: $corners, options: CornerStyle.allCases, optionTitle: { Text(text($0.rawValue, $0.rawValue + "ecke")) }, glyph: \.glyph)
                Spacer()
            }
            FieldRow {
                AlignmentGrid(text("Position", "Positionierung"), selection: $position)
                Spacer()
            }
            FieldRow(text("Text Color", "Textfarbe der Untertitel")) {
                ColorField(text("Text Color", "Textfarbe der Untertitel"), selection: $color)
            }
            InspectorProgressRow(text("Transcribing…", "Transkription läuft…"), value: 0.42, onCancel: {})
            InspectorMessage(text("The microphone was muted.", "Das Mikrofon war teilweise stummgeschaltet."), kind: .warning)
            InspectorValueRow(text("Duration", "Gesamtdauer"), value: "00:00:51:17")
        }
        InspectorSection(text("Effects", "Effekte und Filter"), onAdd: {}) {}
    }
}

enum CursorSample {
    static let names = ["Arrow", "Pointing Hand", "Crosshair", "I-Beam", "Hidden", "Large Arrow"]

    static func symbol(_ name: String) -> String {
        switch name {
        case "Hidden": "eye.slash"
        case "I-Beam": "character.cursor.ibeam"
        case "Crosshair": "plus"
        case "Pointing Hand": "hand.point.up.left"
        case "Large Arrow": "cursorarrow.rays"
        default: "cursorarrow"
        }
    }
}

/// More pages than a narrow column has room for, to show the page bar's overflow.
enum ManyPages: String, CaseIterable, InspectorPageItem {
    case layout, text, color, effects, audio, motion, captions, export, info

    var title: LocalizedStringResource {
        switch self {
        case .layout: "Layout"
        case .text: "Text"
        case .color: "Color"
        case .effects: "Effects"
        case .audio: "Audio"
        case .motion: "Motion"
        case .captions: "Captions"
        case .export: "Export"
        case .info: "Info"
        }
    }

    var systemImage: String {
        switch self {
        case .layout: "rectangle.3.group"
        case .text: "textformat"
        case .color: "camera.filters"
        case .effects: "sparkles"
        case .audio: "waveform"
        case .motion: "wand.and.stars"
        case .captions: "captions.bubble"
        case .export: "square.and.arrow.up"
        case .info: "info.circle"
        }
    }
}
