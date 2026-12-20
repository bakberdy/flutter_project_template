# Repository Guidelines

This is a Flutter app template: a Dart workspace with one app, a design system
and its catalogue, shared code and feature modules. It ships no backend and no
sample data: the app starts once it registers its own implementation of every
remote data source. [`README.md`](README.md) is the path from a fresh clone to a
running app under its own brand; this file holds the rules for changing the
code. [`docs/README.md`](docs/README.md) indexes the guides.

## Project Structure & Module Organization

Executable targets live in `apps/client_app` and `apps/widgetbook`; reusable
packages live under `modules/` and `packages/`. `apps/widgetbook` (package
`design_system_widgetbook`) is the catalogue of the design system, a web app
that shows every use case in iPhone, Android phone and iPad frames: every change that adds or alters a component registers its use
case there.

- `core`: infrastructure and foundational technical abstractions only.
- `design_system`: themes, tokens, assets, and reusable visual components only.
  It is also a Flutter plugin for iOS: `ios/` holds the native code of the
  system date and time pickers (Pigeon contract in `pigeon/messages.dart`).
- `shared`: reusable presentation and integration code combining core and UI.
- `client_*`: self-contained business feature packages.
- `apps/*`: bootstrap, root DI/navigation, providers, localization, and theme.
- `packages/project_lints`: the analyzer lints behind `architecture.yaml`.
- `packages/client_test_support`: test-only fakes and widget-test helpers.
- `config/`: every app config, outside the packages (see "Configuration").
- `tool/`: scripts that check, generate and test the repository.

Dependency direction is `app -> features -> shared -> core/design_system`;
features may also use `core` and `design_system`. `brand` (`config/brand`) may
be used by `shared`, the features and the apps, never by `core` or
`design_system` (the `brand` group in `architecture.yaml`; anything those two
need from the brand is passed in as a parameter). Keep `core` and
`design_system` independent, and never make foundational packages depend on an
app or feature. Do not add module-to-module dependencies between feature
modules; import another package only through its public barrel, never its
`src/` tree. The lints `invalid_module_dependency`, `cross_feature_import` and
`common_feature_import` enforce this. Features inside one module may depend on
each other only as "Features inside a module" below allows.

Feature packages own their routes, DI, assets, localization, data, domain,
presentation, and tests. Preserve the
`lib/src/features/<feature>/{data,domain,presentation}` structure. Add
capability folders only when they contain real code. Keep one responsibility
per file, avoid empty wrappers, and expose a minimal public API. Assets, ARB
files, and tests stay with their owning package.

### Features inside a module

A feature module (`client_auth`, `client_profile`, ...) covers one business
area and can do many jobs. A feature inside it
(`lib/src/features/<feature>/`) does exactly one job.

- One job can be said in one sentence without "and": "sign in with a
  provider" is one feature, "sign in with a provider and edit the profile" is
  two.
- Variants of one job are a parameter of that feature, not separate features:
  `sign_in_with_provider` takes a `SignInProvider` enum (`apple`, `google`,
  ...). `sign_in_with_password` and `sign_in_with_otp` are separate features.
- A screen that combines several jobs is its own feature that depends on the
  features it combines (`sign_in` combines the three above).

Every feature is listed under its module in `architecture.yaml`, with the
features it may import. A feature that is not listed imports no other
feature, and the dependencies form a tree without loops:

```yaml
client_auth:
  path: modules/client_auth
  allow:
    groups: [core, ui, shared, brand]
  features:
    sign_in_with_provider: []
    sign_in_with_password: []
    sign_in_with_otp: []
    sign_in: [sign_in_with_provider, sign_in_with_password, sign_in_with_otp]
```

A feature that others depend on has one public file per layer, never one for
the whole feature (no `features/<feature>/<feature>.dart`):

- `domain/<feature>_domain.dart` exports the use cases other features call and
  the entities, enums and failures in their signatures.
- `presentation/<feature>_presentation.dart` exports self-contained widgets:
  each creates its own Bloc from DI, takes its inputs through the constructor,
  reports through callbacks with public types, and needs no provider above it.
- `data/` has no public file; nothing from it leaves the feature.

A layer file lists each export with `show` and never exports Blocs, events,
states, screens, repositories, data sources or models. Another feature imports
only these files, only along a declared dependency, and only from a matching
layer:

