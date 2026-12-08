# SwiftUI Kit

`SwiftUIKit`: the shared components of the sidebars and inspector columns in Hugo's apps
(Filmatte, Screencap, SuperRoutine, and the next ones). Stock SwiftUI, no dependencies, macOS 26
and iOS 26. The Mac is the only consumer today; iOS and iPadOS must keep building and look right.

## Commands

```sh
scripts/validate.sh                       # macOS build (warnings as errors), tests, iOS build, gallery bundle
scripts/run.sh / scripts/stop.sh          # build and open this checkout's gallery app / quit it
scripts/snapshot.sh out.png --entry <id> [--appearance dark|light]
scripts/snapshot.sh out.png --composition <id> [--appearance dark|light]
swift scripts/measure-fields.swift out.png [x y w h]   # heights of filled rects (2x: 56 px = 28 pt)
```

A change is finished when `scripts/validate.sh` passes and every entry it touches has been looked
at with `scripts/snapshot.sh` in light and dark. Quit the gallery you opened.

## Layout

- `Sources/SwiftUIKit/Foundations`: `Spacing`, `Radius`, `Stroke`, `Opacity`, `ColumnWidth`,
  `HitArea` (Metrics.swift); `InspectorMetrics`, `FieldMetrics` (the control grid),
  `SidebarMetrics`, `IndicatorMetrics`; field fills and strokes by state (FieldStyle.swift:
  `FieldColors`, `GlyphEmphasis`, `FieldVariant`, `.fieldBackground`); shared treatments in
  Interaction.swift (`glyphTile`, `pictureTile`, `hoverHighlight`, `hitTarget`); text roles and the glyph styles `controlGlyph()`/`chevronGlyph()`
  (Typography.swift); `Color.ink` and optional-tint resolution (ColorRoles.swift); `ProgressValue`.
- `Sources/SwiftUIKit/Platform`: the only place with `#if os(...)` (PlatformStyles.swift).
  Components call these and stay platform-free.
- `Sources/SwiftUIKit/Inspector`: form style, sections, rows, facts, item rows, status, bars.
- `Sources/SwiftUIKit/Controls`: the field grid (`FieldGrid`, `FieldRow`, `FieldPrefix`) and its
  controls: `NumberField`, `TextValueField`, `DropdownField`, `IconButton`, `IconToggle`,
  `IconActionGroup`, `IconSegmentedControl`, `AlignmentGrid`, `ConstraintsBox`, `SliderField`,
  `ColorField`, `ColorSwatches`, `SwatchGrid` (pictures, or glyphs via `systemImage:`),
  `GalleryButton`, `FieldCheckboxToggleStyle`, `.buttonStyle(.field)`.
- `Sources/SwiftUIKit/Sidebar`: rows and headers for a `List(.sidebar)`; `Indicators`: read-only marks.
- `Examples/Gallery`: an entry per public component; compositions rebuild the apps' real panels.

## Why & Invariants

- **The system draws chrome.** Columns, materials, separators, list selection and sidebar headers
  come from `NavigationSplitView`, `.inspector`, `List(.sidebar)`; components never fake them.
- **Components never know an app's models.** They take values, bindings, closures and view
  builders. `LookSection`, `HabitRow`, an app's tab enum stay in the app, built from these parts.
- **Style through SwiftUI's extension points** (`FormStyle`, `LabeledContentStyle`, `ToggleStyle`,
  `@Entry`) so app code keeps writing `Form`, `LabeledContent`, `Toggle`, `Picker`.
- **Semantic color and text styles only.** `.primary/.secondary/.tertiary`, `.fill.*`,
  `.separator`, `.tint`, named system colors passed in by the caller. No hex, no `Color(white:)`,
  no point sizes for text; text sizes come only from the text styles below.
  Figures use `.monospacedDigit()`. SF Symbols only, plus the kit's drawn `KitGlyph`s.
