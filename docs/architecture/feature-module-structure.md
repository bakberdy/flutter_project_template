# Feature Module Structure

## Scope

Applies to business packages under `modules/`. Applications, `core`,
`design_system`, and `shared` have separate structures.

## Canonical structure

```text
modules/<module_name>/
├── assets/<module_name>/
├── lib/
│   ├── <module_name>.dart
│   ├── gen/{assets.gen.dart,l10n/}
│   ├── l10n/<module_name>_{en,kk,ru}.arb
│   └── src/
│       ├── common/
│       │   ├── config/
│       │   │   ├── constants/
│       │   │   │   ├── <module_name>_constants.dart
│       │   │   │   └── <module_name>_navigation_paths.dart
│       │   │   ├── di/
│       │   │   │   ├── <module_name>_di.dart
│       │   │   │   └── <module_name>_di.module.dart
│       │   │   └── router/
│       │   │       ├── <module_name>_router.dart
│       │   │       └── <module_name>_router.gr.dart
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   ├── interceptors/
│       │   │   ├── mappers/
│       │   │   ├── models/
│       │   │   ├── repositories/
│       │   │   └── services/
│       │   ├── domain/
│       │   │   ├── analytics/
│       │   │   ├── entities/
│       │   │   ├── repositories/
│       │   │   ├── services/
│       │   │   └── usecases/
│       │   └── presentation/
│       │       ├── blocs/
│       │       ├── extensions/<module_name>_context_x.dart
│       │       ├── helpers/
│       │       ├── screens/
│       │       └── widgets/
│       └── features/
│           └── <feature_name>/
│               ├── data/
│               │   ├── datasources/
│               │   ├── interceptors/
│               │   ├── mappers/
│               │   ├── models/
│               │   ├── repositories/
│               │   └── services/
│               ├── domain/
│               │   ├── analytics/
│               │   ├── entities/
│               │   ├── repositories/
│               │   ├── services/
│               │   └── usecases/
│               └── presentation/
│                   ├── blocs/
│                   ├── extensions/
│                   ├── helpers/
│                   ├── screens/
│                   └── widgets/
├── test/{common,features}/
├── README.md
├── build.yaml
├── l10n.yaml
└── pubspec.yaml
```

Create only folders that contain code.

## Rules

- Modules depend only on `core`, `design_system`, and `shared`; no business
  module depends on another.
- A module covers one business area and can do many jobs; each feature in it
  does exactly one job. Variants of a job are a parameter of its feature (a
  `SignInProvider` enum), and a screen that combines several jobs is its own
  feature that depends on them.
- Features list their allowed dependencies under the module's `features` in
  `architecture.yaml`; the dependencies form a tree without loops. A feature
  imports another only through that feature's layer files,
  `domain/<feature>_domain.dart` (exported use cases with the entities, enums
  and failures in their signatures) and
  `presentation/<feature>_presentation.dart` (self-contained widgets), from a
  matching layer: `domain` may import the domain file, `presentation` both,
  `data` neither. There is no whole-feature barrel, and Blocs, screens,
  repositories, data sources and models are never exported. See "Features
  inside a module" in `AGENTS.md`.
- Apps compose public barrels; shared packages never depend on business modules.
- `common` is module-internal shared code, imports no feature, and uses the same
  layers. Code used once stays in its feature.
- A screen built from several features is a feature of its own (for example
  `profile_tab`), not a composition folder beside `common` and `features`.
- Data owns I/O, models, mapping, and implementations; it converts exceptions
  to typed `Failure` objects.
- Domain owns entities, contracts, use cases, services, and analytics events;
  it imports neither Flutter, data, nor presentation.
- Use cases hold business logic only, never data-layer logic: no
  `try`/`catch`, exception mapping, caching, retries, serialization, storage,
  or direct I/O. Repository contracts return `Either` and never throw; use
  cases express business fallbacks on the result (`fold`, `getOrElse`).
  Contracts with no I/O that cannot fail (in-memory holders, current-state
  getters and streams) keep plain return types.
- Presentation imports domain, never data. Blocs hold screen state only
  (`StateStatus`, `FieldState<T>`, returned data, one `ButtonStatus` per
  button); every business rule, including whether a button is enabled, lives
  in a use case. Blocs never call `Analytics.track`; use cases track operation
  results.
