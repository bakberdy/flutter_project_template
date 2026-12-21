# Repository tools

Repository automation is split by responsibility:

- `scripts/` contains Bash scripts that only orchestrate commands sequentially.
- `validation/` contains Dart validation tools.
- `generation/` contains Dart tools that create or transform repository files.

Use `snake_case` for both shell and Dart filenames. Every tool has a test in
`test/tool/`; run them with `dart test test/tool` from the repository root.

## Run the tests

- `scripts/run_all_tests.sh` runs every package's tests with the production
  brand file (`BRAND_FILE=<path>` picks another one).
- `validation/run_changed_tests.dart --base <git-revision>` runs only the tests
  a change can affect: the changed packages; every package with golden images
  that depends, directly or through other packages, on a changed one; the
  Widgetbook tests when `design_system` or `shared` changed; and the root tests
  (`test/`) when `tool/`, `test/`, `architecture.yaml`, `analysis_options.yaml`,
  the `Makefile`, the root `pubspec.yaml`, `config/brand`, `modules/core`,
  `modules/design_system`, `modules/shared` or `packages/project_lints`
  changed. `--brand-file <path>` picks another brand file. Pull Request
  Validation uses it, so a normal change tests a few packages.

## Generate

`generation/apply_config.dart` (`make config`) writes every generated file that
holds a brand value or a design value, and nothing else:

- `config/brand/client/<flavor>/app_identity.xcconfig` per flavor (app name,
  bundle id and the iOS-only keys; the reversed Google client id comes from
  `GOOGLE_IOS_CLIENT_ID` of `config/env/client/config.<flavor>.json`, and a
  missing env file gives a placeholder under the brand organization);
- the iOS permission texts (`Info.plist`, `InfoPlist.strings` in en, ru, kk);
- the deep-link hosts (Android manifest, iOS entitlements);
- the design-system palette values (`ds_palette.g.dart`, from the `Schemes`
  group of `config/design/Light.tokens.json` and `Dark.tokens.json`; the
  palette class itself is hand-written);
- the font copies in `modules/design_system/assets/fonts/`, from
  `config/design/fonts/` (a package cannot bundle fonts from outside its
  folder; a missing or extra copy is stale).

It is idempotent: a second run changes nothing, and a PNG counts as current when
its pixels match. `--check` writes nothing, lists the stale files and exits 1;
CI runs it and the run and build targets of the `Makefile` warn on it. It fails
when a brand key and an `Env` key share a name, when the brand files hold
different keys, when a native file lost the line it patches, and on a missing,
renamed or extra palette variable, an unknown token group or an unreadable
colour. Its parts live in `generation/src/`. The generated files are never
edited by hand.

`generation/create_feature_module.dart <module_name> [--feature <name>]`
creates `modules/<module_name>`: the canonical structure, a data source
interface (listed for the app, with no implementation in the module), a
repository that returns `Either`, a use case and tests. It adds the module to the
workspace and to `architecture.yaml`, with its first feature in the module's
`features` map, then runs `pub get`, `gen-l10n`,
`build_runner`, the formatter and the analyzer (`--no-codegen` skips them). A
test makes a module on a copy of the workspace packages and runs the formatter,
the analyzer with the architecture lints, the validators and the module's own
tests on it.

## Validate

`make check` runs `apply_config.dart --check` and the validators below, except `check_leftovers.dart`, which you run directly.

- `validation/check_arb_completeness.dart` fails when a package with an
  `l10n.yaml` lacks an en, ru or kk ARB file, or when ru or kk lacks a key of
  the English template or has an extra one.
- `validation/check_hardcoded_ui_strings.dart` rejects user-facing string
  literals in UI code.
- `validation/check_design_tokens.dart` rejects colour literals and theme
  lookups outside the design system tokens and theme. It scans the `lib/` of
  every workspace package, outside comments (`--root <package>` or
  `--dependencies-of <package>` narrows it), for `Color(` with a literal
  argument and `Color.from…(` (allowed only in `foundation/tokens/`),
  `Colors.` (only in `foundation/tokens/` and `foundation/theme/`),
  `Theme.of(` and `Theme.maybeOf(` (only in `foundation/theme/` and
  `foundation/extensions/build_context_ds_x.dart`), `Icons.` (anywhere) and
  `fromSeed` (nowhere). It skips `lib/gen/` and generated files, and a line
  marked `// design-tokens: allow` with a reason.
- `validation/check_leftovers.dart` fails when a tracked file is an API
  description or a generated API client: an OpenAPI or Swagger file or folder,
  a `swagger_parser` file or dependency, or a Dart file generated from a
  description.
- `validation/check_brand.dart` finds every brand word in the tracked files
  outside `config/` and `test/fixtures/brand/`, described next.

### Vocabulary and Bloc providers