| Importing layer | May import from a declared dependency |
| --- | --- |
| `domain` | `domain/<feature>_domain.dart` |
| `presentation` | `domain/<feature>_domain.dart` and `presentation/<feature>_presentation.dart` |
| `data` | nothing |

Any deeper file of another feature is off limits. Navigation inside a module
keeps using the module's path class in `common/config/constants`.

### Configuration

- `config/brand/`: the brand of the app (names, bundle id, icons, splash). It
  is also a small Dart package, `brand`, listed in the root `pubspec.yaml`
  workspace: the one accepted exception to "packages live in `modules/` and
  `packages/`". `BrandConfig` reads `config/brand/brand.<flavor>.json` as
  compile-time defines, like `Env`.
- `config/env/<app>/`: where a build points. `config.example.json` is tracked,
  `config.<flavor>.json` is gitignored.
- `config/design/`: the Figma colour export (`Light`/`Dark.tokens.json`) and
  the font files (`fonts/`).

Native files that hold a brand value, the palette values `ds_palette.g.dart`
and the copies of the fonts in `design_system/assets/fonts/` are generated by
`make config` (`tool/generation/apply_config.dart`). Never edit them by hand:
edit the source (a brand file, the export, a font file) and run `make config`.
No brand word appears outside `config/`; see
[`config/brand/README.md`](config/brand/README.md).

### UI folder layout

Base components live in `modules/design_system/lib/src/` and product
components in `modules/shared/lib/src/features/<feature>/presentation/widgets/`,
split by folder first (`common`, `mobile`), then by category (base) or kept flat
per feature (product). `shared` is laid out like a feature module:
`lib/src/features/<feature>/{data,domain,presentation}` (only folders with real
code), plus `lib/src/common/` for code used by several features. Features in
`shared` never import each other; a contract two features need moves to
`common`. Route contracts live in `presentation/navigation/`, trackers, gates
and hooks in `domain/contracts/`:

- `design_system/lib/src/foundation/<category>/`: tokens, theme, icons, the
  illustration contract and recolouring widget, and extensions. It imports no
  component folder or barrel.
- `design_system/lib/src/{common,mobile}/<category>/` and
  `shared/lib/src/features/<feature>/presentation/widgets/{common,mobile}/`:
  `common` holds components that are shared, `mobile` the phone-only ones.
- `internal/` folders sit next to the components that own them. Internals used
  across categories go to `common/<category>/internal/` (base) or
  `shared/lib/src/common/presentation/widgets/internal/` (product).
- Barrels: `design_system.dart` exports foundation + common, `shared.dart`
  exports the non-UI code + every feature's `widgets/common`; each package adds
  `ui_mobile.dart` for its `mobile` folder. The overall barrel never exports
  `mobile`, and no barrel re-exports another; import `ui_mobile.dart` only
  where a mobile component is used. The `design_system` barrels are generated
  by `index_generator` (`dart run index_generator` in the package); the
  `shared` ones are written by hand.
  `test/tool/validation/ui_platform_imports_test.dart` checks these rules.
- Illustrations: the design system draws a scene but never owns one. Its
  components take a `DsIllustrationArt` (asset bundle key plus the role map of
  the SVG) as a parameter; `DsRecoloredSvg` repaints the SVG in the current
  theme. A scene lives in the module that shows it: one shown by a single
  feature module goes in that module's `assets/<module>/illustrations/` with an
  enum implementing `DsIllustrationArt`; one shown by two or more modules goes
  in `modules/shared/assets/`. The role maps hold the colours baked into the
  SVG files, stay hand-written and sit next to the files they describe. Asset
  paths come from the module's flutter_gen `Assets` class, never from a string
  literal.
- Tests and the catalogue tree mirror this layout;
  `apps/widgetbook/lib/src/catalogue_tree.dart` places every component.

## Task Scope & Context Discipline

Treat the domain, module, feature, file, behavior, or command named in the
prompt as the primary scope. Work as deeply as needed within that scope,
starting from the named source and following only the direct dependencies,
contracts, and validation paths required to complete the request.

- Keep working context task-relevant. Do not analyze unrelated modules,
  features, history, or architecture.
- Use [`docs/README.md`](docs/README.md) as the documentation index. Read only
  the guide relevant to the prompt; do not load every document preemptively.
