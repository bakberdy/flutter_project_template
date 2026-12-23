# Repository Guidelines

This is a Flutter app template: a Dart workspace with one app, a design system
and its catalogue, shared code and feature modules. It ships no backend and no
sample data: the app starts once it registers its own implementation of every
remote data source. [`README.md`](README.md) is the path from a fresh clone to
a running app under its own brand; [`docs/README.md`](docs/README.md) indexes
the guides.

This file is the source of truth for the rules. The other documents explain
and give examples and add no rule of their own, except the domain guides
listed in "Read before you change", which hold the detailed rules of their
domain. When a document disagrees with this file, this file wins.

## Security comes first

Security is a main part of this project, and every change keeps it. Never
introduce a vulnerability: not for a deadline, a simpler solution, a test or a
temporary workaround. When security conflicts with convenience, speed or
another rule of this file, security wins. If a task cannot be done safely, stop
and say why instead of shipping the unsafe version.

- **Secrets:** nothing secret is in the repository or in the app. Everything
  compiled into it, `--dart-define` values included, can be read by anyone who
  has it, so a key that must stay secret belongs on the server.
- **Storage:** tokens and personal data are saved only through `SecureStorage`,
  never through `LocalStorage`, a plain file or a cache. A log-out deletes them.
- **Logs and analytics:** never tokens, passwords, codes or personal data. A
  request whose body or answer holds any sets
  `ApiConstants.sensitiveRequestExtra`.
- **Network:** HTTPS only, plain HTTP only to a local development server. Never
  turn off or weaken certificate checks.
- **Sign-in:** only through Keycloak in the system browser with PKCE, as
  [`docs/keycloak.md`](docs/keycloak.md) describes. Never collect a password in
  the app or write a sign-in of our own.
- **Access:** the server decides what a person may do. A hidden button or a
  route guard helps the user and protects nothing.
- **Input from outside:** deep links, push messages, server answers and files
  are untrusted. Check them before use, open only links with an expected
  scheme, and never let a link or a push perform an action without the person
  confirming it.
- **Platform:** ask only for the permissions a feature needs. Never export an
  Android component without a need, and never ship a debuggable release,
  development entry point or test account.
- **Cryptography:** use the platform or a well-known library, and
  `Random.secure()` for anything that must not be guessed. Never invent an
  algorithm.
- **Dependencies:** add a package only when it is needed, maintained and has no
  known vulnerability. `pubspec.lock` stays committed.
- **Checks:** never disable, skip or add an exception to a security check to
  make it pass. Fix the cause; an exception for a false alarm carries its
  reason.

Before a change is finished, read its diff once as an attacker would. A change
to sign-in, storage, network, links or permissions has tests for the refused
cases too. A vulnerability found on the way, also outside the scope of the
task, is always reported to the owner; never publish its details in an open
issue or pull request before it is fixed.

