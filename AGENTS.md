# Repository Guidelines

## Project Structure & Module Organization

This is a Dart workspace. Executable targets live in
`apps/client_app`, `apps/admin_app`, and `apps/widgetbook`; reusable packages
live under `modules/`. `apps/widgetbook` (package `design_system_widgetbook`) is the
web-only catalogue of the design system: every story that adds or changes a
component registers its use case there.

- `core`: infrastructure and foundational technical abstractions only.
- `design_system`: themes, tokens, assets, and reusable visual components only.
- `shared`: reusable presentation and integration code combining core and UI.
- `admin_*` / `client_*`: self-contained business feature packages.
- `apps/*`: bootstrap, root DI/navigation, providers, localization, and theme.
- `config/`: every app config, outside the packages. `config/brand/` holds the
  brand identity (per-flavor app name, bundle id, icons, splash) and is also a
  small Dart package, `brand`, listed in the root `pubspec.yaml` workspace: the
  one accepted exception to "packages live in `modules/` and `packages/`".
  `config/env/<app>/` holds the build config passed with
  `--dart-define-from-file` (`config.example.json` is tracked,
  `config.<flavor>.json` is gitignored). `config/design/` holds the Figma
  color export (`Light`/`Dark.tokens.json`) and the font files (`fonts/`).
  The brand values are two hand-edited files,
  `config/brand/brand.<flavor>.json` (flat `BRAND_*` keys), read in Dart as
  `BrandConfig` (compile-time defines, like `Env`). Native files that hold a
  brand value are generated from them by `make config`
  (`tool/generation/apply_config.dart`): `app_identity.xcconfig`, the iOS
  permission texts, the deep-link hosts, the admin web files, the palette
  values `ds_palette.g.dart` (from the Figma export) and the copies of the
  fonts in `design_system/assets/fonts/`. Never edit those by hand: edit the
  source (a brand file, the export, a font file in `config/design/fonts/`) and
  run `make config`.

Dependency direction is `app -> features -> shared -> core/design_system`;
features may also use `core` and `design_system`. `brand` (`config/brand`) may
be used by `shared`, the features and the apps, never by `core` or
`design_system` (the `brand` group in `architecture.yaml`; anything those two
need from the brand is passed in as a parameter). Keep `core` and
`design_system` independent, and never make foundational packages depend on an
app or feature. Do not add feature-to-feature dependencies without an existing
approved public contract; import another package only through its public barrel,
never its `src/` tree.

Feature packages own their routes, DI, assets, localization, data, domain,
presentation, and tests. Preserve the existing
`lib/src/features/<feature>/{data,domain,presentation}` structure. Add capability
folders only when they contain real code. Keep one responsibility per file,
avoid empty wrappers, and expose a minimal public API. Assets, ARB files, and
tests stay with their owning package.

### UI folder layout

Base components live in `modules/design_system/lib/src/` and product
components in `modules/shared/lib/src/features/<feature>/presentation/widgets/`,
split by platform first, then by category (base) or kept flat per feature
(product). `shared` is laid out like a feature module:
`lib/src/features/<feature>/{data,domain,presentation}` (only folders with real
code), plus `lib/src/common/` for code used by several features. Features in
`shared` never import each other; a contract two features need moves to
`common` (checked by the `common_feature_import` / `cross_feature_import`
lints). Route contracts live in `presentation/navigation/`, trackers, gates and
hooks in `domain/contracts/`:

- `design_system/lib/src/foundation/<category>/`: tokens, theme, icons,
  the illustration contract and recolouring widget, and extensions. The design
  system holds no illustration, animation or art file (see Illustrations).
- `design_system/lib/src/{common,mobile,desktop}/<category>/` and
  `shared/lib/src/features/<feature>/presentation/widgets/{common,mobile,desktop}/`:
  `common` holds
  adaptive components (both platforms, or a switch at the breakpoint),
  `mobile` and `desktop` hold platform-only components. The Figma name or
  platform frame (`Mobile/…`, `Desktop/…`, `Product/Mobile/…`) decides the
  platform; otherwise the behaviour does.
