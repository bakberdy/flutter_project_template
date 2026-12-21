# Project lints

Analyzer lints backed by the workspace `architecture.yaml`.

- `invalid_module_dependency` reports forbidden local packages directly in
  `pubspec.yaml`.
- `cross_feature_import` lets `lib/src/features/<feature>` import or export
  another feature of the same module only when `architecture.yaml` lists it
  under the module's `features` as a dependency, only through its
  `domain/<feature>_domain.dart` or `presentation/<feature>_presentation.dart`,
  and only from a matching layer: `domain` imports the domain file,
  `presentation` imports either, `data` imports neither. Code shared by several
  features belongs in `lib/src/common`.
- `feature_layer_file` checks a feature's public files: the domain file exports
  only from the feature's `domain/{usecases,entities,enums,failures}`, the
  presentation file only from its `presentation/widgets`, each export with
  `show` and nothing but exports. It rejects a whole-feature barrel
  `<feature>/<feature>.dart`.
- `no_cubit` rejects a class that extends `Cubit`.
- `bloc_dependencies` rejects a Bloc that takes or holds a repository, a data
  source or anything under `data/`, and a Bloc that calls `Analytics.track`.
- `common_feature_import` prevents common code from importing feature code.
  `lib/src/common/config` is the composition-root exception for DI and routes.
- `class_name_matches_file_name` requires every public class to match its
  `snake_case.dart` file name. Analytics `*_events.dart` files and libraries
  using `part` or `part of` are excluded.
- `avoid_force_unwrap` prevents postfix null assertions (`value!`) so nullable
  values must be handled explicitly.
- `no_try_in_use_cases` reports `try` in files under `domain/usecases/`.
  Repository interfaces return `Either` and never throw; their implementations
  catch, and a use case writes a business fallback with `fold` or `getOrElse`.
- `either_contracts` requires every abstract member of a domain repository
  interface (files in `domain/{repositories,gateways,services,providers}`,
  directly in `domain/`, or in `lib/src/repositories`) to return `FutureEither`, `Either` or
  `StreamEither`. An interface with no asynchronous member (no `Future` or
  `FutureEither`) is an in-memory repository: it does no I/O and cannot fail,
  so it keeps plain return types (getters, a `Stream` of values, a `void`
  write). One asynchronous member brings the rule back for the members that
  are neither a getter nor a `void` method: those read and write the state the
  repository holds in memory, so a repository with I/O can keep its cache
  members plain.

## No same-kind dependency

`no_same_kind_dependency` rejects a Bloc, use case, repository or data source
that takes or holds (as a field, a constructor parameter or a type argument)
another component of its own kind. The kind comes from the folder of the file
(`domain/usecases`, `domain/repositories` and `data/repositories`,
`data/datasources`) or, for a Bloc, from its supertype. It is listed as
`error` in the root `analysis_options.yaml`. A helper class that two
repositories share does not live in `data/repositories`: it sits in its own
folder next to it (`data/support`).

The analyzer caches plugin results, so after changing the plugin or the
option clear the analysis cache before judging a run clean.

The architecture policy also rejects a `features` map whose dependencies name
an unknown feature, the feature itself or form a loop. While `architecture.yaml`
is invalid the rules that read it report nothing, so
`test/tool/validation/architecture_features_test.dart` checks it, and that
every feature folder is listed.

The workspace enables these rules in the root `analysis_options.yaml`. After a
change to this package, clear the analysis cache (`rm -rf ~/.dartServer`): the
analysis server can keep results from the previous version of the plugin.

## Stability

`project_lints` is intentionally resolved as a standalone tooling package,
separate from the application pub workspace. This lets the plugin use the
analyzer version required by `analysis_server_plugin` without conflicting with
code generators such as Freezed. Keep the analyzer packages pinned in lockstep;
the current `analysis_server_plugin` version includes fixes for Dart 3.12
analysis hangs and reduces redundant IDE re-analysis.

After changing the plugin, resolve and test it from its own directory:

```sh
cd packages/project_lints
dart pub get
dart test
```

Run `dart analyze` from the repository root to verify the plugin against the
whole workspace. Do not add `project_lints` to the root `workspace` list or add
`resolution: workspace` to its pubspec.
