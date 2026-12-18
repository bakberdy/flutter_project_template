# Flutter app template

A Flutter workspace for a mobile app that you ship under your own brand. It has
a design system with a catalogue, sign-in, settings, notifications and a
profile, strict architecture rules that the analyzer enforces, and pull
request and store delivery workflows. It runs on built-in sample data, so you
need no server to start.

The app ships with a placeholder brand. Everything that names the app lives in
`config/`; you change only that folder to make the app yours.

## Requirements

- [fvm](https://fvm.app) (Flutter Version Management). The Flutter version is
  pinned in `.fvmrc`.
- `make` and Git.
- iOS: macOS with Xcode. Dependencies come through Swift Package Manager only;
  CocoaPods is not used.
- Android: the Android SDK with an emulator or a device (Android Studio).
- Releases only: Ruby with Bundler (Fastlane).

## Set up

From the repository root:

```bash
fvm install
fvm flutter pub get
fvm dart pub get --directory packages/project_lints
```

The second command resolves the lints package, which sits outside the
workspace on purpose. Then create your build configuration. The files are
ignored by Git and may hold keys; the example is tracked:

```bash
cp config/env/client/config.example.json config/env/client/config.development.json
cp config/env/client/config.example.json config/env/client/config.production.json
```

The sample data needs no API address. Leave the values of the example as they
are until you connect a backend.

## First start

Start an iOS simulator or an Android emulator, then:

```bash
make client-dev
```

The app starts under the placeholder brand of `config/brand/brand.development.json`
with the tabs Home, Notifications and
Profile, filled with sample data. The sample data sources answer from memory; the
sign-in module's README gives the sample phone code.

`make client-prod` runs the production flavor, `make widgetbook` runs the
catalogue of the design system, and `make help` lists every command.

## Use another brand

Everything a new app changes is in `config/`. In order:

1. Edit `config/brand/brand.development.json` and `brand.production.json`: the
   app names, the organization, the bundle id, the iOS team id, the logo paths
   and the deep-link hosts.
2. Replace the images in `config/brand/client/<flavor>/images/` (`icon.png`,
   `icon_foreground.png`, `icon_monochrome.png`, 1024 px) and the colours in
   the `flutter_launcher_icons.yaml` and `flutter_native_splash.yaml` beside
   them.
3. Replace `config/design/Light.tokens.json` and `Dark.tokens.json` with the
   colour export of your design, and the font files in `config/design/fonts/`
   if your design uses another font.
4. Write the native files and the palette from them, then the icons and splash
   screens, and check that no word of the old brand is left:

   ```bash
   make config
   make client-identity
   make check
   ```

5. Put your API address and keys into `config/env/client/config.<flavor>.json`.
6. If your font family differs, change the `fonts:` block of
   `modules/design_system/pubspec.yaml` and the type scale in the design system.
7. Illustrations live next to the module that shows them; replace the SVG files
   and their colour role maps there.

`make check` fails when a brand word appears anywhere outside `config/`.
[`config/brand/README.md`](config/brand/README.md) describes every key, the
generated files and how to add a flavor. Signing keys and store accounts are
CI secrets, not files in the repository.

## Add a feature module

```bash
dart run tool/generation/create_feature_module.dart client_orders
```

The generator creates `modules/client_orders` with the canonical structure, a
data source interface with an in-memory sample implementation, a repository
that returns `Either`, a use case and tests; registers the module in the
workspace and in `architecture.yaml`; and runs the code generators. The module
passes format, analysis, the validators and its own tests without a change.
[`docs/architecture/feature-module-structure.md`](docs/architecture/feature-module-structure.md)
describes the structure and its rules.

Add the module to the app:

1. List the package under `dependencies` in `apps/client_app/pubspec.yaml`.
2. Add `ExternalModule(<ModuleName>PackageModule)` to `@InjectableInit` in
   `apps/client_app/lib/di/di.dart`, and run
   `fvm dart run build_runner build --delete-conflicting-outputs` in
   `apps/client_app`.
3. Add the module's localizations delegate to
   `apps/client_app/lib/app/localization/app_localization_config.dart`.
4. Add its screens to the router in `apps/client_app/lib/src/router/`, using
   paths from a const class in `shared` (see `AGENTS.md`, "Navigation paths").

## Connect your backend

The template prescribes no backend: no API contract, no generated client and no
server path. Every remote data source is a Dart interface in the
`data/datasources/` folder of its feature, and the template registers one
in-memory implementation, marked `SampleDataSource`, for each.

To connect a server, write your own implementation of the interface and register
it in dependency injection in place of the sample one. Domain and presentation
code do not change. A production build refuses to start while a data source
marked `SampleDataSource` is registered, so sample data never reaches a release
by accident. `dart run tool/validation/check_leftovers.dart` fails when the repository
holds an OpenAPI file or a generated API client.

<!-- The worked example for one feature is added here. -->

## Tests

Tests of a package get the brand through a define:

```bash
fvm flutter test modules/shared --dart-define-from-file=config/brand/brand.production.json
```

| Command | Runs |
| --- | --- |
| `fvm dart analyze` | the analyzer and the architecture lints |
| `make check` | the validators (config, translations, UI strings, design tokens, brand words) |
| `fvm dart test test/tool` | the tests of the repository tools |
| `dart run tool/validation/run_changed_tests.dart --base origin/main` | the tests of the packages your change can affect |
| `./tool/scripts/run_all_tests.sh` | every package; use it when shared code changed |

Golden images are compared on Linux only. Add the label `update-goldens` to a
pull request to generate them in CI, and commit the result (see `AGENTS.md`).

## Release

Releases are tag driven: a tag `client-production-v1.2.3` on the default branch
builds the Android bundle and the iOS archive and uploads them to Google Play
and TestFlight. The version in the tag must match `apps/client_app/pubspec.yaml`.
Signing keys, store accounts and build values are GitHub secrets, listed in
one table in [`.github/docs/secrets.md`](.github/docs/secrets.md). The step by
step setup is in [`.github/docs/releases.md`](.github/docs/releases.md),
[`android.md`](.github/docs/android.md) and [`ios.md`](.github/docs/ios.md).

## Repository layout

| Folder | Holds |
| --- | --- |
| `apps/client_app` | the app: entry point, dependency injection, router |
| `apps/widgetbook` | the catalogue of the design system |
| `modules/core`, `design_system`, `shared` | infrastructure, visual components, shared presentation |
| `modules/client_*` | feature modules |
| `config/` | brand, build configuration, colour export, fonts |
| `packages/` | analyzer lints and test support |
| `tool/`, `test/` | generators, validators and their tests |
| `docs/` | architecture and working guides |

Working rules for people and agents, including the rules the lints enforce,
are in [`AGENTS.md`](AGENTS.md).
