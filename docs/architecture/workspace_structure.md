# Workspace Structure

```text
workspace/
├── apps/
│   ├── client_app/
│   ├── admin_app/
│   └── widgetbook/
│
├── config/
│   ├── brand/
│   ├── env/
│   └── design/
│
├── modules/
│   ├── core/
│   ├── design_system/
│   ├── shared/
│   ├── client_auth/
│   ├── admin_auth/
│   └── ...
│
└── packages/
    ├── project_lints/
    ├── native_logger/
    ├── code_generators/
    └── ...
```

## apps/

Runnable applications.

Contains application composition, entry points, environment configuration, dependency injection setup, and feature integration.

The folders under `lib/` of `client_app` and `admin_app` are named by purpose and mean the same in both. A folder exists only if the app has code for it:

- `app/`: the root widget, which creates and connects what the whole app needs; `app/localization/` holds the app's languages, access to its own texts and the language sent to the backend.
- `di/`: dependency registration.
- `l10n/`, `gen/`: the app's ARB files and generated code.
- `src/router/`: the root router, its guards and the app's own paths.
- `src/session/`: which root screens a session state shows, and what happens when a session starts or ends.
- `src/shell/`: the screens and navigation around the module screens, for example the tabs or the sidebar.
- `src/links/`: handling of incoming links (client only).
- `src/desktop_gate/`: the page shown when the window is too narrow (admin only).

Do not add a `common/` or a `features/` folder to an app: code that needs only one module plus `shared` belongs in that module. Code stays in the app only if it must know several modules or controls the whole app; a module gets what it lacks from the app as primitives or callbacks (`signedIn`, `userId`).

In `client_app` each area with startup or cleanup has a scope: a widget that creates, starts and disposes its own objects (`SessionScope` in the app, `AppUpdateScope`, `MaintenanceScope`, `LocaleScope` and `AppThemeScope` in their modules). `app.dart` only lists the router, the scopes and `MaterialApp.router`; what must sit above the navigator is in `AppOverlays`. Objects that outlive a widget are in `di/session_module.dart`.

Tests mirror `lib/`. Tests that open module screens inside the admin shell are in `test/src/shell/sections/`.

`apps/widgetbook` (package `design_system_widgetbook`) is the web-only Widgetbook catalogue of the design system. It depends on `design_system` only, has no localization, and shows the palette, type scale, spacing, shape and elevation tokens and the icon set in the light and the dark theme; the size, state and motion tokens have no page yet. The spacing page is tested against the design system's own list (`DsSpacing.values`) and the Icons page is built from `DsIcons.values`; the other pages are hand-maintained lists. Each component story registers its use case in `apps/widgetbook/lib/src/design_system_widgetbook.dart`.

## config/

Configuration of the apps, kept outside the packages.

- `config/brand/`: who the app is. `brand.development.json` and `brand.production.json` hold the hand-edited brand values (flat `BRAND_*` keys: names, bundle id, organization, iOS team, logo paths, web URL, deep-link hosts). `BrandConfig` (`config/brand/lib/brand_config.dart`, hand-written) reads them as compile-time defines, as `Env` does. Native files cannot read defines, so `make config` (`tool/generation/apply_config.dart`) writes every native file that holds a brand value from the brand files: `config/brand/client/<flavor>/app_identity.xcconfig` (iOS, Gradle and Fastlane read it), the iOS permission texts (`Info.plist`, `InfoPlist.strings`), the deep-link hosts (Android manifest, iOS entitlements) and the admin web files. These are generated: never edit them by hand, edit the brand file and run `make config`. The launcher icon and splash configs and `images/` of `config/brand/client/<flavor>/` stay hand-edited. Committed, holds no secrets. A file with keys (Firebase, Google) is never committed.
- `config/env/<app>/`: where a build points. `config.example.json` is tracked; `config.development.json` and `config.production.json` are gitignored and hold keys. Passed with `--dart-define-from-file=../../config/env/<app>/config.<flavor>.json` from the app folder, next to the brand file (`--dart-define-from-file=../../config/brand/brand.<flavor>.json`). Every run, build and test passes both; a run without the brand file sees empty `BrandConfig` values. The two files must not share a key name (the later file wins), which `apply_config.dart` checks.
- `config/design/`: the Figma token exports (`Light.tokens.json`, `Dark.tokens.json`).

`config/brand/` is also a small Dart package named `brand` and is listed in the root `pubspec.yaml` workspace. This is the one exception to "packages live in `modules/` and `packages/`". It is readable from `shared`, the feature modules and the apps, and not from `core` or `design_system` (the `brand` group in `architecture.yaml`, enforced by the `invalid_module_dependency` lint and by `test/tool/validation/brand_scope_test.dart`). Its own tests need the brand file as a define (`flutter test config/brand --dart-define-from-file=config/brand/brand.production.json`).

## modules/

Business and platform modules.

Contains reusable application modules such as `core`, `design_system`, `shared`, and feature modules. Icons live in `design_system`: SVG exports of the Figma `Shared/Icon/*` components under `assets/icons/ds/`, rendered with `DsIcon(DsIcons.x)`; Material `Icons` are not used. Modules implement business logic and UI, and can be shared across multiple applications.

The module dependencies you can watch on 

## packages/

Technical libraries and developer tooling.

Contains reusable packages that are independent of the product domain, such as custom lints, code generators, plugins, utilities, and developer tools.