- `internal/` folders sit next to the components that own them. Internals
  used across categories or platforms go to `common/<category>/internal/`
  (base) or `shared/lib/src/common/presentation/widgets/internal/` (product).
- Import rule: `common` may import `mobile` and `desktop`; `mobile` and
  `desktop` never import each other (checked by
  `test/tool/validation/ui_platform_imports_test.dart`).
- Barrels: `design_system.dart` exports foundation + common, `shared.dart`
  exports the non-UI code + every feature's `widgets/common`; each package adds `ui_mobile.dart`
  and `ui_desktop.dart` for its platform folders. The overall barrel never
  exports mobile or desktop, and no barrel re-exports another; import the
  platform barrel only where a platform component is used. The
  `design_system` barrels are generated by `index_generator`
  (`dart run index_generator` in the package); the `shared` ones are
  written by hand.
- Illustrations: the design system draws a scene but never owns one.
  `DsStateView`, `DsAnswerPage`, `DsIllustration`,
  `DsAuthHeroArt`, `DsCoverArt` and `DsImageViewer` take a
  `DsIllustrationArt` (asset bundle key plus the role map of the SVG) as a
  parameter; `DsRecoloredSvg` repaints the SVG in the current theme. A scene
  lives in the module that shows it: one shown by a single feature module goes
  in that module's `assets/<module>/illustrations/` with an enum implementing
  `DsIllustrationArt` (`AccountStatusIllustration` in `client_profile`,
  `AppUpdateIllustration` in `client_auth`); one shown by two or more modules
  goes in `modules/shared/assets/` (the generic set `StatusIllustration`, the
  auth hero art and the default cover art). The role maps (`IllustrationColors`,
  `AuthHeroColors`, `CoverArtColors`) hold the colours baked into the SVG
  files, stay hand-written and sit next to the files they describe in
  `shared/lib/src/common/presentation/illustrations/`. Asset paths come from
  the module's flutter_gen `Assets` class, never from a string literal. A
  feature that needs a new scene adds the SVG and its enum to its own module
  and reuses `IllustrationColors`.
- Tests and the Widgetbook tree (`Base` / `Product`, then platform) mirror
  this layout; `apps/widgetbook/lib/src/catalogue_tree.dart` places every
  component. Non-UI code in `shared` (entities, models, utils, mixins,
  navigation, localization, extensions, widgets) stays outside `ui/`.

## Task Scope & Context Discipline

Treat the domain, module, feature, file, behavior, or command named in the
prompt as the primary scope. Work as deeply as needed within that scope, starting
from the named source and following only the direct dependencies, contracts, and
validation paths required to complete the request.

- Keep working context task-relevant. Retain only the facts, decisions, and
  evidence needed for the current request; do not analyze unrelated modules,
  features, history, or architecture.
- Use [`docs/README.md`](docs/README.md) as the documentation index when the
  requested domain needs additional context. Read only the guide relevant to
  the prompt, then inspect the source needed to apply it; do not load every
  document preemptively.
- Expand the scope only when a required dependency, shared contract, root
  configuration, or blocking failure makes it necessary. State why the
  expansion is required.
- Do not fix, refactor, validate, or report incidental issues outside the
  requested scope unless they block completion. Preserve unrelated existing
  changes.
- Reuse source inspection, search results, decisions, and validation output
  already gathered during the task. Do not repeat reads, searches, commands, or
  completed work unless relevant state changed or the earlier result was
  incomplete.
- Validate proportionally: check changed files, affected packages, and relevant
  tests first. Run workspace-wide checks only when requested or when a shared or
  root-level change can affect the whole workspace.
- If an unrelated problem is discovered, mention it briefly only when it affects
  the requested outcome; do not turn it into a separate investigation without
  being asked.

## Build, Test, and Development Commands

- `flutter pub get`: resolve the workspace from the repository root.
- `make client-dev` / `make admin-dev`: run an app with development config
  (`config/env/<app>/config.development.json` and
  `config/brand/brand.development.json`).