- Expand the scope only when a required dependency, shared contract, root
  configuration, or blocking failure makes it necessary, and say why.
- Do not fix, refactor, validate, or report incidental issues outside the
  requested scope unless they block completion. Preserve unrelated changes.
- Do not repeat reads, searches, commands, or completed work unless the state
  changed or the earlier result was incomplete.

### Parallel sessions

Several people or agent sessions may work at once, so no session edits the
main checkout.

- Before the first edit, create a worktree from a fresh `origin/main`:
  `git fetch && git worktree add ../<repo>-worktrees/<task> -b <branch> origin/main`.
  The main checkout only moves with `git pull --ff-only`.
- Commit and push from the worktree and open the pull request from its branch.
  After the merge, remove the worktree (`git worktree remove <path>`) and the
  local branch.
- Never stash, reset or switch branches in another session's worktree, or in a
  checkout with uncommitted changes.
- Two sessions never edit the same files; a change that must reach outside the
  task's paths is the smallest one that keeps the workspace compiling, and the
  pull request names it.

### Verification follows the diff

Find the change set with `git diff --name-only origin/main...HEAD` plus
uncommitted files, and check only what those files can affect.

- While working, after each edit: formatter and analyzer for the files you
  touched, and the tests next to the changed code.
- Before the pull request: `dart analyze`, `make check`, and the tests of the
  changed packages. `dart run tool/validation/run_changed_tests.dart --base
  origin/main` runs them, plus the packages with golden images that depend on a
  changed one, the catalogue when `design_system` or `shared` changed, and the
  root tests when `tool/`, `test/` or the base of the module generator changed.
- Widen to `./tool/scripts/run_all_tests.sh` plus `dart test test/tool` only
  when the diff touches shared ground (`modules/core`, `modules/shared`,
  `modules/design_system`, `config/brand`, dependencies, root configuration,
  test fixtures), and say in the pull request why.
- Never rerun a passing check on unchanged files. The pull request lists
  exactly which checks ran and on which scope.

## Build, Test, and Development Commands

- `flutter pub get`: resolve the workspace from the repository root.
- `make client-dev`: run the app with the development config
  (`config/env/client/config.development.json` and
  `config/brand/brand.development.json`).
- `make widgetbook`: run the design system catalogue in Chrome.
- `make config`: write the generated files from the brand files, the colour
  export and the font files (idempotent). Run it after editing any of them and
  commit the result. Run and build targets warn when it is stale; CI fails on
  it (`apply_config.dart --check`).
- `make check`: run every validator: config freshness, ARB completeness,
  hardcoded UI strings, design tokens and brand words. Release builds and
  deploys run it first.
- Every run, build and test passes the brand values next to the env file:
  `--dart-define-from-file=config/brand/brand.<flavor>.json` (a path relative to
  the folder the command runs in). Without it `BrandConfig` is empty.
  `./tool/scripts/run_all_tests.sh` and `tool/validation/run_changed_tests.dart`
  pass it themselves (`BRAND_FILE` / `--brand-file` pick another file). Fastlane
  and the CI workflows pass each brand key as its own `--dart-define`.
- `dart analyze`: workspace static analysis, including the architecture lints.
- `dart format .`: format Dart sources.
- `flutter test modules/<package> --dart-define-from-file=config/brand/brand.production.json`:
  test one package.
- `dart test test/tool`: test the repository tools.
- `dart run tool/validation/check_hardcoded_ui_strings.dart`: reject
  user-facing literals.
- `dart run tool/validation/check_arb_completeness.dart`: reject a missing
  en/ru/kk ARB file or key.
- `dart run tool/validation/check_design_tokens.dart`: reject colour literals
  and theme lookups outside the design system tokens and theme.
- `dart run tool/validation/check_brand.dart [--details]`: reject a brand word
  outside `config/`. Take the value from `BrandConfig` and put it into
  `config/brand/`.
- `dart run tool/validation/check_leftovers.dart`: reject an API description or
  a generated API client; the template prescribes no backend.
- `dart run tool/generation/create_feature_module.dart <module_name>`: create a
  feature module.
- `cd <package> && dart run build_runner build --delete-conflicting-outputs`:
  regenerate package code, then run `dart format` on the regenerated files (CI
  checks `dart format --set-exit-if-changed .`).