Two validators check the vocabulary rules of `AGENTS.md`. The code on `main`
still breaks them, so they only report: they print what they find and exit 0.
`--strict` makes them exit 1. They are not part of `make check` and not run
in CI yet; the work package that clears the last finding adds the two
`--strict` lines to the `check` target of the `Makefile`.

- `validation/check_vocabulary.dart [--strict] [--root <path>]` reports a
  folder named `contracts`, `coordinators`, `gateways`, `storage`, `readers`
  or `services` under the `lib/` of an app or a module, and a class whose name
  ends in `Coordinator`, `Contract`, `Holder`, `Service`, `Store`, `Gate`,
  `Hook`, `Hooks`, `Tracker`, `Registry`, `Reader`, `Writer`, `Resolver` or
  `Gateway`. It skips generated files, `modules/core` and
  `modules/design_system`, whose internals are out of scope, and three names
  that only sound like a removed concept (`AppVersionGate`,
  `SupportedLocaleResolver`, `ClientRootRouteResolver`).
- `validation/check_bloc_providers.dart [--strict] [--root <path>]` reports a
  `BlocProvider(create: ...)` outside a screen, a widget under
  `presentation/{screens,widgets}`, a tab route (a file with `_tab` in its
  name) or a scope (`*_scope.dart`, or the app), and a scope that provides a
  Bloc other than `NavigationBloc`, `UserBloc`, `SessionBloc`, `ThemeBloc`,
  `LocaleBloc`, `MaintenanceBloc` and `AppUpdateBloc`. `BlocProvider.value` is
  always allowed. It reads the source text, so it lists candidates.

Two more checks are off and stay off until the code complies:

- the analyzer lint `no_same_kind_dependency` (see
  [`packages/project_lints/README.md`](../packages/project_lints/README.md));
- the test "every feature of shared declares no dependency" in
  `test/tool/validation/architecture_features_test.dart`, skipped until
  `_enforceSharedFeatureIndependence` is set to true (or run it with
  `ENFORCE_SHARED_FEATURE_INDEPENDENCE=1`).

### Brand words

The words are derived from `config/brand/brand.production.json`
(`--brand-file <path>` picks another file, such as the dummy brand): the
distinctive parts of the app names, the organization, the bundle id and the
hosts, lower-case. Generic parts (`app`, `www`, `mobile`, `com`, ...) never
become words. Matching is case-insensitive and finds a word inside identifiers,
file and folder names, strings, comments, ARB messages and `@description`
metadata, native files, workflows, docs and tests.

The check fails (exit 1) on any brand word and on any allow-list entry that
matches nothing. It prints counts by category and by package, the first 25
findings (`--details` lists all) and how to fix them: take the value from
`BrandConfig` and put it into `config/brand/`, or, only for a name that exists
outside this repository, add an allow-list entry with a reason. Files that
`apply_config.dart` writes hold brand values by design: the check asks the
generator for its output list and ignores the brand values on a line of those
files, but still reports any other brand word there. Generated Dart code is its
own category: names disappear when the generator runs again after a rename.
Binary files and lock files are skipped.

The allow-list `config/brand/allow_list.json` is empty and stays empty unless
something outside this repository holds a brand word, such as a real repository
or deployment name. It has two kinds of entry, each with a required `reason`:
`strings` (an exact string, optionally only in one exact file `path`) and
`paths` (one exact file; no pattern, no folder). A string entry blanks that
string out of the line, so any other brand word on the same line is still
reported. Add an entry only for a name an outside system depends on, as narrow
as possible.

### Dummy brand

The Pull Request Validation job "Dummy Brand"
(`.github/workflows/dummy-brand-check.yml`) proves that the brand lives in
`config/` only. In a clean checkout it copies `test/fixtures/brand/config/brand/`
over `config/brand/` (both flavors, neutral logos), runs
`make DART=dart config client-identity`, runs `check_brand` with the real
brand's words over the sources, builds the client Android release APK, and then
runs `check_brand --built <dir> [--ignore <suffix>] [--expect <text>]` over the
unpacked APK. `--built` reads every file as ASCII and UTF-16 text runs (binary
files included), applies the allow-list strings and fails on any other hit.
`--build-root <dir>` blanks the checkout path, which compiled code embeds, out
of the text. `--expect` fails unless the dummy name is in the output.
`--forbid-images <dir>` fails when an image (1 KB or larger) of the build is
byte for byte identical to an image of the real brand (the job saves them from
`HEAD` before the dummy brand is applied). The APK is a release build, so the
compiled Dart code is scanned; it needs no secrets because Gradle signs with
the debug key when there is no `key.properties`. The job runs only when the
scope job sees a change in `config/`, `tool/`, `test/fixtures/brand/`, the
`Makefile`, `pubspec.*`, `.github/`, `apps/`, `modules/shared/` or an `android/`
or `ios/` folder; the gate accepts the skip only then.

To run the steps locally, copy the fixture over `config/brand/`, run
`make config client-identity`, build, and restore with
`git checkout config apps && git clean -fd apps config`.
