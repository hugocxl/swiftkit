# SwiftUI Kit

The components of the sidebars and inspector columns in my Mac apps, in one Swift package.
Stock SwiftUI, no dependencies, macOS 26 and iOS 26.

```swift
.package(url: "https://github.com/hugocxl/swiftui-kit.git", from: "0.1.0")
```

```swift
import SwiftUIKit

Form {
    InspectorSection("Position") {
        FieldRow {
            NumberField("X", prefix: "X", value: $x)
            NumberField("Y", prefix: "Y", value: $y)
        } accessory: {
            IconToggle("Constraints", systemImage: "square.dashed", isOn: $constrains)
        }
    }
    InspectorSection("Captions") {
        InspectorPicker("Language", selection: $language) { … }
    } actions: {
        Button("Generate Captions", systemImage: "captions.bubble", action: generate)
    } footer: {
        Text("Transcription runs on this Mac.")
    }
}
.formStyle(.inspector)
```

## What is in it

- **Typography**: five text styles, two weights, nothing heavier than semibold. `title`,
  `heading`, `body`, `label` and `caption`; heading, body and label share one size and differ
  only in weight and color. `KitText("Canvas", role: .heading)` or `.textRole(.label)`.

- **Inspector**: the Figma-style properties panel: `InspectorSection` (header icons, switch,
  reset, addable), value, picker, toggle and text rows, status, progress and message rows, empty
  state, page bar and header bar.
- **Controls**: the field grid (`FieldGrid`, `FieldRow`, `FieldPrefix`), `NumberField` (scrub,
  step, presets), `TextValueField`, `DropdownField`, `IconButton`, `IconToggle`,
  `IconActionGroup`, `IconSegmentedControl`, `AlignmentGrid`, `ConstraintsBox`, `SliderField`
  with `UnitValueFormatStyle`, `ColorField`, `ColorSwatches`, `SwatchGrid`,
  `GalleryButton`, `.buttonStyle(.field)`, `.selectionRing`.
- **Sidebar**: `SidebarRow`, `SidebarSectionHeader`, `Checkbox`, `CheckRow`, `InlineAddField`,
  `MediaRow`, `MetaRow`, `SuggestionRow`, `MonthGrid`, `CardSection`, `InsetCard`.
- **Indicators**: `ProgressBar`, `ProgressRing`, `TickGauge`, `StatusDot`, `StatusPill`, `Chip`,
  `SymbolTile`, `WeekDots`, `HeatStrip`, `LevelMeter`, `FigureRow`.

## Gallery

`scripts/run.sh` opens the gallery: every component with its variants, and compositions that
rebuild real panels of Filmatte, Screencap and SuperRoutine in real windows. The toolbar switches
appearance and column width.

## License

MIT
