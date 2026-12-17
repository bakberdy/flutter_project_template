# Project Documentation

## Start a project from this template

The per-flavor app identity (name, bundle id, icons, splash) lives in
`config/brand/client/<flavor>/`; see [`config/brand/README.md`](../config/brand/README.md).
Per-app build settings live in `config/env/<app>/`. Both are plain files that
are read directly; there is no bootstrap tool.

## Agent Guidelines

- [Failure handling](agent-guidelines/failure-handling.md) — failure ownership,
  backend and field errors, message rules, and presentation boundaries.
- [Session navigation](agent-guidelines/session-navigation.md) — logout,
  account-state navigation events, and opening sign-in, registration and the
  deletion notice.

## Architecture

- [Workspace structure](architecture/workspace_structure.md) — locations of
  applications, modules, and technical packages.
- [Feature modules](architecture/feature-module-structure.md) — canonical
  `common` and internal feature structure, layers, dependencies,
  configuration, DI, routing, public API, and module acceptance criteria.

## Delivery

- [Tag-driven releases](../.github/docs/releases.md) — the shared tag naming
  convention and the separate Admin and Client release pipelines.
- [Android delivery](../.github/docs/android.md) — Client Android signing and
  Google Play setup.
- [iOS delivery](../.github/docs/ios.md) — Client iOS signing and TestFlight
  setup.

## Module dependency rules

Local module dependency rules are configured in the repository-root
`architecture.yaml`.

- Business modules may depend only on `core`, `design_system`, and `shared`.
- Feature-to-feature dependencies are forbidden.
- `core` and `design_system` do not depend on local modules.
- `shared` may depend only on `core` and `design_system`.
- Applications compose business modules through their public APIs.

The analyzer checks `dependencies`, `dev_dependencies`, and
`dependency_overrides`. Packages not listed under `architecture.yaml.modules`
are treated as external dependencies.

Run analysis from the repository root:

```bash
dart analyze
```

When adding a business module:

1. Add it to the root workspace.
2. Add its name and path under `architecture.yaml.modules`.
3. Add it to the `features` group.
4. Allow only the `core`, `ui`, and `shared` groups.