- `cd <package> && flutter gen-l10n`: regenerate package-local localization.
- When analysis reports a line wider than 80 characters in text shown to the
  user, fix it with a parameterized localization message.

## Coding Style & Naming Conventions

Follow `very_good_analysis` and standard Dart formatting. Use `snake_case.dart`
filenames, `UpperCamelCase` types, and `lowerCamelCase` members. Do not
hand-edit `*.g.dart`, `*.freezed.dart`, or other generated files; change the
source and run the generator. Keep user-facing text in the owning package's ARB
files (ru, kk and en) and access it through `context.l10n`; do not create
handwritten localization message classes. The `class_name_matches_file_name`
and `avoid_force_unwrap` lints apply to every package.

When building UI, read theme-dependent values only through the public
`BuildContext` extensions of `design_system`: `context.dsColors`
(`ColorScheme`), `context.dsBrand` (`brand`, `onBrand`), `context.dsText`
(`TextTheme`), `context.dsTextEmphasized`, `context.dsElevations` and
`context.dsAssets`. Theme-independent values come from static classes such as
`DsSpacing`, `DsShape`, `DsSize`, `DsState`, `DsMotion` and `DsFocus`. Apps
build their theme only with `DsTheme.light()` and `DsTheme.dark()`. Outside
`modules/design_system/lib/src/foundation/{tokens,theme}` do not write
`Color(0x…)`, `Colors.*`, `Theme.of(context)`, `ColorScheme.fromSeed`, or
literal visual values; a role that is missing is added to the tokens first. The
palette values are never edited as hex: replace `config/design/Light.tokens.json`
and `Dark.tokens.json` (the Figma export) and run `make config`.

`dart run tool/validation/check_design_tokens.dart` (`--root <package>` or
`--dependencies-of <package>` narrows it) scans the `lib/` of every workspace
package, outside comments, for `Color(` with a literal argument and
`Color.from…(` (allowed only in `foundation/tokens/`), `Colors.` (only in
`foundation/tokens/` and `foundation/theme/`), `Theme.of(` and `Theme.maybeOf(`
(only in `foundation/theme/` and
`foundation/extensions/build_context_ds_x.dart`), `Icons.` (anywhere) and
`fromSeed` (nowhere). It skips `lib/gen/` and generated files. A deliberate
exception carries `// design-tokens: allow` and a reason.

Icons come only from the design system: `DsIcon(DsIcons.arrowBack)`, one
`DsIcons` value per icon. The glyph takes its colour and size from the parent
`IconTheme` (or the `color` / `size` arguments). A missing icon is added as an
SVG to `modules/design_system/assets/icons/ds/` and declared in `DsIcons`.

Accessibility: an icon that is the only content of a control, or that carries
meaning no text next to it says, gets a `semanticLabel`; a decorative icon gets
none. Icon-only actions use `DsIconButton`, whose `semanticLabel` is required.
Every label comes from ARB through `context.l10n`. An image passes its
description as `alt`. Do not add a second tappable node for the same action: a
`GestureDetector` that only widens a target or dismisses the keyboard sets
`excludeFromSemantics: true`. Screen widget tests call
`expectAccessibilityGuidelines` from
`modules/design_system/test/support/accessibility_guidelines.dart` and render at
200 % text on a 360 dp width without overflow.

Never write methods or functions that return a widget (e.g.
`Widget _buildHeader()`); extract a widget class instead, `const` where
possible. Strict, no exceptions except `build`, builder callbacks (`builder:`,
`itemBuilder:`) and framework overrides.

Pull to refresh uses one widget everywhere: `DsRefreshIndicator`. Dates and
times are entered only with `DsDateField`, `DsDateRangeField` and
`DsTimeField`; `onChanged(null)` means the field holds no valid value, so a
form keeps null and does not submit the previous one. Their pickers, and
`DsDatePicker.show`, `DsTimePicker.show` and `DsDateRangePicker.show`, open
the iOS system picker for dates and times by default (`DsPickerStyle.native`:
`UIDatePicker` in a sheet) and the design system picker on Android; the date
range picker is the design system one on both. Pass
`DsPickerStyle.designSystem` only where an iOS screen needs the design system
date or time picker.