- `make widgetbook`: run the design system catalogue in Chrome.
- `make config`: write the native files that hold a brand value from the
  brand files (idempotent). Run it after editing a brand file or
  `GOOGLE_IOS_CLIENT_ID` and commit the result. Run and build targets warn
  when it is stale; CI fails on it (`apply_config.dart --check`).
- `make check`: run every validator (config freshness, ARB completeness and
  banned words, hardcoded UI strings, design tokens, brand words in report
  mode). Release builds and deploys run it first.
- Every run, build and test passes the brand values, next to the env file:
  `--dart-define-from-file=config/brand/brand.<flavor>.json` (a relative path
  from the folder the command runs in). Without it `BrandConfig` is empty.
  Per-package tests:
  `flutter test modules/<package> --dart-define-from-file=config/brand/brand.production.json`.
  `./tool/scripts/run_all_tests.sh` and `tool/validation/run_changed_tests.dart`
  pass it themselves (`BRAND_FILE` / `--brand-file` pick another file, such as
  the dummy brand `test/fixtures/brand/brand.ci.json`). Fastlane and the CI
  workflows pass each brand key as its own `--dart-define`, read from the
  committed brand file.
- `dart analyze`: run workspace static analysis.
- `dart format .`: format Dart sources using the standard formatter.
- `./tool/scripts/run_all_tests.sh`: run every app and module test suite.
- `flutter test modules/core --dart-define-from-file=config/brand/brand.production.json`:
  test one package; replace the path as needed.
- `dart run tool/validation/check_hardcoded_ui_strings.dart`: reject
  user-facing literals.
- `dart run tool/validation/check_arb_completeness.dart`: reject a missing
  en/ru/kk ARB file or key and the words banned by project rule 4 in any
  message. `make check` runs it with the other validators.
- `dart run tool/validation/check_design_tokens.dart`: reject colour
  literals and theme lookups outside the design system tokens and theme.
- `dart run tool/validation/check_brand.dart [--details] [--brand-file <path>]`:
  fails when a brand word (derived from `config/brand/brand.production.json`)
  appears in any tracked file outside `config/`, and when an allow-list entry
  matches nothing. `make check` and the Repository Checks workflow run it.
  Rule: no brand word outside `config/`, in code, strings, ARB messages,
  comments, file names, native files, workflows or docs. Take the value from
  `BrandConfig` and put it into `config/brand/`; add an entry to
  `config/brand/allow_list.json` (with a reason, as narrow as possible) only
  for a name that exists outside this repository (the backend contract and
  its generated clients, a real repository or deployment name).
  With `--built <dir>` it scans a build output instead (see the dummy-brand
  job in `tool/README.md`).
- `cd <package> && dart run build_runner build --delete-conflicting-outputs`:
  regenerate package code, then run `dart format` on the regenerated files
  (the injectable output is not in the formatter's style, and CI checks
  `dart format --set-exit-if-changed .`).
- `cd <package> && flutter gen-l10n`: regenerate package-local localization.
- when after analyzing you faced error with max width 80 and error is about text to show then try to fix it using parametrized localization

## Coding Style & Naming Conventions