- **Five text styles, two weights.** All text uses a `TextRole` (`KitText(_:role:)` or
  `.textRole(_:)`): `title` (title3 semibold), `heading` (body
  size, semibold), `body` (body), `label` (body size, secondary), `caption` (subheadline size). Heading, body and
  label share one size and differ only in weight and color. Nothing heavier than semibold; no `.font(...)`, `.bold()` or
  `.fontWeight(...)` in components. Emphasis is color; figures add `.monospacedDigit()`. The one
  exception is the system's: a selected `List(.sidebar)` row turns semibold; leave it.
- **One glyph.** Every control symbol (icon buttons, toggles, action groups, segments, glyph
  tiles, prefixes) is `controlGlyph()` (body size, regular, medium scale); chevrons are
  `chevronGlyph()`. Color from `FieldColors.glyph(_:)`: `.action` (primary, near-black/near-white)
  for anything that acts or is chosen, header and trailing icons, chevrons; `.quiet` (secondary)
  only for prefixes, unchosen segments, "+", a state glyph while off. Grey titles: empty sections.
  Outline symbols (not `.fill`); one symbol per meaning: blend `drop`, saturation
  `drop.halffull`, blur `asterisk`, Fit/Fill the `….rectangle` arrows; a mirrored pair rotates
  one symbol. No close SF match to Figma: the kit draws it (`KitGlyph`, `IconButton(_:glyph:)`;
  Shapes beside the corner mark in FieldLayout.swift, `GlyphMetrics`, `Stroke.glyph`): collapse
  (four arrows in), flips (▷|◁, vertical turned), aligns (two solid bars, 1 pt line).
- **One selection language.** A choice drawn as a glyph (segments, glyph tiles) is chosen by the
  raised tile, its glyph primary, as in Figma: `.glyphTile(isSelected:)`. Only pictures that fill
  their tile (color circles, picture swatches, thumbnail tiles) take the outset accent ring
  instead: `.pictureTile(isSelected:in:)`. Never draw either by hand.
