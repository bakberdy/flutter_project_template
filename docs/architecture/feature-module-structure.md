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
│       │   │   └── repositories/
│       │   ├── domain/
│       │   │   ├── analytics/
│       │   │   ├── entities/
│       │   │   ├── repositories/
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
│               │   └── repositories/
│               ├── domain/
│               │   ├── analytics/
│               │   ├── entities/
│               │   ├── failures/
│               │   ├── repositories/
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

Create only folders that contain code. The folders are the vocabulary of
[`AGENTS.md`](../../AGENTS.md) "Layers": there is no `contracts`,
`coordinators`, `gateways`, `storage`, `readers` or `services` folder.
`tool/validation/check_vocabulary.dart` lists them.

## Rules

Every rule for a feature module is in [`AGENTS.md`](../../AGENTS.md):
"Feature modules" and "Features inside a module" (ownership, `common`, one job
per feature, declared feature dependencies, per-layer public files) and
"Feature architecture" (layers, use cases, Blocs and `ButtonStatus`, models,
data sources, DI and routing). This guide shows the layout and the checklist.

## Data sources

The data source rules are under "Data sources and backend" in
[`AGENTS.md`](../../AGENTS.md). The module generator creates the first slice
for the first feature: a data source interface named in
`common/config/di/<module>_di.dart`, a repository, a use case and
tests. An in-memory sample for tests goes in `packages/client_test_support`.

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

A review checklist drawn from the rules in [`AGENTS.md`](../../AGENTS.md).

- [ ] The module owns its features, configuration, assets, localization, and
      tests.
- [ ] It depends only on `core`, `design_system`, `shared` and `brand`.
- [ ] It has no imports or dependencies on another business module.
- [ ] `common` holds only code that no single feature owns or that a
      cross-feature import cannot reach, and imports no feature.
- [ ] Each feature does one job, is listed in `architecture.yaml`, and
      imports another feature only through a declared dependency's layer
      files.
- [ ] Data, domain, and presentation dependencies point in the correct
      direction.
- [ ] Every component is an entity, failure, repository, data source, model,
      use case, Bloc, screen, widget, scope, DI module, route or path class;
      none takes another of its own kind.
- [ ] Every class registered in DI, except a Bloc, is stateless.
- [ ] Every remote data source is an interface named in
      `ignoreUnregisteredTypes` of `<module>_di.dart`, with no implementation in the module; the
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
