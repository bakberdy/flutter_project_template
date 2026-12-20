# Workspace Structure

```text
workspace/
├── apps/
│   ├── client_app/
│   └── widgetbook/
├── config/
│   ├── brand/
│   ├── env/
│   └── design/
├── modules/
│   ├── core/
│   ├── design_system/
│   ├── shared/
│   └── client_*/
├── packages/
│   ├── project_lints/
│   └── client_test_support/
├── tool/
└── test/
```

## apps/

Runnable applications: composition, entry points, environment configuration,
dependency injection setup, and feature integration.

The folders under `lib/` of `client_app` are named by purpose. A folder exists
only if the app has code for it:

- `app/`: the root widget, which creates and connects what the whole app needs;
  `app/localization/` holds the app's languages and access to its own texts.
- `di/`: dependency registration.
- `l10n/`, `gen/`: the app's ARB files and generated code.
- `src/router/`: the root router, its guards and the app's own paths.
- `src/session/`: which root screens a session state shows, and what happens
  when a session starts or ends.
- `src/shell/`: the screens and navigation around the module screens, for
  example the tabs.
- `src/links/`: handling of incoming links.

Do not add a `common/` or a `features/` folder to an app: code that needs only
one module plus `shared` belongs in that module. Code stays in the app only if
it must know several modules or controls the whole app; a module gets what it
lacks from the app as primitives or callbacks (`signedIn`, `userId`).

In `client_app` each area with startup or cleanup has a scope: a widget that
creates, starts and disposes its own objects. `app.dart` only lists the router,
the scopes and `MaterialApp.router`. Objects that outlive a widget are
registered in dependency injection.

Tests mirror `lib/`.

`apps/widgetbook` (package `design_system_widgetbook`) is the Widgetbook
catalogue of the design system, a web app with phone and iPad frames. It depends on
`design_system` only and has no localization. Each component registers its use
case there; a test fails when a public component is missing from the
catalogue.

## config/

Configuration of the apps, kept outside the packages.

- `config/brand/`: who the app is. `brand.development.json` and
  `brand.production.json` hold the hand-edited brand values (flat `BRAND_*`
  keys). `BrandConfig` reads them as compile-time defines, as `Env` does. Native
  files cannot read defines, so `make config`
  (`tool/generation/apply_config.dart`) writes every native file that holds a
  brand value; they are generated and never edited by hand. The launcher icon
  and splash configs and the `images/` of `config/brand/client/<flavor>/` are
  hand-edited. Committed, holds no secrets.
- `config/env/<app>/`: where a build points. `config.example.json` is tracked;
  `config.<flavor>.json` is gitignored and may hold keys. Passed with
  `--dart-define-from-file=../../config/env/<app>/config.<flavor>.json` from the
  app folder, next to the brand file. Every run, build and test passes both; a
  run without the brand file sees empty `BrandConfig` values. The two files must
  not share a key name, which `apply_config.dart` checks.
- `config/design/`: the Figma colour export (`Light.tokens.json`,
  `Dark.tokens.json`) and the font files.

`config/brand/` is also a small Dart package named `brand` and is listed in the
root `pubspec.yaml` workspace. It is readable from `shared`, the feature modules
and the apps, and not from `core` or `design_system` (the `brand` group in
`architecture.yaml`, enforced by the `invalid_module_dependency` lint and by
`test/tool/validation/brand_scope_test.dart`).

## modules/

Reusable application modules: `core`, `design_system`, `shared` and the feature
modules. Icons live in `design_system`: SVG files under `assets/icons/ds/`,
rendered with `DsIcon(DsIcons.x)`; Material `Icons` are not used.

## packages/

Technical packages that are independent of the product domain: the analyzer
lints (`project_lints`, resolved on its own and not part of the workspace) and
the test support (`client_test_support`, a dev dependency of the client app and
modules only).

## tool/ and test/

`tool/` holds the scripts that check, generate and test the repository, `test/`
the tests of those scripts (see `tool/README.md`).