The fields of one form go in a `DsFormScope` whose `onSubmit` does what the
form's main button does: the keyboard then shows Next on each field and
Done on the last, and Done submits. Leave `textInputAction` unset on fields
in a scope. Give each field the `keyboardType` and `autofillHints` of its
value (name, e-mail, phone, new or current password). `DsOtpInput` always
uses Done, and Done on a full code submits it. After a submit that comes back with
field errors, call `focusFirstError()` on the scope (through a
`GlobalKey<DsFormScopeState>`, after the frame that shows the errors), so the
keyboard opens on the first wrong field and a screen reader reads its error.
Feedback for a changed choice goes through `DsHaptics`; the selection
controls of the design system already call it.

### Mobile and tablet only, no web components

The apps target iOS, Android with Google services (`gms`) and Android without
Google services (`nogms`), on phones and tablets (iPhone, iPad, Android phones
and tablets) in portrait and landscape. On Android, `gms`/`nogms` is a second
build setting next to the environment (development, production), and the
`nogms` build contains no Google services code. Do not build web or desktop
components in Flutter, even when the Figma file shows them:

- Do not add a `web/`, `windows/`, `macos/` or `linux/` platform folder, and
  do not import `dart:html`, `dart:js_interop` or `package:web`.
- Do not branch on `kIsWeb` or on desktop platforms in feature or UI code.
- Do not build hover-only behaviour: no `MouseRegion`, `onHover` or tooltip
  that appears only on hover, and no layout that depends on a pointer.
  Skip the Figma `Interaction=Hovered` variants. Keep the default hover
  styling Flutter applies for free, but add none of your own.
- Do not build web-style components: no data tables with sortable column
  headers, no sidebars or menu bars, no right-click menus, and no breakpoints
  for desktop widths. A screen is laid out for a phone from 360 dp wide and
  adapts to tablet widths and to landscape.
- `Interaction=Focused` and `Pressed` stay: focus serves keyboard and
  switch-access users on mobile, and pressed is the touch feedback.

### Architecture of a feature

- The use case is the main business-logic component. Orchestration lives in use
  cases: calling several repositories, sequencing calls, combining or
  transforming their results, and business rules and validation.
- Presentation state is always a `Bloc<Event, State>`, never a `Cubit`, with
  the Bloc, its events and its state in separate files.
- A Bloc holds the whole state of its screen and nothing else: the screen's
  `StateStatus` (initial, loading, success, error), the `FieldState<T>` of each
  input, the data a use case returned, and one `ButtonStatus` per button on the
  screen. A handler receives an event, sets loading on the screen or on the
  pressed button, calls one use case, and emits the result.
