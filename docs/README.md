# Project Documentation

The root [`README.md`](../README.md) is the path from a fresh clone to a running
app under your own brand. [`AGENTS.md`](../AGENTS.md) holds the working rules.

## Brand and configuration

- [Brand configuration](../config/brand/README.md) — the brand files, the
  generated native files, icons and splash, and "Use another brand".
- [Design tokens and fonts](../config/design/README.md) — the colour export and
  the font files.
- [Repository tools](../tool/README.md) — generators, validators and the
  dummy-brand check.

## Backend and sample data

- [Connect your backend](connect-your-backend.md) — what `core` expects from an
  app, the worked example of one feature on HTTP, and what is left.
- [Kazakh review](kazakh-review.md) — the Kazakh sentences that wait for a
  native speaker.

## Agent Guidelines

- [Failure handling](agent-guidelines/failure-handling.md) — failure ownership,
  backend and field errors, message rules, and presentation boundaries.
- [Session navigation](agent-guidelines/session-navigation.md) — logout,
  account-state navigation events, and opening sign-in and registration.

## Architecture

- [Workspace structure](architecture/workspace_structure.md) — locations of
  applications, modules, and technical packages.
- [Feature modules](architecture/feature-module-structure.md) — canonical
  `common` and internal feature structure, layers, dependencies,
  configuration, DI, routing, public API, data sources, and module acceptance
  criteria.
- [Analyzer lints](../packages/project_lints/README.md) — the rules behind
  `architecture.yaml`.

## Delivery

- [Tag-driven releases](../.github/docs/releases.md) — the tag convention, the
  release pipeline and its GitHub environments.
- [Secrets](../.github/docs/secrets.md) — every secret the workflows read, in
  one table.
- [Android delivery](../.github/docs/android.md) — signing and Google Play setup.
- [iOS delivery](../.github/docs/ios.md) — signing and TestFlight setup.

## Module dependency rules

Local module dependency rules are configured in the repository-root
`architecture.yaml`.

- Business modules may depend only on `core`, `design_system`, `shared` and
  `brand`.
- Feature-to-feature dependencies are forbidden.
- `core` and `design_system` do not depend on local modules.
- `shared` may depend only on `core`, `design_system` and `brand`.
- Applications compose business modules through their public APIs.

The analyzer checks `dependencies`, `dev_dependencies`, and
`dependency_overrides`. Packages not listed under `architecture.yaml.modules`
are treated as external dependencies.

When adding a business module, use the generator
(`dart run tool/generation/create_feature_module.dart <module_name>`); it
registers the module in the workspace and in `architecture.yaml`.
