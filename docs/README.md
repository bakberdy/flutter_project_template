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

## Backend

- [Connect your backend](connect-your-backend.md) — what `core` expects from an
  app, the worked example of one feature on HTTP, and what is left.
- [Sign in with Keycloak](keycloak.md) — what a build with `OIDC_ISSUER` does,
  how to set up the realm and how to run it locally.
- [Kazakh review](kazakh-review.md) — the Kazakh sentences that wait for a
  native speaker.

## Specifications

- [Rules compliance](spec/rules-compliance.md) — every gap between the code
  and `AGENTS.md`, the decisions it needs and the work that closes it.
- [Minimal app](spec/minimal-app.md) — the work that leaves only app-level
  code in `client_app` and one vocabulary in every package.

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
  `architecture.yaml`, and the lint that is off until the code complies.
- [Repository tools](../tool/README.md#vocabulary-and-bloc-providers) — the
  vocabulary and Bloc provider checks, report only until the code complies.

## Delivery

- [Tag-driven releases](../.github/docs/releases.md) — the tag convention, the
  release pipeline and its GitHub environments.
- [Secrets](../.github/docs/secrets.md) — every secret the workflows read, in
  one table.
- [Android delivery](../.github/docs/android.md) — signing and Google Play setup.
- [iOS delivery](../.github/docs/ios.md) — signing and TestFlight setup.

## Module dependency rules

The rules live in [`AGENTS.md`](../AGENTS.md#dependencies) ("Dependencies" and
"Features inside a module"). `architecture.yaml` at the repository root
configures them, and the lints in
[`packages/project_lints`](../packages/project_lints/README.md) enforce them.
The analyzer checks `dependencies`, `dev_dependencies`, and
`dependency_overrides`; packages not listed under `architecture.yaml.modules`
are treated as external dependencies. The module generator
(`dart run tool/generation/create_feature_module.dart <module_name>`) registers
a new module in the workspace and in `architecture.yaml`.