The basis is [OWASP MASVS](https://mas.owasp.org/MASVS/).

## Before you start

### Scope

Treat the domain, module, feature, file, behaviour or command named in the
prompt as the primary scope. Work as deeply as needed within it, starting from
the named source and following only the direct dependencies, contracts and
validation paths the request needs.

- Keep working context task-relevant. Do not analyse unrelated modules,
  features, history or architecture.
- Read only the guide relevant to the prompt; do not load every document
  preemptively.
- Expand the scope only when a required dependency, shared contract, root
  configuration or blocking failure makes it necessary, and say why.
- Do not fix, refactor, validate or report incidental issues outside the scope
  unless they block completion. A vulnerability is the exception: always report
  it (see "Security comes first"). Preserve unrelated changes.
- Do not repeat reads, searches, commands or completed work unless the state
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
- Two sessions never edit the same files. A change that must reach outside the
  task's paths is the smallest one that keeps the workspace compiling, and the
  pull request names it.

### Read before you change

| Task | Read first |
| --- | --- |
| Create a feature module | [`docs/architecture/feature-module-structure.md`](docs/architecture/feature-module-structure.md), then run `create_feature_module.dart`; never hand-scaffold a module the generator supports |
| Workspace layout, package ownership, module placement, structural changes | [`docs/architecture/workspace_structure.md`](docs/architecture/workspace_structure.md) and `architecture.yaml` |
| Failures, exceptions, backend errors, field validation, failure-to-UI mapping | [`docs/agent-guidelines/failure-handling.md`](docs/agent-guidelines/failure-handling.md) (domain rules) |
| Logout, account deletion, opening sign-in, navigation caused by user or session state | [`docs/agent-guidelines/session-navigation.md`](docs/agent-guidelines/session-navigation.md) (domain rules) |
| Releases and store delivery | [`.github/docs/releases.md`](.github/docs/releases.md) (domain rules) |
| Analyzer lints | [`packages/project_lints/README.md`](packages/project_lints/README.md) (domain rules) |
| Widget and screen tests with the fake client environment | [`packages/client_test_support/README.md`](packages/client_test_support/README.md) (domain rules) |
| The design system catalogue | [`apps/widgetbook/README.md`](apps/widgetbook/README.md) (domain rules) |
| Brand, configuration, generated native files | [`config/brand/README.md`](config/brand/README.md) |
| A real backend | [`docs/connect-your-backend.md`](docs/connect-your-backend.md) |
| Repository tools and validators | [`tool/README.md`](tool/README.md) |

## Where code goes

### Packages

| Path | Holds |
| --- | --- |
| `apps/client_app` | Bootstrap, root DI and navigation, providers, localization and theme |
| `apps/widgetbook` | Package `design_system_widgetbook`: the design system catalogue, a web app that shows every use case in iPhone, Android phone and iPad frames |
| `modules/core` | Infrastructure and foundational technical abstractions only |
| `modules/design_system` | Themes, tokens, assets and reusable visual components only; also a Flutter plugin for iOS (`ios/` holds the native date and time pickers, Pigeon contract in `pigeon/messages.dart`) |
| `modules/shared` | Reusable presentation and integration code combining core and UI |
| `modules/client_*` | Self-contained business feature modules |
| `packages/project_lints` | The analyzer lints behind `architecture.yaml` |
| `packages/client_test_support` | Test-only fakes and widget-test helpers; a dev dependency only |
| `config/` | Every app config, outside the packages (see "Configuration") |
| `tool/` | Scripts that check, generate and test the repository |

- Every change that adds or alters a design system component registers its
  use case in `apps/widgetbook`.

### Dependencies

- The direction is `app -> features -> shared -> core/design_system`; features
  may also use `core` and `design_system`.
- `core` and `design_system` depend on no local package: never on `shared`,
  `brand` (`config/brand`), a feature module, an app or each other. Anything
  they need from the brand is passed in as a parameter.
- `brand` may be used by `shared`, the feature modules and the apps (the
  `brand` group in `architecture.yaml`). `shared` never depends on a feature
  module or an app.
- Never add a dependency between two feature modules. Apps compose the modules
  through their public barrels.
- Import another package only through its public barrel, never its `src/`
  tree.
- `invalid_module_dependency`, `cross_feature_import` and
  `common_feature_import` enforce these rules.

### Apps

- An app holds only what must know several modules or controls the whole app:
  bootstrap, root DI, the root router and its guard, the scopes, localization
  and theme. A file that needs only one module belongs in that module.
- Never add a `common/` or `features/` folder to an app. Code that needs only
  one module plus `shared` belongs in that module. Code stays in the app only
  if it must know several modules or controls the whole app; a module gets
  what it lacks from the app as primitives or callbacks (`signedIn`, `userId`).
- In `client_app`, each area with startup or cleanup has a scope: a widget that
  creates, starts and disposes its own objects. `SessionScope` also creates the
  router. `app.dart` lists only the scopes and `MaterialApp.router`.

### Feature modules

- A feature module owns its routes, DI, assets, localization, data, domain,
  presentation and tests. Assets, ARB files and tests stay with their owning
  package.
- Preserve the `lib/src/features/<feature>/{data,domain,presentation}`
  structure. Create a folder only when it holds real code.
- Keep one responsibility per file, avoid empty wrappers, and expose a minimal
  public API. The module barrel exports only the required localization, DI,
  routes, public types and app-composition widgets.
- Code lives in the feature that owns it, also when another feature needs it:
  the other feature imports it as "Features inside a module" allows.
  `lib/src/common/` holds module-internal code, with the same layers, only when
  no single feature owns it or a cross-feature import would break those rules
  (for example a loop, two features of `shared`, a repository or data source
  both need, or code `common/` itself needs). It imports no feature
  (`common/config` is the exception for DI and routes).
- Configuration lives in `common/config/{constants,di,router}`, with one module
  constants file and one path file.
- Use `resolution: workspace` and declare only used dependencies.

### Features inside a module

A feature module covers one business area and can do many jobs. A feature
inside it (`lib/src/features/<feature>/`) does exactly one job. Every rule of
this section applies to the features of `shared` too.

- One job can be said in one sentence without "and": "take a photo" is one
  feature, "take a photo and edit the profile" is two.
- Variants of one job are a parameter of its feature, not separate features:
  `pick_photo` takes a `PhotoSource` enum (`camera`, `gallery`).
- A screen that combines several jobs is its own feature that depends on the
  features it combines (`notifications_tab` combines `notification_center`,
  `push_permission` and `notification_badge`). There is no composition folder
  beside `common` and `features`.
- Every feature is listed under its module in `architecture.yaml` with the
  features it may import. A feature that is not listed imports no other
  feature, and the dependencies form a tree without loops:

  ```yaml
  client_notifications:
    path: modules/client_notifications
    allow:
      groups: [core, ui, shared, brand]
    features:
      notification_badge: []
      notification_center: []
      push_permission: []
      notifications_tab: [notification_center, push_permission, notification_badge]
  ```

- A feature that others depend on has one public file per layer, never one for
  the whole feature (no `features/<feature>/<feature>.dart`):
  - `domain/<feature>_domain.dart` exports the use cases other features call
    and the entities, enums and failures in their signatures;
  - `presentation/<feature>_presentation.dart` exports self-contained widgets:
    each creates its own Bloc from DI, takes its inputs through the
    constructor, reports through callbacks with public types and needs no
    provider above it. One that keeps a Bloc for the pages below it may offer
    them a static method with public types (`LocaleScope.languageOf(context)`);
  - `data/` has no public file; nothing from it leaves the feature.
- A layer file lists each export with `show` and never exports Blocs, events,
  states, screens, repositories, data sources or models.
- Another feature imports only these files, only along a declared dependency,
  and only from a matching layer. Any deeper file is off limits:

  | Importing layer | May import from a declared dependency |
  | --- | --- |
  | `domain` | `domain/<feature>_domain.dart` |
  | `presentation` | `domain/<feature>_domain.dart` and `presentation/<feature>_presentation.dart` |
  | `data` | nothing |

### Configuration

- `config/brand/`: the brand (names, bundle id, icons, splash). It is also the
  small Dart package `brand`, listed in the root `pubspec.yaml` workspace: the
  one accepted exception to "packages live in `modules/` and `packages/`".
  `BrandConfig` reads `config/brand/brand.<flavor>.json` as compile-time
  defines, like `Env`.
- `config/env/<app>/`: where a build points. `config.example.json` is tracked,
  `config.<flavor>.json` is gitignored. Derive local configuration from
  `config/env/<app>/config.example.json`. The env file and the brand file
  never share a key name.
- `config/design/`: the Figma colour export (`Light`/`Dark.tokens.json`) and
  the font files (`fonts/`).
- Every run, build and test passes the brand file next to the env file:
  `--dart-define-from-file=config/brand/brand.<flavor>.json` (a path relative to
  the folder the command runs in). Without it `BrandConfig` is empty.
- Native files that hold a brand value, the palette values `ds_palette.g.dart`
  and the font copies in `design_system/assets/fonts/` are generated by
  `make config` (`tool/generation/apply_config.dart`) from a brand file, the
  colour export or a font file. After changing a source, run `make config`
  and commit the result.
- No brand word appears outside `config/`. Take the value from `BrandConfig`
  and put it into `config/brand/`.

### UI component placement

- Base components live in `modules/design_system/lib/src/`, product components
  in `modules/shared/lib/src/features/<feature>/presentation/widgets/`. Both
  split by folder first (`common`, `mobile`), then by category (base) or flat
  per feature (product). `common` holds platform-independent components,
  `mobile` the ones built for iOS and Android only (phones and tablets).
- `design_system/lib/src/foundation/<category>/` holds tokens, theme, icons,
  the illustration contract and recolouring widget, and extensions. It imports
  no component folder or barrel.
- `shared` is laid out like a feature module (`lib/src/features/<feature>/` plus
  `lib/src/common/`), and its features import each other only as "Features
  inside a module" allows, with one addition: a feature of `shared` imports no
  other feature of `shared`, so every feature of `shared` declares `[]` in
  `architecture.yaml`. What several of them need lives in
  `shared/lib/src/common/`. Route and path classes live in
  `presentation/navigation/`.
- `internal/` folders sit next to the components that own them. Internals used
  across categories go to `common/<category>/internal/` (base) or
  `shared/lib/src/common/presentation/widgets/internal/` (product).
- Barrels: `design_system.dart` exports foundation and common; `shared.dart`
  exports the non-UI code and every feature's `widgets/common`; each package
  adds `ui_mobile.dart` for its `mobile` folder. An overall barrel never
  exports `mobile`, no barrel re-exports another, and `ui_mobile.dart` is
  imported only where a mobile component is used. The `design_system` barrels
  are generated by `index_generator`; the `shared` ones are written by hand.
- Illustrations: the design system draws a scene but never owns one. Its
  components take a `DsIllustrationArt` (asset key plus the role map of the
  SVG); `DsRecoloredSvg` repaints it in the current theme. A scene shown by one
  feature module lives in that module's `assets/<module>/illustrations/` with an
  enum implementing `DsIllustrationArt`; one shown by two or more modules lives
  in `modules/shared/assets/`. Role maps hold the colours baked into the SVG
  files, stay hand-written and sit next to the files they describe.
- Tests and `apps/widgetbook/lib/src/catalogue_tree.dart` mirror this layout.
- `test/tool/validation/ui_platform_imports_test.dart` checks these rules.

## Feature architecture

### Layers

- One vocabulary names every component: entity, failure, repository, data
  source, model, use case, Bloc (with events and state), screen, widget, scope,
  DI module, route and path class. Nothing is named or shaped as a
  coordinator, contract, holder, service, store, gate, hook, tracker,
  registry, reader, writer, resolver or gateway, and no folder named
  `contracts`, `coordinators`, `gateways`, `storage`, `readers` or `services`
  sits under `lib/` (`check_vocabulary.dart`).
- Data owns I/O, models, mapping and the implementations of repositories and
  data sources, and converts exceptions to typed `Failure` objects.
- Domain owns entities, failures, repository interfaces, use cases and
  analytics events, and imports neither Flutter (not even `package:flutter/foundation.dart`:
  use a `Stream` instead of a `ValueListenable` or `ChangeNotifier`), data
  nor presentation.
- Presentation imports domain, never data.
- No component depends on another of its own kind: a Bloc never takes a Bloc,
  a use case never takes a use case, a repository never takes a repository
  and a data source never takes a data source. Logic that two of them share
  moves into the layer below.
- A use case, a repository implementation and a data source implementation
  expose only the members they override from their interface or base class
  (`call`, `connect`, `disconnect`, the interface's methods). Every other
  method is private (`_name`).

### Use cases

- The use case is the main business-logic component and holds all business
  logic: validation, business rules, whether a button is enabled, the next
  step of a flow, filtering, sorting, computed values, defaults and fallbacks,
  and orchestration (calling several repositories, sequencing calls,
  combining or transforming their results).
- A use case holds no data-layer logic: no `try`/`catch`/`on`, exception
  mapping, `toFailure`, retries, caching, JSON or DTO handling, storage keys, or
  calls to Dio, platform channels, plugins or data sources
  (`no_try_in_use_cases`).
- Every use case implements `UseCase<T, Params>` or
  `ObservableUseCase<T, Params>` from `core` (`UseCase` for one result,
  `ObservableUseCase` for a stream), with `NoParams` when it takes no input.
  Never write a use case class that implements neither.
- A repository interface is named `<Name>Repository` and each implementation
  ends with `Impl`: `<Name>RepositoryImpl`, or `<Variant><Name>RepositoryImpl`
  when one interface has several (`FirebasePushRepositoryImpl`). Nothing else
  lives in a `repositories/` folder.
- Every repository interface returns `Either` (`FutureEither`, or a stream of
  `Either`) and never throws (`either_contracts`); its implementation in
  `data/` catches and maps the exception. A business fallback for a failure is
  written on the result (`fold`, `getOrElse`), not as a `catch`.
- A use case keeps nothing between calls: what it needs to know of the current
  state is a parameter (a closure when it must be the newest after a request),
  and what must be kept is in its result, for the Bloc that called it.
- A use case tracks business-operation success or failure after the repository
  result, with event definitions under its feature's `domain/analytics/`.

### Blocs

- State lives only in Bloc states or, when it must survive a restart, in
  storage through a data source (tokens through `TokenStorage`). A Bloc keeps
  data only in its immutable state, never in a field.
- Presentation state is always a `Bloc<Event, State>` in
  `presentation/blocs/`, never a `Cubit`, with the Bloc, its events and its
  state in separate files.
- A Bloc holds the whole state of its screen and nothing else: the screen's
  `StateStatus` (initial, loading, success, error), the `FieldState<T>` of each
  input, the data a use case returned, what a later event must know, and one
  `ButtonStatus` per button.
- A handler receives an event, sets loading on the screen or on the pressed
  button, calls one use case, and emits the result. A Bloc may take several
  use cases, one for each event; events that must not overlap share one
  handler, which calls the use case of its event. It never coordinates them:
  for one event it never calls one use case after another, passes the result of
  one to another or chooses between them; that work belongs in a use case.
- A Bloc holds no business logic: no `if` or `switch` on business data
  (branching on a result's success or failure, or on a status, is allowed), no
  repository (it depends on use cases only) and no `Analytics.track`.
- `ButtonStatus` (`enabled`, `disabled`, `loading`, in `core`) is the state of
  one button. A loading button cannot be pressed. When its action fails, the
  button goes back to `enabled` and the failure goes into the screen's
  `StateStatus.error`. The Bloc only stores whether a button is enabled; it
  never decides it. The screen maps it onto the design system button:
  `loading: status.isLoading`, `onPressed: status.isEnabled ? ... : null`.
- A widget only renders the state: it derives nothing from it and keeps no
  `setState` copy of anything the Bloc owns. Except in a scope, its `State`
  holds only what the widget itself needs on screen (controllers, focus,
  animation, an open prompt, a subscription or timer that ends with it).
- A Bloc serves one screen or one self-contained widget and is never a
  singleton. One module may provide a Bloc in a tab route for the pages of that
  tab. The only Blocs provided above the app are `NavigationBloc`, `UserBloc`,
  `SessionBloc`, `ThemeBloc`, `LocaleBloc`, `MaintenanceBloc`, `AppUpdateBloc`
  and `NotificationBadgeBloc`, each created once by the scope that owns it. A
  sheet may reuse its screen's Bloc with `BlocProvider.value`
  (`check_bloc_providers.dart`).
- `UserBloc` holds the current user. The user repository loads the user and
  saves the last one on the device; `main` reads it before the first route and
  passes it to the Bloc as its first state.
- A handler that only stores what its event carries calls no use case.
  `NavigationBloc` has only such handlers: it passes navigation and session
  commands on.
- A host widget with no visible state of its own (a push listener) may call a
  use case directly for a background effect; it needs no Bloc.

### Models

- Models live in `data/models/<model_name>/`, use the `Model` suffix, extend
  their domain entity and use `@JsonSerializable`.
- Entity-to-model conversion is a `Model.fromEntity(...)` factory on the model;
  never a mapper class or extension.
- Every model exposes generated `fromJson` and `toJson`, whose bodies only
  delegate to `_$ModelFromJson` and `_$ModelToJson`. Never handwrite JSON
  conversion; mapping stays out of screens, Blocs and data sources.
- Snake-case fields are configured once through `json_serializable` in the
  package `build.yaml`; never
  repeat `fieldRename` on a model. `@JsonEnum(fieldRename: FieldRename.snake)`
  is allowed for enum wire values.

### Data sources and backend

- A remote data source is a Dart interface in `data/datasources/` that speaks
  in the models of its module. No module ships an implementation: the app
  registers its own. Signing in is the exception: it goes through Keycloak
  only, and `shared` and `client_auth` ship its implementations
  ([`docs/keycloak.md`](docs/keycloak.md)).
- A module lists its interfaces in `common/config/di/<module>_data_sources.dart`
  (ignored by its `@InjectableInit`); the app gathers the lists in
  `appRemoteDataSources` and refuses to start while one is not registered
  (`ensureRemoteDataSourcesRegistered`).
- In-memory samples are for tests and for the development entry points in
  `apps/client_app/dev/`, never for a release: they live in
  `packages/client_test_support` and share one world through `SampleWorld`
  there, never in `lib/` of a module or app.
- `core` has no server knowledge: error answers, token refresh and request
  headers come through interfaces the app supplies.
- No OpenAPI file, generated API client or server path belongs in the
  repository (`check_leftovers.dart`).

### DI and routing

- Use constructor injection, `injectable` and `@InjectableInit.microPackage`;
  the app installs the generated module.
- An app registers its objects through `injectable` annotations only, like a
  module: a `@module` class builds what needs construction. No hand-written
  registration function.
- Every class registered in DI, except a Bloc, is stateless. It is a
  `@lazySingleton` or `@singleton`, never a factory (`@injectable`), and its
  only fields are `final` injected dependencies and constants: no mutable or
  `late` field, cache, in-memory collection, flag, saved `Future`, `Timer`,
  `StreamController`, stored subscription or `current` getter. No static or
  top-level variable of hand-written code is mutable. A variable inside a
  method is fine while it ends with the call, or with the stream the call
  returned. A third-party object that holds state (Dio, a database, a plugin)
  is injected as it is, with no state of our own around it. Only test fakes and
  samples keep state.
- Use AutoRoute and `@RoutePage()`; root route composition stays in the app.
- A route guard takes only closures and values (primitives, enums, entities)
  through its constructor; never a Bloc, use case, repository or any other
  object with behaviour. `SessionScope` builds it: its closures read the
  current states of `UserBloc` and `SessionBloc`, and one saves the pending
  intent through its use case.
- Name screens `*_screen.dart` / `*Screen` and routes `*Route`.

## UI

### Platforms and devices

The apps target iOS, Android with Google services (`gms`) and Android without
Google services (`nogms`), on phones and tablets (iPhone, iPad, Android phones
and tablets) in portrait and landscape.

- On Android, `gms`/`nogms` is a second build setting next to the environment
  (development, production). The `nogms` build contains no Google services
  code and no store SDK: it offers only what needs no Google services (no push
  until a store gateway is added).
- Every build passes `--dart-define=SERVICES=gms` or `no-gms` (iOS: always
  `gms`), read by `Env.services`; the Android flavor names the same value.
  Code that needs Google services is registered with `@gmsServices`, its
  stand-in with `@noGmsServices`; off iOS and Android it answers as the
  stand-in does.
- A screen is laid out for a phone from 360 dp wide and adapts to tablet
  widths and to landscape.
- Never build web or desktop components, even when the Figma file shows them.
  The only exception is the catalogue `apps/widgetbook`, a web-only developer
  tool with its own `web/` folder:
  - no `web/`, `windows/`, `macos/` or `linux/` folder, and no `dart:html`,
    `dart:js_interop` or `package:web`;
  - no branch on `kIsWeb` or on a desktop platform in feature or UI code;
  - no hover-only behaviour (`MouseRegion`, `onHover`, a tooltip only on hover)
    and no layout that depends on a pointer; skip the Figma
    `Interaction=Hovered` variants and keep only Flutter's default hover
    styling;
  - no data tables with sortable column headers, sidebars, menu bars,
    right-click menus or breakpoints for desktop widths.
- Keep the Figma `Interaction=Focused` and `Pressed` variants: focus serves
  keyboard and switch-access users, pressed is the touch feedback.

### Theme and tokens

- Read theme-dependent values only through the `design_system` `BuildContext`
  extensions: `context.dsColors` (`ColorScheme`), `context.dsBrand` (`brand`,
  `onBrand`), `context.dsText` (`TextTheme`), `context.dsTextEmphasized`,
  `context.dsElevations` and `context.dsAssets`.
- Theme-independent values come from static classes: `DsSpacing`, `DsShape`,
  `DsSize`, `DsState`, `DsMotion`, `DsFocus`.
- Apps build their theme only with `DsTheme.light()` and `DsTheme.dark()`.
- Outside `modules/design_system/lib/src/foundation/{tokens,theme}`, never
  write `Color(0x…)`, `Colors.*`, `Theme.of(context)`, `ColorScheme.fromSeed`
  or a literal visual value. A missing role is added to the tokens first.
- A deliberate exception carries `// design-tokens: allow` and a reason.
  `check_design_tokens.dart` enforces this section; its exact patterns are in
  [`tool/README.md`](tool/README.md).

### Icons, images and assets

- Icons come only from the design system: `DsIcon(DsIcons.arrowBack)`, one
  `DsIcons` value per icon; Material `Icons` are never used. The glyph takes
  its colour and size from the parent `IconTheme` (or `color` / `size`).
- A missing icon is added as an SVG to `modules/design_system/assets/icons/ds/`
  and declared in `DsIcons`.
- Asset paths come from the module's flutter_gen `Assets` class, never from a
  string literal.

### Widgets

- Never write a method or function that returns a widget (e.g.
  `Widget _buildHeader()`); extract a widget class, `const` where possible.
  The only exceptions are `build`, builder callbacks (`builder:`,
  `itemBuilder:`) and framework overrides.
- `<ModuleName>ContextX` provides a module's internal `context.l10n` and
  `context.assets`; feature-only extensions stay in their feature.
- Pull to refresh uses only `DsRefreshIndicator`.
- Feedback for a changed choice goes through `DsHaptics`; the design system
  selection controls already call it.

### Forms, dates and times

- Dates and times are entered only with `DsDateField`, `DsDateRangeField` and
  `DsTimeField`. `onChanged(null)` means the field holds no valid value, so the
  form keeps null and does not submit the previous one.
- Their pickers, and `DsDatePicker.show`, `DsTimePicker.show` and
  `DsDateRangePicker.show`, open the iOS system picker for dates and times by
  default (`DsPickerStyle.native`: `UIDatePicker` in a sheet) and the design
  system picker on Android; the date range picker is the design system one on
  both. Pass `DsPickerStyle.designSystem` only where an iOS screen needs the
  design system date or time picker.
- The fields of one form go in a `DsFormScope` whose `onSubmit` does what the
  form's main button does: the keyboard shows Next on each field and Done on
  the last, and Done submits. Leave `textInputAction` unset on fields in a
  scope.
- Give each field the `keyboardType` and `autofillHints` of its value (name,
  e-mail, phone, new or current password).
- After a submit that returns field errors, call `focusFirstError()` on the
  scope (through a `GlobalKey<DsFormScopeState>`, after the frame that shows
  the errors), so the keyboard opens on the first wrong field and a screen
  reader reads its error.

### Accessibility

- An icon that is the only content of a control, or that carries meaning no
  text next to it says, gets a `semanticLabel`; a decorative icon gets none.
- Icon-only actions use `DsIconButton`, whose `semanticLabel` is required.
- An image passes its description as `alt`.
- Never add a second tappable node for the same action: a `GestureDetector`
  that only widens a target or dismisses the keyboard sets
  `excludeFromSemantics: true`.
- Screen widget tests call `expectAccessibilityGuidelines` from
  `modules/design_system/test/support/accessibility_guidelines.dart` and render
  at 200 % text on a 360 dp width without overflow.

## Dart code and localization

- Follow `very_good_analysis` and standard Dart formatting. Use
  `snake_case.dart` file names, `UpperCamelCase` types and `lowerCamelCase`
  members. `class_name_matches_file_name` and `avoid_force_unwrap` apply to
  every package.
- Never hand-edit `*.g.dart`, `*.freezed.dart` or other generated files: change
  the source and run the generator, then format the regenerated files.
- User-facing text lives in the owning package's ARB files (ru, kk and en) with
  the same keys in every locale, and is read through `context.l10n`. Never
  write a handwritten localization message class.
- When analysis reports a line wider than 80 characters in user-facing text,
  use a parameterized localization message.

## Navigation

Navigation is path-based, where a path makes sense.

- Pass only primitive arguments (`String`, `int`, `bool`) as path or query
  parameters; never entities, Blocs or other objects.
- Never hardcode a path string in feature or app code; every path comes from a
  const class.
- `modules/shared` holds one const path class per module for the pages other
  modules navigate to. Navigation inside one module uses a const path class in
  that module's `common/config/constants`, not exported through its public
  barrel.
- Each of these classes lists every path it is meant to hold, even one nothing
  uses yet.
- The app router reads these constants for its `path:` values; never write a
  second copy of a path in the router.
- Cross-module navigation uses paths, not route objects.
- Inside one module, a step of a flow that carries the flow's entities (a
  phone number with its pending request, for example) may push its route
  object. A page reachable from outside the module, or that needs only
  primitives, is opened by its path.
- Navigation started outside a widget's own `context` (a session change, a
  push message) goes through `NavigationBloc` in `shared`, which takes paths.

## Testing

- Use `flutter_test` and `mocktail`. A mocktail `Mock` or `Fake` class may be
  declared in any test; every other fake or test implementation lives in
  `packages/client_test_support`. `core` and `design_system`, which cannot
  depend on it, keep theirs in their own `test/support/`.
- Name files `*_test.dart` and mirror source paths where practical.
- Test changed Blocs, repositories, models, routes and widgets.
- Golden images are generated and compared on Linux only (the CI platform). On
  other hosts golden checks pass without comparing and `--update-goldens` is
  refused. To add or change goldens, run the `Update Goldens` workflow on your
  branch, download its `goldens` artifact, look at the old and new images and
  commit them (commands in "Command reference").

## Verification

Find the change set with `git diff --name-only origin/main...HEAD` plus
uncommitted files, and check only what those files can affect.

- While working, after each edit: the formatter and analyzer on the files you
  touched, and the tests next to the changed code.
- Before the pull request: `dart analyze`, `make check`, the generators whose
  sources changed, and the tests of the changed packages.
  `run_changed_tests.dart --base origin/main` runs them, plus the packages with
  golden images that depend on a changed one, the catalogue when
  `design_system` or `shared` changed, and the root tests when `tool/`, `test/`
  or the base of the module generator changed.
- Widen to `./tool/scripts/run_all_tests.sh` plus `dart test test/tool` only
  when the diff touches shared ground (`modules/core`, `modules/shared`,
  `modules/design_system`, `config/brand`, dependencies, root configuration,
  test fixtures), and say why in the pull request.
- Never rerun a passing check on unchanged files.

## Commits and pull requests

- Never mention AI, an AI tool or model by name, or that something was
  generated by one, anywhere in the repository or around it: code, comments,
  tests, docs, commit messages (no `Co-Authored-By` trailers for a tool),
  branch names, pull request titles and descriptions, and review comments.
  Write as the project, not as a tool. Generator markers such as
  `GENERATED CODE - DO NOT MODIFY` stay.
- Use Conventional Commit prefixes (`feat:`, `fix:`, `refactor:`, `test:`,
  `docs:`) with a concise imperative summary.
- A pull request explains behaviour and architecture changes, lists exactly
  which checks ran on which scope and what was not verified, links issues,
  names any effect on security, and includes screenshots for UI changes.
- Never commit secrets.

## Command reference

Run from the repository root unless a `cd` is shown.

| Command | When |
| --- | --- |
| `flutter pub get` | Resolve the workspace |
| `make client-dev` | Run the app with `config/env/client/config.development.json` and `config/brand/brand.development.json` (`PLATFORM=ios`, `SERVICES=no-gms`) |
| `make widgetbook` | Run the design system catalogue in Chrome |
| `make config` | Write the generated config files (idempotent). Run and build targets warn when they are stale, CI fails on it (`apply_config.dart --check`) |
| `make check` | Run every validator: config freshness, ARB completeness, hardcoded UI strings, design tokens, brand words, leftovers, vocabulary and Bloc providers. Release builds and deploys run it first |
| `dart analyze` | Static analysis, including the architecture lints |
| `dart format .` | Format Dart sources (CI runs `dart format --set-exit-if-changed .`) |
| `flutter test modules/<package> --dart-define-from-file=config/brand/brand.production.json` | Test one package |
| `dart run tool/validation/run_changed_tests.dart --base origin/main` | Test what the change can affect (`--brand-file` picks another brand file) |
| `./tool/scripts/run_all_tests.sh` | Test every package (`BRAND_FILE` picks another brand file) |
| `dart test test/tool` | Test the repository tools |
| `dart run tool/validation/check_hardcoded_ui_strings.dart` | Reject user-facing literals |
| `dart run tool/validation/check_arb_completeness.dart` | Reject a missing en/ru/kk ARB file or key |
| `dart run tool/validation/check_design_tokens.dart` | Reject colour literals and theme lookups outside the tokens and theme (`--root <package>` or `--dependencies-of <package>` narrows it) |
| `dart run tool/validation/check_brand.dart [--details]` | Reject a brand word outside `config/` |
| `dart run tool/validation/check_vocabulary.dart [--strict]` | List folders and class names outside the vocabulary (part of `make check` with `--strict`; report only without it) |
| `dart run tool/validation/check_bloc_providers.dart [--strict]` | List Blocs provided outside a screen, widget, tab route or their scope (part of `make check` with `--strict`; report only without it) |
| `dart run tool/validation/check_leftovers.dart` | Reject an API description or generated API client (part of `make check`) |
| `dart run tool/generation/create_feature_module.dart <module_name>` | Create a feature module |
| `cd <package> && dart run build_runner build --delete-conflicting-outputs` | Regenerate package code |
| `cd <package> && flutter gen-l10n` | Regenerate package-local localization |
| `cd modules/design_system && dart run index_generator` | Regenerate the design system barrels |
| `gh pr edit <pr> --add-label update-goldens` or `gh workflow run update-goldens.yml --ref <branch>` | Start the `Update Goldens` workflow (the manual start works once the workflow file is on the default branch) |
| `gh run download <run-id> --name goldens --dir .` | Download the updated golden images |

Fastlane and the CI workflows pass each brand key as its own `--dart-define`.