- A Bloc holds no business logic: no `if` or `switch` on business data
  (branching on a result's success or failure, or on a status, is allowed), no
  repository (it depends on use cases only), no `Analytics.track`, and never
  more than one call in a handler. All business logic lives in use cases:
  validation, whether a button is enabled, the next step of a flow, filtering,
  sorting, computed values, defaults and fallbacks, calls to several
  repositories, and analytics tracking.
- `ButtonStatus` (`enabled`, `disabled`, `loading`, in `core`) is the state of
  one button. A loading button cannot be pressed. When its action fails, the
  button goes back to `enabled` and the failure goes into the screen's
  `StateStatus.error`. Whether a button is enabled is decided by a use case;
  the Bloc only stores it. The screen maps it onto the design system button:
  `loading: status.isLoading`, `onPressed: status.isEnabled ? ... : null`.
- A widget only renders the state: it derives nothing from it and keeps no
  `setState` copy of anything the Bloc owns.
- Track business-operation success or failure in the owning use case after the
  repository result, with event definitions under that feature's
  `domain/analytics/` directory.
- A use case holds business logic only, never data-layer logic: no
  `try`/`catch`/`on`, exception mapping, `toFailure`, retries, caching, JSON or
  DTO handling, storage keys, or calls to Dio, platform channels, plugins, or
  data sources (`no_try_in_use_cases`). Every repository contract returns
  `Either` (`FutureEither`, or a stream of `Either`) and never throws
  (`either_contracts`): its implementation in `data/` catches and maps the
  exception. A business fallback for a failure is written on the result
  (`fold`, `getOrElse`), not as a `catch`. Contracts with no I/O that cannot
  fail (in-memory holders such as `AccountRestrictionHolder`, getters and
  streams of current state) keep plain return types. See
  [`docs/agent-guidelines/failure-handling.md`](docs/agent-guidelines/failure-handling.md).
- A remote data source is a Dart interface in `data/datasources/` that speaks in
  the models of its module. No module ships an implementation of it: the app
  registers its own. A module lists its interfaces in
  `<module>_data_sources.dart` (and ignores them in its `@InjectableInit`);
  the app gathers the lists in `appRemoteDataSources` and refuses to start
  while one is not registered (`ensureRemoteDataSourcesRegistered`). Samples
  that answer from memory belong to tests only: they live in
  `packages/client_test_support` and share one world through `SampleWorld`
  there, never in `lib/` of a module or app. `core` has no
  server knowledge: error answers, token refresh and request headers come
  through interfaces the app supplies
  ([`docs/connect-your-backend.md`](docs/connect-your-backend.md)). No OpenAPI
  file, generated API client or server path belongs in the repository
  (`check_leftovers.dart`).

## Domain-Specific Guidelines

Read and follow the relevant document before changing code in these domains:

- When creating a business feature module, first read
  [`docs/architecture/feature-module-structure.md`](docs/architecture/feature-module-structure.md),
  then create it with
  `dart run tool/generation/create_feature_module.dart <module_name>`. Do not
  hand-scaffold a module that the generator supports.
- For workspace layout, package ownership, module placement, or structural
  changes, read
  [`docs/architecture/workspace_structure.md`](docs/architecture/workspace_structure.md),
  and consult `architecture.yaml`.
- For failures, exceptions, backend errors, field validation, or
  failure-to-UI mapping, read
  [`docs/agent-guidelines/failure-handling.md`](docs/agent-guidelines/failure-handling.md).
- For logout, account deletion, opening sign-in or registration, or navigation
  caused by user or session state changes, read
  [`docs/agent-guidelines/session-navigation.md`](docs/agent-guidelines/session-navigation.md).
- For releases and store delivery, read
  [`.github/docs/releases.md`](.github/docs/releases.md).

## Navigation paths

Navigation is path-based, where a path makes sense.

- Pass only primitive arguments (`String`, `int`, `bool`) as path or query
  parameters. Never pass entities, blocs or other objects through a path.
- Never hardcode a path string in feature or app code. Every path comes from a
  const class.
- `modules/shared` holds one const path class per module. It lists only the
  pages that other modules navigate to.
- Navigation that stays inside one module uses a const path class in that
  module's `common`, not exported through its public barrel.
- List every path in these classes, even one nothing uses yet.
- The app router reads these constants for its `path:` values, so they are the
  only source of paths. Do not write a second copy of a path in the router.
- Cross-module navigation uses paths, not route objects.

## Testing Guidelines

Use `flutter_test` and `mocktail` for test doubles; do not create handwritten
fake or mock implementations outside `packages/client_test_support`. Name
files `*_test.dart` and mirror source paths where practical. Test changed
blocs, repositories, models, routes, and widgets. Before submission, run
analysis, affected tests, generators, and the string check.

Golden images are generated and compared on Linux only (the CI platform); on
other hosts golden checks pass without comparing and `--update-goldens` is
refused. To add or change goldens, run the `Update Goldens` workflow on your
branch: add the `update-goldens` label to the pull request (`gh pr edit <pr>
--add-label update-goldens`) or run `gh workflow run update-goldens.yml --ref
<branch>` (the manual start works once the workflow file is on the default
branch); then download its `goldens` artifact (`gh run download <run-id> --name
goldens --dir .`), look at the old and the new images, and commit them.

## Commit & Pull Request Guidelines

Never mention AI, an AI tool or model by name, or that something was
generated by one, anywhere in the repository or around it: code, comments,
tests, docs, commit messages (no `Co-Authored-By` trailers for a tool),
branch names, pull request titles and descriptions, and review comments.
Write as the project, not as a tool. This is not about code generators:
markers such as `GENERATED CODE - DO NOT MODIFY` in `*.g.dart` files stay.

Use Conventional Commit prefixes such as `feat:`, `fix:`, `refactor:`, `test:`,
or `docs:` with a concise imperative summary. Pull requests explain behavior and
architecture changes, list the checks that ran and what was not verified, link
issues, and include screenshots for UI changes. Never commit secrets; derive
local configuration from each app's `config/env/<app>/config.example.json`.
