# Design system Widgetbook

Catalogue of the design system and of the product components of `shared`,
browsable in the light and the dark theme. It is a web app for a
developer, not product UI: English labels, no localization of its own. It
shows the token pages (palette, type scale, spacing, shape, elevation with the
focus indicator, icons) and a use case for every public component.

The package is named `design_system_widgetbook` because a package cannot carry
the name of its `widgetbook` dependency.

## Run

From the repository root:

```sh
make widgetbook
```

or from this directory:

```sh
flutter run -d chrome --dart-define-from-file=../../config/brand/brand.development.json
```

The catalogue is web only; there are no Android or iOS folders. Every use
case is drawn in the frame of a phone or a tablet (iPhone 17, iPhone SE,
Galaxy S25, Pixel 9, iPad, ...). Pick the device in the **Viewport** addon: the
size, the safe areas and the platform follow it, so the native date and time
pickers show the iOS wheels or the Material dialogs.

The theme switch (Light / Dark) is the **Theme** addon of the Widgetbook
panel. It renders the use case under `DsTheme.light()` or `DsTheme.dark()`.
Large text comes from the **Text scale** addon or the browser settings.

## Structure

- `lib/src/design_system_widgetbook.dart` - the `Widgetbook` root: theme addon
  and the directory tree, written by hand (no `widgetbook_generator`). The
  tree mirrors the code layout: `Base` → `Foundation` / `Common` / `Mobile` →
  category, and `Product` → `Mobile` → domain.
- `lib/src/catalogue_tree.dart` - `CatalogueTree` places every component.
  Each `CatalogueSection` (root, platform, category or domain) takes its
  `families` from the folder class that builds the components. Building the
  tree throws a `StateError` when two components of one platform share a
  name, a built component is in no section, or a section lists a component
  nobody builds. `CatalogueTree.route(component, useCase)` gives the route of
  a use case; `CatalogueTree.pageRoute(page)` gives the route of a foundation
  page.
- `lib/src/base/foundation/` - the token pages. `icons_page.dart` is built
  from `DsIcons.values`, so a new icon shows up without touching the page.
- `lib/src/base/{common,mobile}/<category>/` and
  `lib/src/product/mobile/<domain>/` - the folder classes (`*Folder`), one per
  catalogue folder, mirroring `design_system` and `shared`.
- `test/` mirrors `lib/`. `catalogue_coverage_test.dart` fails when a public
  widget of `design_system` or `shared` has neither a use case nor an entry
  with a reason in its exception list.

## Rules

- Depends on `design_system` and `shared` (plus `widgetbook`, `material_ui`;
  `flutter_svg` in tests, to inspect the rendered icons). Illustrations come
  from `shared`.
- Sample content (texts, names, numbers) is neutral English and belongs to the
  catalogue, never to an app.
- Icons are `DsIcon(DsIcons.x)`; no Material `Icons.*`.
- Read theme values through `context.ds*` and the static token classes; no
  hex, `Colors.`, `Theme.of(` or `fromSeed`. Check with
  `dart run tool/validation/check_design_tokens.dart --root apps/widgetbook`
  from the repository root (no `--root` scans the whole workspace).
- `widgetbook` imports `package:flutter/material.dart`, whose `ThemeData` is a
  different type from the `material_ui` one. Keep `Widgetbook(appBuilder:)`
  with a `material_ui` `MaterialApp` and the generic `ThemeAddon<ThemeData>`;
  `Widgetbook.material` and `MaterialThemeAddon` do not accept `DsTheme`.
- Every component story registers its use cases here: add one
  `WidgetbookComponent` to the folder class of its platform and category (or
  domain), and its name to that class's `families`.
- Tests build routes with `CatalogueTree.route`, never by hand.