Follow `flutter_lints` and standard Dart formatting.
Use `snake_case.dart` filenames, `UpperCamelCase` types, and `lowerCamelCase`
members. Do not hand-edit `*.g.dart`, `*.freezed.dart`, or other generated files.
Keep user-facing text in the owning package's ARB files and access it through
`context.l10n`; do not create handwritten localization message classes.
When building UI, read theme-dependent values only through the public
`BuildContext` extensions of `design_system`: `context.dsColors`
(`ColorScheme`), `context.dsBrand` (`brand`, `onBrand`),
`context.dsText` (`TextTheme`), `context.dsTextEmphasized` (the 15
emphasized styles), `context.dsElevations` (shadow lists `level0`–`level5`
and `focusIndicator`), and `context.dsAssets`. Theme-independent
values come from static classes such as `DsSpacing.spacing16`,
`DsShape.medium` / `DsShape.radiusMedium` / `DsShape.shapeMedium`,
`DsSize.buttonMedium`, `DsState.hover`, `DsMotion.durationMedium` /
`DsMotion.easingStandard`, and `DsFocus.width`. Apps build their theme
only with `DsTheme.light()` and `DsTheme.dark()`. Outside
`modules/design_system/lib/src/foundation/{tokens,theme}` do not write `Color(0x…)`,
`Colors.*`, `Theme.of(context)`, `ColorScheme.fromSeed`, or literal visual
values; a role that is missing is added to Figma and to the tokens first.
The palette values are never edited as hex: change the colors by replacing
`config/design/Light.tokens.json` and `Dark.tokens.json` (the Figma export)
and running `make config`; `DsPalette` (the class) is hand-written.
`dart run tool/validation/check_design_tokens.dart` (from the workspace;
`--root <package>` or `--dependencies-of <package>` narrows it) scans the
`lib/` of every workspace package, outside comments, for: `Color(` with a
literal argument (hex or decimal) and `Color.from…(` (allowed only in
`modules/design_system/lib/src/foundation/tokens/`), `Colors.` (only in its
`src/foundation/tokens/` and `src/foundation/theme/`), `Theme.of(` and
`Theme.maybeOf(` (only in its `src/foundation/theme/` and
`src/foundation/extensions/build_context_ds_x.dart`),
`Icons.` (anywhere), `fromSeed` and the retired names `DesignSpacingTokens`,
`DesignRadiusTokens`, `designColors`, `designTextTheme` (nowhere). It skips
`lib/gen/` (assets, fonts, gen-l10n output) and `*.g.dart`, `*.gr.dart`,
`*.gen.dart`, `*.freezed.dart`, `*.config.dart`, `*.mocks.dart`. A
deliberate exception carries `// design-tokens: allow` and a reason, on the
line or on a comment line just above it. Other literal values are a review
rule, not checked by the tool. `Icons.` (Material icons) is rejected everywhere.
Icons come only from the design system: `DsIcon(DsIcons.arrowBack)`,
one `DsIcons` value per Figma `Shared/Icon/*` component. The glyph takes
its color and size from the parent `IconTheme` (or the `color` / `size`
arguments; default size `DsSize.icon`). Do not use Material `Icons.*`, an
icon font, or another icon set; a missing icon is added to Figma first, then
exported as SVG to `modules/design_system/assets/icons/ds/` and declared
in `DsIcons`.
Accessibility (NFR-06): an icon that is the only content of a control, or
that carries meaning no text next to it says (a status, a warning), gets a
`semanticLabel`; a decorative icon, or one next to a text that already says
the same, gets none and stays out of semantics (the default). Icon-only
actions use `DsIconButton`, whose `semanticLabel` is required. Every
label comes from ARB through `context.l10n`, never a literal. An image
passes its description as `alt` (for event photos the shared photo
description, when present). Do not add a second tappable node for the same
action: a `GestureDetector` that only widens a target or dismisses the
keyboard sets `excludeFromSemantics: true`. Screen widget tests call
`expectAccessibilityGuidelines` from
`modules/design_system/test/support/accessibility_guidelines.dart` and
render at 200 % text on a 360 dp width without overflow.
Admin modules (`admin_*`): the generated `admin_api` client exports models
whose names can match a domain type (for example `LegalDocumentType` in
`admin_compliance`). When both are needed, import the client as
`import 'package:admin_api/admin_api.dart' as api;` and write
`api.LegalDocumentType`; do not rename the domain type or the generated model.
Never write methods or functions that return a widget (e.g.
`Widget _buildHeader()`); extract a widget class instead, `const` where
possible. Strict, no exceptions except `build`, builder callbacks
(`builder:`, `itemBuilder:`) and framework overrides.
Pull to refresh uses one widget everywhere: `DsRefreshIndicator` from
`design_system`. Do not use `RefreshIndicator` (adaptive or not),
`CupertinoSliverRefreshControl`, `CircularProgressIndicator` as a pull
spinner, or a custom one, so every screen shows the same spinner. A screen
whose header stays put while the page is pulled passes the header's height as
`edgeOffset`.
Dates and times are entered only with `DsDateField`, `DsDateRangeField`
and `DsTimeField` from `design_system`: text typed under a mask
(`ДД.ММ.ГГГГ` or `ДД.ММ`, `ЧЧ:ММ`) with the calendar or clock icon that opens
the picker. Do not add a field that only opens a picker, or the Material
pickers. `onChanged(null)` means the field holds no valid value, so a form
keeps null and does not submit the previous one.
Keep Blocs and Cubits focused on state coordination; never call
`Analytics.track` from them. Track business-operation success or failure in the
owning use case after the repository result, with event definitions under that
feature's `domain/analytics/` directory.
Use cases hold business logic only; never put data-layer logic in a use case.
No `try`/`catch`/`on`, exception mapping, `toFailure`, retries of a failed
call, caching, JSON or DTO handling, storage keys, or calls to Dio, platform
channels, plugins, or data sources. Every repository contract returns `Either`
(`FutureEither`, or a stream of `Either`) and never throws: its implementation
in `data/` catches and maps the exception. A business fallback for a failure
is written on the result (`fold`, `getOrElse`), not as a `catch`. Contracts
with no I/O that cannot fail (in-memory holders such as
`AccountRestrictionHolder`, getters and streams of current state) keep plain
return types; do not wrap them in `Either`. See
[`docs/agent-guidelines/failure-handling.md`](docs/agent-guidelines/failure-handling.md).