- Keep configuration in `common/config/{constants,di,router}` with one module
  constants and path file. The template holds no server path: a remote data
  source is an interface the app implements (see "Data sources" below).
- Use constructor injection, `injectable`, and `@InjectableInit.microPackage`;
  the app installs the generated module.
- Use AutoRoute and `@RoutePage()`; root route composition stays in the app.
- Name screens `*_screen.dart`/`*Screen`, routes `*Route`, and other files with
  standard Dart conventions.
- `<ModuleName>ContextX` provides internal `context.l10n` and `context.assets`;
  feature-only extensions stay in their feature.
- Use public `context.design*` extensions and static tokens, not `Theme.of`,
  when a design-system role exists.
- Models live in `data/models/<model_name>/`, use the `Model` suffix, extend
  their corresponding domain entity, and use `@JsonSerializable`.
- Entity-to-model conversion belongs in a `Model.fromEntity(...)` factory on
  the model itself. Do not create mapper classes or extensions for
  entity/model conversion.
- Every model exposes generated `fromJson` and `toJson` entry points; their
  bodies only delegate to `_$ModelFromJson` and `_$ModelToJson`. Never
  handwrite JSON conversion logic; mapping stays out of screens, BLoCs, and
  data sources.
- Configure snake-case model fields once through `json_serializable` in the
  package `build.yaml`; do not repeat `fieldRename` on model annotations.
  `@JsonEnum(fieldRename: FieldRename.snake)` is allowed for enum wire values.
- Use `presentation/blocs`, `Bloc<Event, State>` (never `Cubit`),
  `StateStatus`, `FieldState<T>` and `ButtonStatus`; split Bloc, event, and
  state files.
- Access module assets through FlutterGen and user-facing ARB text through
  `context.l10n`; every locale has the same keys.
- The module barrel exports only required localization, DI, routes, public
  contracts, and app-composition widgets. Keep internals private.
- Use `resolution: workspace`, declare only used dependencies, generate all
  derived code, and never edit generated files.

## Data sources

A remote data source is an interface in `data/datasources/` that speaks in the
models of its module. The module ships no implementation of it: list the
interface in `common/config/di/<module>_data_sources.dart`, which the module's
`@InjectableInit` ignores and the app adds to `appRemoteDataSources`; the app
registers its own implementation and refuses to start while one is missing.
An in-memory sample for tests goes in `packages/client_test_support`, never in
the module's `lib/`. The module generator creates this slice (data source,
repository, use case, tests) for the first feature.

## Validation

```sh
flutter pub get
dart format .
dart analyze
./tool/scripts/run_all_tests.sh
dart run tool/validation/check_hardcoded_ui_strings.dart
git diff --check
```

Run package-local `flutter gen-l10n` and `dart run build_runner build` when
their sources change.

## Module acceptance criteria

- [ ] The module owns its features, configuration, assets, localization, and
      tests.
- [ ] It depends only on `core`, `design_system`, and `shared`.
- [ ] It has no imports or dependencies on another business module.
- [ ] `common` contains only shared internal code and imports no feature.
- [ ] Internal features do not import each other.
- [ ] Data, domain, and presentation dependencies point in the correct
      direction.
- [ ] Every remote data source is an interface listed in
      `<module>_data_sources.dart`, with no implementation in the module; the
      module holds no sample data, OpenAPI file, generated client or server
      path.
- [ ] Every data model extends its domain entity, uses generated JSON
      serialization, and owns any `fromEntity` conversion factory.
- [ ] Configuration, context extensions, DI, and routing use canonical paths.
- [ ] UI uses localization, generated assets, and design-system tokens.
- [ ] The public barrel exposes only required external contracts.
- [ ] Generated files come from source configuration and are not hand-edited.
- [ ] Tests mirror ownership and cover changed behavior.
- [ ] No stale source, dependency, export, route, DI, asset, or localization
      remains in an old owner.
- [ ] README responsibilities and the implementation agree.
- [ ] Formatting, analysis, tests, validators, generation, and diff checks
      pass.
