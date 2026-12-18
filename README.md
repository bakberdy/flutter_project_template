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

In `config.production.json` set `"FLAVOR": "production"`; the flavor decides
whether the production safety rule below applies. The sample data needs no API
address. Leave the other values of the example as they are until you connect a
backend.

## First start

Start an iOS simulator or an Android emulator, then:

```bash
make client-dev
```

With more than one device connected Flutter stops and asks for one: list them
with `fvm flutter devices` and run `make client-dev DEVICE=<id>`.

The app starts under the placeholder brand of `config/brand/brand.development.json`
with the tabs Home, Notifications and
Profile. Home is an empty start screen that says where to begin; sign in from
the Profile tab with a sample phone number and code (see "Sample data").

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
It checks the words of the new brand only. A case-insensitive search for the
old name (the placeholder brand) still finds `config/brand/README.md`, which documents the
placeholder brand; edit it or leave it. The tests read the palette from the
colour export, so a new palette needs no test changes, but a design-system
test holds the brand colour to 4.5:1 contrast on every surface: a colour that
fails it (a mid green on a light grey, for example) needs a darker shade. Golden images hold the
template palette: regenerate them with the `update-goldens` label.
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
2. Add `ExternalModule(<ModuleName>PackageModule)` to `@InjectableInit` and
   the module's `<moduleName>RemoteDataSources` list to `appRemoteDataSources`
   in `apps/client_app/lib/di/di.dart`, and run
   `fvm dart run build_runner build --delete-conflicting-outputs` in
   `apps/client_app`.
3. Add the module's localizations delegate to
   `apps/client_app/lib/app/localization/app_localization_config.dart`.
4. Add its screens to the router in `apps/client_app/lib/src/router/`, using
   paths from a const class in `shared` (see `AGENTS.md`, "Navigation paths").

## Sample data

Every remote data source has an in-memory sample, so the app runs with no
server. The samples form one small world: the account that signs in is the
profile account, its consents are the settings consents, and deleting the
account ends the session. The world is `SampleWorld` in `modules/core`; the
sample data sources of the auth, profile and preferences modules read and write
it, and the modules never import each other. The signed-in person is kept on the device with the session tokens, so after a
restart the app is signed in as the same person; signing out, or deleting the
account, forgets them. If the tokens outlive the person (the app data was
cleared), the session ends and the app starts signed out. Other sample state
(sessions, the data export request) starts over. The country of the phone field
comes from the device region and falls back to `DsCountry.fallback`.

| What | Value |
| --- | --- |
| Code for any phone number | `123456` |
| Any valid phone number (E.164) | signs in to a new or an existing account; a new number goes through registration |
| `+15550000100` | an active account |
| `+15550000101` | an active account; a new consent version must be accepted |
| `+15550000102` | an account suspended for seven days |
| `+15550000103` | a blocked account |
| `+15550000104` | refused: the account waits for its deletion |
| `+15550000105` | the code that is sent has already expired |
| `+15550000106` | the SMS cannot be delivered |
| `+15550000107` | owned by another account: verifying it offers to link |
| `--dart-define=SAMPLE_APP_STATE=requiredUpdate` | `normal` (default), `optionalUpdate`, `requiredUpdate`, `maintenanceSoon`, `maintenanceNow` |

[`modules/client_auth/README.md`](modules/client_auth/README.md) describes the
samples in detail.

### Production safety

A sample must never reach a release. At start the app asks the container for
every data source the modules list (`appRemoteDataSources` in
`apps/client_app/lib/di/di.dart`). A build with `FLAVOR` `production` that
finds one answering from a `SampleDataSource` throws
`SampleDataInProductionError`, whose message names the data sources and says
what to do. The one way around it is to set `"ALLOW_SAMPLE_DATA": true` in
`config.production.json` (a demo build). The release workflows never pass that
key, so a store build cannot start on sample data.

## Connect your backend

The template prescribes no backend: no API contract, no generated client and no
server path. Every remote data source is a Dart interface in the
`data/datasources/` folder of its feature, and the template registers one
in-memory implementation, marked `SampleDataSource`, for each. `core` knows
nothing of your server either: it asks the app for three things through
interfaces (see [`docs/connect-your-backend.md`](docs/connect-your-backend.md)):
`ApiErrorInterpreter` (what an error answer means), `SessionRefresher` (how a
token is renewed) and request headers (`ApiRequestHeadersProvider`). The
template supplies sample ones.

**The worked example** is one feature end to end: the app configuration (the
update gate and the maintenance notice) of the `client_auth` module.

- `modules/client_auth/lib/src/features/app_update/data/datasources/http_app_config_remote_data_source.dart`
  implements `AppConfigRemoteDataSource` over HTTP with the public client of
  `core`.
- `apps/client_app/lib/di/connect_backend_example.dart` registers it in place
  of the sample (`await useHttpAppConfig(sl)` in `configureDependencies`).
- `apps/client_app/test/di/connect_backend_example_test.dart` tests it against
  a stub server on the loopback address.

Copy that pattern for every other interface in `appRemoteDataSources`; domain
and presentation code do not change. `dart run tool/validation/check_leftovers.dart`
fails when the repository holds an OpenAPI file or a generated API client.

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