- **One accent rule.** The tint marks on states (a mode toggle's wash), the alignment bars and
  pinned edges, picture selections and focus. Never decoration or icons at rest. A state
  toggle (`IconToggle(…, offSystemImage:)`, the eye) shows its state by its glyph, no wash.
- **One of each.** One wash: `FieldColors.onWash(tint)` for every tinted fill. One track:
  `FieldColors.track()` for every empty part of a bar, ring, meter or day mark (a slider's
  track is a field: the field fill, a hairline edge). One
  hover: `hoverHighlight` (`FieldColors.hoverFill` at the field radius), for icon buttons, toggles
  and day tiles too; never fill a hover by hand. One radius rule
  (`Radius.forHeight`): ≤8 pt tall 1, ≤20 pt 4, field-sized 6; tracks and thumbs are pills.
- **Focus is the field's 1 pt accent border**, on fields and around every `ChoiceGrid` control
  (segments, page bar, tiles, swatches, alignment grid); `previewFieldState(.focused)` shows it.
- **One control height.** Every control (fields, dropdowns, buttons, icon buttons, segments,
  page bar, color field, slider and checkbox rows) is `FieldMetrics.height` (28); multi-row ones
  are whole rows, `FieldMetrics.height(rows:)` (alignment grid, constraints box, note field: 64).
  Only exception: small field buttons in list rows, `compactHeight` (20 = 28 − 2×4, a Chip's).
  `ControlHeightTests` guards it; measure snapshots with `scripts/measure-fields.swift`.
- **Metrics come from Foundations.** No literal paddings or radii in components except
  through `Spacing`, `Radius`, `InspectorMetrics`, `FieldMetrics`. Add a named constant before
  adding a number.
- **Every component is accessible**: a label for VoiceOver (custom pickers use
  `accessibilityRepresentation` with a native `Picker`), `.help` on icon-only buttons, and no
  feature reachable only by hover, double-click or a modifier key.
- **iOS keeps building.** `validate.sh` builds for the iOS simulator with warnings as errors.
  Mac-only idioms go through `Platform/`, with the iOS equivalent next to them.

## API conventions

- Every titled component: `init(_ title: LocalizedStringKey, …)` plus
  `@_disfavoredOverload init<S: StringProtocol>(_ title: S, …)` for runtime strings. Built-in
  strings and enum titles are `LocalizedStringResource`.
- Argument order: title, `subtitle:` (second line), `detail:` (quiet trailing figure),
  `systemImage:`, `tint: Color? = nil` (nil follows the environment's `.tint`; exception:
  `Chip(tint:)` and `InspectorStatusRow(tint:)` are a state's color, nil is neutral), state,
  options, closures, builders.
- Every control has a required title (its VoiceOver name); only containers (`FieldRow`,
  `InspectorSection`) take optional titles. Fields take a binding plus an optional `onCommit`
  (and `onEditingChanged` where a change spans a gesture): write the binding, call `onCommit` once
  per change, only when it changed. `step:` defaults to the format's smallest shown change.
- State: `isOn:` and `selection:` are bindings only. Completion is `isDone: Bool`.
- Closures: the primary tap is `action:`; events are `on<Event>` (`onCommit`, `onChange`,
  `onCancel`, `onBack`, `onReset`, `onSubmit`, `onDecrement`).
- Builders: `content`, `trailing` (a row's accessories), `accessory` (a header's one control),
  `actions`, `footer`, `thumbnail`.
- Indicators that carry meaning (status dots, rings, gauges) take an optional label for
  VoiceOver and `.help`; color is never the only signal.

## Decisions (one answer to what the apps did differently)

Inspector column (the design reference is Figma UI3's properties panel; `figma-reference`):
- Host: `Form { … }.formStyle(.inspector)`: full-width dividers; no boxes, no label column.
- Grid: every control sits in `FieldRow`: two equal columns; 8 pt gaps; insets 16/8. Automatic
  (`UsesAccessoryColumnKey`): a section or `FieldGrid` where any row has an `accessory:` (even a
  conditional one) keeps the one-icon accessory column on every row, columns aligned (Figma's
  Position); where none has, rows run to the header's last icon's edge (Figma's Constraints);
  sliders always do. Fields: 28 pt, radius 6, faint fill (`.fill.quaternary` in light), no
  border, 1 pt accent border on focus; prefixes scrub numbers. One size everywhere, no density.
- Tiles that belong together (split field, action group): 2 pt apart, inner corners square.
- Section rhythm: 10 pt above the header, 14 pt from header to first row, 8 pt between rows,
  18 pt below the last row. Section header: `heading` title; trailing bare icon buttons,
  right-aligned so the last is in the rows' accessory column: reset (only while not default,
  first so nothing moves when it shows), `accessory:`, quiet "+" (`onAdd:`), the bare eye last
  (primary on, secondary `eye.slash` off). Off keeps rows, disabled. No switches.
  `onAdd:` with empty content is an addable section: grey title, "+", no body, 48 pt tall.
- Prefer a prefix (letter or glyph) inside the field to any word label. Only a control with no
  meaningful glyph takes words: a caption-sized secondary line 4 pt above the row
  (`FieldRow("…")`, `LabeledContent`, `InspectorPicker`). Options are leading checkboxes
  (`InspectorToggle`).
- Facts (`InspectorValueRow`/`List`): name secondary in column one, value primary in two,
  selectable, tabular digits; one line, middle-truncated, whole in help.
- Values never clip: at rest a number drops its unit, then truncates; a dropdown drops its prefix
  glyph, then truncates. Pixel lengths show no unit (say it in `.help`). Editable text uses
  `fieldTextPlacement` (RTL). One compact number width: `FieldMetrics.compactFieldWidth`.
- Options: field checkboxes. A disclosure's chevron takes the prefix slot. Field buttons carry a glyph.
- Sliders (`SliderField`, Figma's): optional glyph, an 18 pt capsule track (field fill, hairline
  edge) up to a 64 pt `NumberField`, an 18 pt white thumb inside it (soft grey in dark), no fill,
  a detent dot (zero if bipolar, or `detent:`); reset in the context menu; one commit per
  gesture; the title shows only without a glyph.
- Actions: `actions:` below the rows as field buttons on the grid; at most one prominent;
  destructive ones `role: .destructive`, in a last untitled section.
- Explanatory text goes in `footer:` only when it changes a decision (the `label` style, as toggle
  details and messages). Status and warnings are `InspectorMessage` rows.
- Pages: `inspectorPageBar` (a full-width icon segmented control). A selection without pages
  shows `inspectorHeaderBar` (name, back). Nothing to show: `InspectorEmptyState`, top-aligned
  under the bar, in inspectors and sidebars alike; `ContentUnavailableView` only in content panes.
- Glyph choices that fit a row (corner styles, directions): `IconSegmentedControl`
  (`systemImage:` or drawn `glyph:` `KitGlyph`s); there is no tile picker.
- `FigureRow` shares the columns equally: halves for two figures, thirds for three.

Cross-app rules (Filmatte, Screencap, SuperRoutine build inspectors only from this grammar):
- Same page bar, header bar, empty state, section header, switch, footer placement and paddings.
- A choice from a list is a `DropdownField` (aspect ratio included, its shape as the prefix);
  `GalleryButton` only when the choices are pictures shown in a popover.
- Numbers with a letter or glyph are `NumberField`s side by side, not one slider per axis.
- A blend mode and an opacity share a row; X/Y, W/H, L/R, T/B pairs share a row.
- A list that can gain items (effects, fills, goals) is an addable section, not an empty state.
- No app-specific paddings, colors or row styles; add to the kit instead.

Sidebar column and the other columns:
- A system `List(.sidebar)`, only in the leading column: single-line rows and their selection
  are `SidebarMetrics.rowHeight` (the field's 28; kit rows do it, an app's row adds
  `.sidebarRowHeight()`; in a section, a 28 pt pitch); rows are `Label`s with a tinted symbol; their figures (percent, count, timecode, date) are the row's `.badge` (two-line `MetaRow`: on line two). `SidebarSectionHeader` is only for inside
  it: its count and quiet "+" end at the badge edge. Titles take width before trailing
  accessories; a cut title shows whole in help (`helpWhenTruncated`, on every kit row title). Every other column (Today, Analyze, an
  inspector's list of elements) is `Form { InspectorSection … }.formStyle(.inspector)`, lists
  in it `InspectorItemRow`s: no grouped Forms, no cards, no second sidebar list.
- An item's hue appears once per row, on its own mark (checkbox, symbol, bar, strip). Row facts
  in a sidebar list use the badge style (secondary, the list's); inspector facts are body,
  primary; kind and suggestion glyphs secondary. A status dot only while off track, the same
  items in every column: sidebar rows are dot + percent, inspector rows bar + percent (+ a state
  `Chip`). Headline figures (`FigureRow`, a ring's centre) are headings.
- One tag: `Chip` (20 pt, radius 4, caption, glyph), on the field's resting fill; tint = state.
- One checkbox for items: a circle tinted with the item's color; done, its check is a deep shade
  of that hue on every hue (never white on some). `CheckRow` is one line, nothing
  between checkbox and title. `InlineAddField` is an addable line: "+" on the checkbox column, a
  field only on hover or focus. Buttons in rows: `.buttonStyle(.field).controlSize(.small)`.
  Boxes (item row wash, add field) end on the row edge, content a field's padding inside.
- One ring: `ProgressRing` (caption centre below 48 pt, heading from 48, kept 4 pt off the
  stroke). Day marks: tint; partial one step below (paler in light, deeper in dark, never
  brighter than done); track; a small track dot on a day off, so every row reads as a week.
  One habit mark, every column: `FieldRow` title | `HeatStrip` + tally in column two, the tally
  on the field edge with goals' percents (accessory column free); cells never narrower than
  tall, only whole weeks; too narrow, smaller squares, never pills. `MonthGrid`: field-sized tiles, `onWash` selection, one
  neutral dot per busy day, done days as a secondary number, only the month's weeks.

## Commits & Releases

- Commit and push only when asked. Messages: `<Added|Changed|Removed|Improved|Fixed>: <One
  user-facing sentence.>` Apps pin a tagged version; breaking a public API needs a minor bump and
  a note in the commit body.