## Domain-Specific Guidelines

Read and follow the relevant document before changing code in these domains:

- When creating a business feature module, first read
  [`docs/architecture/feature-module-structure.md`](docs/architecture/feature-module-structure.md),
  then create it with
  `dart run tool/generation/create_feature_module.dart <module_name>`.
  Do not hand-scaffold a module that the generator supports.
- For workspace layout, package ownership, module placement, or structural
  changes, read
  [`docs/architecture/workspace_structure.md`](docs/architecture/workspace_structure.md).
  For business-module internals or dependencies, also read the feature-module
  guide and consult `architecture.yaml`.
- For failures, exceptions, backend errors, field validation, or
  failure-to-UI mapping, read
  [`docs/agent-guidelines/failure-handling.md`](docs/agent-guidelines/failure-handling.md).
- For logout, account deletion, opening sign-in, registration or the deletion
  notice, or navigation caused by user/session state changes, read
  [`docs/agent-guidelines/session-navigation.md`](docs/agent-guidelines/session-navigation.md).

## Navigation paths

Navigation is path-based, where a path makes sense.

- Pass only primitive arguments (`String`, `int`, `bool`) as path or query
  parameters. Never pass entities, blocs or other objects through a path.
- Never hardcode a path string in feature or app code. Every path comes from
  a const class.
- `modules/shared` holds one const path class per module. It lists only the
  pages that other modules navigate to.
- Navigation that stays inside one module uses a const path class in that
  module's `common`, not exported through its public barrel.
- List every path in these classes, even one nothing uses yet.
- The app router reads these constants for its `path:` values, so they are the
  only source of paths. Do not write a second copy of a path in the router.
- Cross-module navigation uses paths. The route-contract and registry
  mechanism no longer exists; do not reintroduce it.

## Testing Guidelines

Use `flutter_test` and `mocktail` for test doubles; do not create handwritten
fake or mock implementations. Name files `*_test.dart` and mirror source paths
where practical. Test changed blocs, repositories, models, routes, and widgets.
Before submission, run analysis, affected tests, generators, and the string
check.

Golden images are generated and compared on Linux only (the CI platform);
on other hosts golden checks pass without comparing and `--update-goldens`
is refused. To add or change goldens, run the `Update Goldens` workflow on
your branch: add the `update-goldens` label to the pull request (`gh pr edit
<pr> --add-label update-goldens`) or run `gh workflow run update-goldens.yml
--ref <branch>`; then download its `goldens` artifact (`gh run download <run-id> --name goldens
--dir .`) and commit the images.

## Commit & Pull Request Guidelines

Use Conventional Commit prefixes such as `feat:`, `fix:`, `refactor:`, `test:`,
or `docs:` with a concise imperative summary. Pull requests should explain
behavior and architecture changes, list verification, link issues, and include
screenshots for UI changes. Never commit secrets; derive local configuration
from each app's `config/env/<app>/config.example.json`.
