# Design system Widgetbook

Catalogue of the design system, browsable in the light and the dark
theme. It shows five token groups today - palette, type scale, spacing, shape
and elevation (with the focus indicator) - and the icon set; the size, state
and motion tokens have no page. Component stories add their use cases one by one. A developer tool, not
product UI: web only, English labels, no localization.

The package is named `design_system_widgetbook` because a package cannot carry the
name of its `widgetbook` dependency.

## Run

From the repository root:

```sh
make widgetbook
```

or from this directory:

```sh
flutter run -d chrome --dart-define-from-file=../../config/brand/brand.development.json
flutter build web --dart-define-from-file=../../config/brand/brand.development.json
```

The theme switch (Light / Dark) is the **Theme** addon on the **Addons** tab
of the right panel. It renders the use case under `DsTheme.light()` or
`DsTheme.dark()`.

## Structure

- `lib/src/design_system_widgetbook.dart` - the `Widgetbook` root: theme addon and the
  directory tree, written by hand (no `widgetbook_generator`). The tree
  mirrors the code layout: `Base` → `Foundation` / `Common` / `Mobile` /
  `Desktop` → category, and `Product` → `Common` / `Mobile` / `Desktop` →
  domain.
- `lib/src/catalogue_tree.dart` - `CatalogueTree` places every component.
  Each `CatalogueSection` (root, platform, category or domain) takes its
  `families` from the folder class that builds the components; the tree
  picks the components of each root / platform by name. Building it throws a
  `StateError` when two components of one platform share a name, a built
  component is in no section, or a section lists a component nobody builds.
  `CatalogueTree.route(component, useCase)` gives a use case's route (narrow
  `platforms` for `Pagination` and `PhotoUpload`, which exist on Mobile and
  Desktop); `CatalogueTree.pageRoute(page)` gives a foundation page's.
- `lib/src/base/foundation/` - Palette, Type scale, Spacing, Shape, Elevation.
  Each page lists its tokens explicitly with their Figma names.
  `icons_page.dart` (Icons) is built from `DsIcons.values` instead: a new
  icon shows up without touching the page.
- `lib/src/base/{common,mobile,desktop}/<category>/` and
  `lib/src/product/{common,mobile,desktop}/<domain>/` - the folder classes
  (`*Folder`), one per catalogue folder, mirroring `design_system` and
  `shared`. `lib/src/product/common/` keeps the shared product classes
  (`ProductFolder`, `ProductEventsPlaces`, `ProductMessagingAccount`,
  `ProductFiltersPickers`), which expose one `families` list per domain.
- `test/` - widget tests against values typed by hand from the token mapping.
  Only the spacing page is compared with the design system's own list
  (`DsSpacing.values`), so only a new spacing fails a test by itself. The
  Icons page is itself built from `DsIcons.values`; its test checks one
  tile per value and that a glyph loads and paints from this package, not
  the icon list (that is the design system's own test). The other counts (51 / 30 / 10 / 6) compare a hand-typed page list with a
  hand-typed test list: a reminder to update the page with the token, not a
  guard.

## Rules

- Depends on `design_system` only (plus `widgetbook`, `material_ui`;
  `flutter_svg` in tests, to inspect the rendered icons).
- Icons are `DsIcon(DsIcons.x)`; no Material `Icons.*`.
- Read theme values through `context.ds*` and the static token
  classes; no hex, `Colors.`, `Theme.of(` or `fromSeed`. Check with
  `dart run tool/validation/check_design_tokens.dart --root apps/widgetbook`
  from the repository root (no `--root` scans the whole workspace).
- `widgetbook` imports `package:flutter/material.dart`, whose `ThemeData` is
  a different type from the `material_ui` one. Keep `Widgetbook(appBuilder:)`
  with a `material_ui` `MaterialApp` and the generic `ThemeAddon<ThemeData>`;
  `Widgetbook.material` and `MaterialThemeAddon` do not accept `DsTheme`.
- Every component story registers its use cases here: add one
  `WidgetbookComponent` to the folder class of its platform and category
  (or domain), and its name to that class's `families`.
- `test/` mirrors `lib/`; tests build routes with `CatalogueTree.route`,
  never by hand.
