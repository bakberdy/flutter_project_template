# Specification: a minimal app and one vocabulary

The decisions about in-memory repositories, about what the route guard reads and
about `common/` no longer apply. [`AGENTS.md`](../../AGENTS.md) says where state
and code live now.

This plan makes `apps/client_app` hold only app-level code and brings every
package down to one small set of concepts. It lists the decisions behind it,
the gaps in the code and the work that closes each one. It adds no rule by
itself: every rule it names is written into [`AGENTS.md`](../../AGENTS.md) by
WP1, and `AGENTS.md` is the authority afterwards.

It continues [`rules-compliance.md`](rules-compliance.md). Where it changes
one of that plan's decisions (D1, D2), it says so.

## Baseline

- **Audited revision:** `main` at `17b053f`, plus the rule "no component
  depends on another of its own kind" (`86016bc`).
- **Method:** by reading the code and searching it. Read in full: `AGENTS.md`,
  `session-navigation.md`, `rules-compliance.md`, the app's `session_module`,
  `session_scope` and route guard, `NavigationController`, and the file lists
  of every module. Read at an earlier revision (`a0031bd`) only: the bodies of
  the two app coordinators, `PendingIntentCoordinator` and
  `AccountStateCoordinator`. Not read: `guest_access`, `RouteEntryInputGate`,
  `IncomingLinks`, the phone verification gate and the twelve use cases of WP8.
  Each work package starts by reading what it changes.
- **Checks:** none ran. WP0 runs them.

## Progress

| Package | State |
| --- | --- |
| Decisions | Done: S1 to S15 are settled; WP1 writes them into `AGENTS.md` |
| WP0 to WP10 | Done: merged in order WP0, WP1, WP3, WP4, WP2, WP6, WP5, WP7 (with `NavigationBloc`), WP8, then WP9 and WP10 together. The acceptance results are listed below |

## Goal

- `apps/client_app` holds only what must know several modules or controls the
  whole app: bootstrap, root DI, the root router and its guard, the scopes,
  localization and theme. It holds no module logic.
- Every package uses one vocabulary: entity, failure, repository, data source,
  model, use case, Bloc (with events and state), screen, widget, scope, DI
  module, route and path class. Nothing is named or shaped as a coordinator,
  contract, holder, service, store, gate, hook, tracker, registry, reader,
  writer,
  resolver or gateway.

## Decisions

### Set at the start

| # | Decision |
| --- | --- |
| S1 | The app holds only app-level code (see "Goal"). |
| S2 | One vocabulary (see "Goal"). Session logic that today sits in coordinators is split: the decision in use cases, the state in a Bloc, the execution in a listener widget. The state is a phase (what is true), never a command (what to do). |
| S3 | A route guard takes only closures and values (primitives, enums, entities) through its constructor. It never receives a Bloc, use case, repository or any other object with behaviour. |
| S4 | The app's own DI goes through injectable annotations, like every module. No hand-written `registerSessionObjects`. |
| S5 | A feature of `shared` imports no other feature of `shared`. What several of them need lives in `shared/lib/src/common/`. `core` and `design_system` stay allowed. |
| S6 | No component depends on another of its own kind (Bloc, use case, repository, data source). Already in `AGENTS.md`. |

### Settled against `main`

S7 to S9 exist because `main` already decided the same questions
(`rules-compliance.md` D1 and D2), after S2 was discussed on an older
revision. Each was decided as below.

| # | Question | On `main` today | Decision |
| --- | --- | --- | --- |
| S7 | Where does state that the whole app reads live, if nothing is a holder? | A domain holder (`CurrentUserHolder`, `AccountRestrictionHolder`), and "a Bloc is never a singleton" | Keep D1's design and make each holder a repository: interface in `domain/repositories/`, in-memory implementation in `data/repositories/`. No Bloc becomes a singleton. The current user is not a repository of its own: it is a cache inside the user repository, saved on the device, written each time a user is loaded and emptied at a log-out. Use cases read it and watch it; `UserBloc` follows it and the guard's closures read it (S8). |
| S8 | What do the guard's closures read? An earlier answer was "the state of a Bloc". | `WatchCurrentUserUseCase().current`, because no app-wide Bloc exists | The closures call use cases. Reading a Bloc would need a singleton Bloc, which S7 rules out. |
| S9 | Is there one app-wide `UserBloc` with the user in its state? | `CurrentUserBloc` in `client_profile`, created per widget, follows the holder; `SessionScope` provides one to the shell | Yes: one `UserBloc` for the app, with the user in its state. It is never a singleton: `SessionScope` creates it once and provides it above the app, and every screen reads it from the context. It follows the user repository of S7, which the guard reads through use cases (S8). So that every module can read it, the `current_user` feature moves from `client_profile` to `shared` (WP6). |
| S10 | Is "service" part of the vocabulary? `NavigationController` is "a service, not a Bloc" (D2), and `AGENTS.md` names domain and data services. | Used: `NavigationController`, `SignOutHooks`, `NotificationTargetResolver`, and eight files under `data/services/` | No. Nothing outside the vocabulary of "Goal" is used. Each service becomes a repository, a data source, a Bloc or a callback (WP2, S14). This reverses D2. |
| S11 | Where does the session feature live? | The app (`src/session/`) and `client_profile` (`account_status/presentation/coordinators/`) | `client_profile`, as a feature `session`. It needs the current user, which `shared` may not import. |
| S12 | Where does the Home tab go? | `apps/client_app/lib/src/shell/home_tab_screen.dart`, an empty-state screen | A new module `client_home`, made with `create_feature_module.dart`, as the place a real Home starts from. |
| S13 | May several screens share one Bloc? | `AGENTS.md`: "belongs to one screen or one self-contained widget"; five Blocs are provided above the app by scopes | No. A Bloc serves one screen or one self-contained widget and is never a singleton. One module may provide a Bloc in a tab route for the pages of that tab. The only Blocs provided above the app are the navigation Bloc (S14), `UserBloc`, `SessionBloc`, and the four scope Blocs of S15: `ThemeBloc`, `LocaleBloc`, `MaintenanceBloc` and `AppUpdateBloc`. |
| S14 | S13 names a navigation Bloc, but `main` has none: `CoreNavigationBloc` became the `NavigationController` service (D2). | `shared` `navigation/domain/contracts/navigation_controller.dart`, `domain/entities/navigation_command.dart`, `presentation/navigation/navigation_listener.dart` | `navigation/presentation/blocs/navigation/` (`NavigationBloc`, events, state) and the listener widget (S14) |
| S15 | Four more Blocs are provided above the app by scope widgets. Are they allowed? | `ThemeBloc` (`app_theme_scope.dart`) and `LocaleBloc` (`locale_scope.dart`) are also read by one settings screen each, and `LocaleBloc` by `app.dart`. `MaintenanceBloc` and `AppUpdateBloc` are read by the banner and overlay widgets of their own feature. | Yes: all four are exceptions to S13 and stay as they are. Their scope creates and provides each one; none is a singleton. |

## Work packages

The order is WP0, WP1, WP3, WP4, WP2, then WP5 to WP10: pending intent
first, then the coordinators and the renames. WP5 needs the use cases of WP3
and WP4. WP3 and WP4 use the new names for what they touch, and WP2 renames
the rest.

Each work package is its own branch and pull request, checked and merged
before the next one starts.

### WP0: Baseline checks

1. Install the Flutter version in `.fvmrc`.
2. Run `dart analyze`, `make check`,
   `dart run tool/validation/check_leftovers.dart`,
   `./tool/scripts/run_all_tests.sh` and `dart test test/tool` on `main`.
3. Record every failure here.

**Done when:** the results are recorded.

#### Results

Base: `claude/loving-cori-dql060` at `5c63684`, Flutter 3.50.0 (Dart 3.14.0),
Linux x64, run as root. Result: **no check fails.** Every failure list below
is empty.

**Install the SDK (51 s; `fvm` is not available).**

```sh
git clone --depth 1 -b 3.50.0 https://github.com/flutter/flutter.git ~/flutter
export PATH="$HOME/flutter/bin:$PATH"
flutter --version                 # downloads the Dart SDK and builds the tool
flutter pub get                   # 34 s
(cd packages/project_lints && dart pub get)
```

- The `project_lints` step is required: the package is resolved outside the
  workspace (see its README). Without it `dart analyze` reports 440 issues, 347
  of them errors in `packages/project_lints` (`uri_does_not_exist`,
  `undefined_class`); with it, 20 infos and no error.
- The Flutter tool warns about running as root; the warning is harmless.
- `make check` calls `fvm`. Without it run `make DART=dart FLUTTER=flutter
  check`; CI does the same. `run_all_tests.sh` uses `flutter` and `dart` from
  the PATH by itself.

| Check | Command | Result | Time |
| --- | --- | --- | --- |
| Analyze | `dart analyze` | Pass: exit 0, 20 infos, no error or warning | 1 m 49 s |
| Validators | `make DART=dart FLUTTER=flutter check` | Pass | 6 s |
| Leftovers | `dart run tool/validation/check_leftovers.dart` | Pass | 1 s |
| All package tests | `./tool/scripts/run_all_tests.sh` | Pass: all 11 suites | 10 m 43 s |
| Repository tools | `dart test test/tool` | Pass: 167 tests | 4 m 44 s |

- The full test run took **10 m 43 s** wall clock (19 m user time). `dart test
  test/tool` ran at the same time and so took longer than it would alone, and
  the generated-module pipeline test dominates it.
- The 11 suites: `apps/client_app`, `apps/widgetbook`, `modules/client_auth`,
  `client_notifications`, `client_preferences`, `client_profile`, `core`,
  `design_system`, `shared`, `config/brand` and `packages/project_lints`.

**Analyzer infos on the base (none fails the check).** The "Work package"
column is a suggestion: the package that rewrites the file can clear the info.

| Infos | Where | Rule | Work package |
| --- | --- | --- | --- |
| 5 | `modules/shared` (`entities/user_status.dart`, `entities/account_restriction.dart`, `contracts/phone_verification_gate.dart`, `contracts/registration_token_holder.dart`, `widgets/screen_return_listener.dart`) | `lines_longer_than_80_chars` | WP2 or WP3, whichever rewrites the file |
| 8 | `packages/client_test_support/lib/src/core/sample/sample_world.dart` | `prefer_initializing_formals` | Whichever package rewrites `SampleWorld` |
| 1 | `apps/client_app/test/ios/ios_permission_texts_test.dart` | `lines_longer_than_80_chars` | None; leave |
| 1 | `apps/client_app/test/di/connect_backend_example_test.dart` | `cascade_invocations` | None; leave |
| 5 | `tool/validation/check_brand.dart` | `unreachable_from_main`, `prefer_constructors_over_static_methods`, `prefer_foreach` | WP1 if it edits the validator, else none |

Not run: golden updates (Linux compares goldens, so the goldens passed as
committed), release and device builds, `build_runner` and `gen-l10n`.

### WP1: Rules and checks

- **`AGENTS.md`:**
  - "Apps": state the goal (S1).
  - "Layers": name the vocabulary (S2) and where each concept lives. Remove
    "contracts" from the domain list and from "UI component placement"
    ("trackers, gates and hooks in `domain/contracts/`").
  - "Use cases": replace "in-memory holders such as `AccountRestrictionHolder`"
    with in-memory repositories (S7).
  - "Blocs": the Bloc scope rule (S13), in place of "belongs to one screen or
    one self-contained widget and is never a singleton". Replace "lives in a domain holder" with "lives in an in-memory
    repository" (S7).
  - "DI and routing": the guard rule (S3 and S8) and the app DI rule (S4).
  - "UI component placement": the `shared` feature rule (S5).
  - "Navigation": `NavigationBloc` replaces `NavigationController` (S14).
  - "Blocs": a Bloc may take several use cases, one for each handler. It
    never coordinates them: a handler does not call one use case after
    another, pass the result of one to another, or choose between them. That
    work belongs in a use case.
  - "Blocs": `NavigationBloc` is the one exception: its handlers call no use
    case and only pass navigation and session commands on (S14).
  - "Layers" and the structure guide: remove "services" from the domain and
    data layers (S10).
- **`docs/agent-guidelines/session-navigation.md`:** rewritten by WP4; it names
  the four coordinators today.
- **`docs/architecture/feature-module-structure.md`:** drop the folders the
  vocabulary no longer has.
- **Lints and tests:**
  - Extend `bloc_dependencies_rule` or add a rule for S6: a use case takes no
    use case, a repository no repository, a data source no data source.
  - `test/tool/validation/architecture_features_test.dart`: every feature of
    `shared` declares `[]` (S5).
  - A validator rejects the folder names `contracts`, `coordinators`,
    `gateways`, `storage`, `readers` and `services` under `lib/`, and the class-name
    suffixes of "Goal".

**As built.** Every check exists with unit tests and ships off or report
only, because `main` still breaks it:

| Check | Off by default; how it is switched on | Enabled by |
| --- | --- | --- |
| Lint `no_same_kind_dependency` (S6, in `project_lints`) | Not listed in `analysis_options.yaml`; add `no_same_kind_dependency: error` | WP8 |
| `architecture_features_test.dart`: every feature of `shared` declares `[]` (S5) | Skipped; set `_enforceSharedFeatureIndependence` to true | WP3 (it clears `guest_access`) |
| `tool/validation/check_vocabulary.dart` (folders and class suffixes) | Reports and exits 0; add `--strict` to `make check` | WP6 (the last of WP2, WP3, WP4 and WP6 has landed) |
| `tool/validation/check_bloc_providers.dart` (S13, S15) | Reports and exits 0; add `--strict` to `make check` | WP10 |

The Bloc provider check finds one gap on `main`: `session_scope.dart` provides
`CurrentUserBloc`, which WP6 renames `UserBloc`.

**Done when:** the rules are in `AGENTS.md` and the new checks fail on `main`
exactly where WP2 to WP8 list a gap.

### WP2: Repositories and data sources in place of holders, stores, services and gateways

Renames and moves only; no behaviour changes.

| Today | Becomes |
| --- | --- |
| `client_profile` `current_user/domain/contracts/current_user_holder.dart`, `data/storage/in_memory_current_user_holder.dart` | Removed. The user repository caches the user it loads: its implementation writes the cache on every load and empties it on log-out, and its interface exposes the cached user and its stream (S7). The cache is saved on the device (WP6). An ended session does not empty it, so the stale user stays shown until the next load |
| `shared` `auth/domain/contracts/account_restriction_holder.dart`; `client_profile` `account_status/data/storage/in_memory_account_restriction_holder.dart` | `shared` `common/domain/repositories/account_restriction_repository.dart`; the implementation in `client_profile` `account_status/data/repositories/` |
| `shared` `auth/domain/contracts/registration_token_holder.dart`; `client_auth` `common/data/storage/in_memory_registration_token_holder.dart` | Wholly in `client_auth`: `common/domain/{entities,repositories}/`, `common/data/repositories/` (confirm that only `client_auth` uses it) |
| `client_preferences` `app_language/domain/contracts/app_language_holder.dart`, `data/storage/in_memory_app_language_holder.dart` | `app_language/domain/repositories/`, `data/repositories/` |
| `client_auth` `app_update/domain/repositories/app_update_dismissal_store.dart`, `data/storage/local_app_update_dismissal_store.dart`, `maintenance/data/storage/local_maintenance_dismissal_store.dart` | `*_dismissal_repository.dart`, implementations in `data/repositories/` |
| `client_notifications` `push_permission/domain/repositories/push_prompt_store.dart`, `data/repositories/local_push_prompt_store.dart` | `push_prompt_repository.dart`, `push_prompt_repository_impl.dart` |
| `client_profile` `common/domain/data_export_id_store.dart`, `common/data/services/local_data_export_id_store.dart` | `common/domain/repositories/data_export_id_repository.dart`, `common/data/repositories/` |
| `client_notifications` `common/domain/gateways/push_gateway.dart`, `common/data/gateways/{firebase_push_gateway,unavailable_push_gateway}.dart` | `common/domain/repositories/push_repository.dart`, `common/data/repositories/` |
| `client_notifications` `common/data/gateways/{firebase_push_setup,firebase_background_message_handler}.dart` | `common/data/datasources/` |
| `client_notifications` `push_token/domain/contracts/device_locale_reader.dart`, `data/gateways/platform_device_locale_reader.dart` | A data source in `push_token/data/datasources/` |
| `shared` `notifications/domain/contracts/notification_unread_tracker.dart` | A repository with a stream in `client_notifications` `notification_badge`; the app shows the module's badge widget (confirm how `main_navigation_screen.dart` reads it) |
| `shared` `navigation/domain/contracts/navigation_controller.dart` | `navigation/domain/services/` (S10) |
| `shared` `auth/domain/contracts/sign_out_hooks.dart` | Removed. `SessionScope` passes a `beforeSignOut` callback that runs the push-token removal of `client_notifications` before the log-out (WP4) |
| `client_notifications` `common/domain/contracts/{notification_target_resolver,default_notification_target_resolver}.dart` | Removed. The use cases return the target, and the module's widgets take a `pathForTarget` callback from the app |

The files under `data/services/` (S10). Read each first; the target below is
the expected one:

| Today | Becomes |
| --- | --- |
| `client_profile` `common/data/services/{env_support_contact_source,url_launcher_external_link_launcher,device_local_account_data}.dart` | Data sources or repository implementations |
| `client_profile` `profile_photos/data/services/{image_picker_photo_selector,app_settings_opener_impl}.dart` | Data sources |
| `client_auth` `app_update/data/services/url_launcher_store_opener.dart` | A data source |
| `client_preferences` `common/data/services/interface_language_sync_impl.dart` | A repository implementation |

Left for later packages: `pending_intent_store` (WP3), `account_deletion_handler`
(WP4), `current_user_reader` and `phone_verification_gate` (WP6).

Read first, then decide: `shared` `common/navigation/route_entry_input_gate.dart`.

**Done when:** no `contracts`, `gateways`, `storage`, `readers` or `services`
folder is
left except those of WP3, WP4 and WP6, and every test passes unchanged apart
from names.

**As built.**

- **Lint:** `either_contracts` exempts a contract with no asynchronous member
  (no `Future` or `FutureEither` among its abstract members): it does no I/O
  and cannot fail, so it keeps plain return types (getters, a `Stream` of
  values, a `void` write). One asynchronous member brings the rule back for
  the whole contract. The rule has a test and a note in the lint package's
  README. `SessionRepository` keeps the shape WP4 gave it.
- **In-memory repositories** (interface in `domain/repositories/`, `InMemory*`
  in `data/repositories/`): `AccountRestrictionRepository` (`shared`
  `common/domain/repositories/`, implementation in `client_profile`
  `account_status`), `RegistrationTokenRepository` (`client_auth`
  `common/`, with the `RegistrationToken` entity; only `client_auth` used it),
  `SelectedLanguageRepository` (`client_preferences` `app_language`; the name
  `AppLanguageRepository` was taken by the remote one), `CurrentUserRepository`
  and `NotificationUnreadRepository`.
- **Current user:** the holder is now `CurrentUserRepository`, an in-memory
  repository of its own in `client_profile` `current_user`, not a cache inside
  `UserProfileRepository` yet. Folding it into the user repository needs
  `CurrentUserState` out of the feature, and the device cache, so both are
  left to WP6 with the move of `current_user` to `shared`. `dispose` is a
  `void` on the interface so the container can still dispose it.
- **Stores and gateways:** `*DismissalRepository` (app update, maintenance),
  `PushPromptRepository`, `DataExportIdRepository`, `PushRepository`
  (`FirebasePushRepositoryImpl`, `UnavailablePushRepositoryImpl`), all implemented in
  `data/repositories/`. `FirebasePushSetupDataSource` and the background message handler
  are in `common/data/datasources/`.
- **Platform wrappers became a repository over a data source:**
  `AppStoreRepository` over `StoreLauncherDataSource` (`client_auth`),
  `PhotoSelectionRepository` over `PhotoPickerDataSource` and
  `AppSettingsRepository` over `AppSettingsDataSource` (`client_profile`
  `profile_photos`); the data source calls the plugin and throws, the
  repository maps the failure. `DeviceLocaleDataSource` (interface and
  `PlatformDeviceLocaleDataSource`) is read by `PushTokenRepositoryImpl`
  directly. `ExternalLinkRepository`, `SupportContactRepository`,
  `LocalAccountDataRepository` and `InterfaceLanguageRepository` are
  repository implementations that call the plugin or the platform themselves.
  `LocalAccountDataRepository` takes the restriction and export id
  repositories: a repository over repositories that WP8 (the same-kind lint)
  has to settle.
- **Unread count:** `NotificationUnreadRepository` is in `client_notifications`
  `common/` (the notification center, the push features and the badge all use
  it, so `notification_badge` alone is too narrow). The app reads it through
  the module's `NotificationsBadge` widget, which takes `signedIn` and a
  builder; the old `NotificationUnreadModule` is gone.
- **`NotificationTargetResolver` is gone.** `WatchPushOpensUseCase` and
  `OpenNotificationUseCase` return the `NotificationTarget`; `PushHost` and
  `NotificationCenterView` take a `pathForTarget` callback, which the app
  implements in `shell/notification_target_path.dart`. The barrel exports
  `NotificationTarget`.
- **`SignOutHooks` is gone.** `LogOutUseCase` takes `LogOutParams`, a record
  with an optional `beforeSignOut` callback that it runs first and waits for
  at most 5 seconds; `SessionScope` passes the removal of the push token
  (`UnregisterPushTokenUseCase`, exported by `client_notifications`). Behaviour
  difference: the deletion of an account no longer runs it (the session is
  already gone on the server, and the device token is replaced at the next
  sign-in), and `PushHost` no longer registers a hook.
- **`NavigationController`** moved to `navigation/domain/services/`, as the
  table says, so `shared` keeps a `services` folder until `NavigationBloc`
  replaces it (S14); the vocabulary check reports it until then.
- **`RouteEntryInputGate`** is `RouteEntryTransitions`
  (`common/navigation/route_entry_transitions.dart`): it holds which routes are
  still entering, and nothing else; it is no repository, so it is only renamed.
- **Left as the spec says:** `current_user_reader`, `phone_verification_gate`
  (WP6), and the `readers` folder of `client_profile` `current_user` with
  `HolderCurrentUserReader`. `core` keeps `lib/storage`, `lib/api/storage` and
  `lib/shared/services`; the table does not list them.
- **Tests:** the fakes of `client_test_support` follow the names
  (`FakePushRepository`, `FakeExternalLinkRepository`,
  `FakeAppStoreRepository`, `FakePhotoSelectionRepository`,
  `FakeAppSettingsRepository`, `FakeDeviceLocaleDataSource`). The sign-out
  hook tests are replaced by two tests of `beforeSignOut`. No golden image
  changed.

### WP3: Pending intent

Today the feature is split: use cases, the local store and
`PendingIntentCoordinator` in `client_auth`; the store contract and
`PendingActionRegistry` in `shared` `guest_access`; `PendingIntentWriter` in
`shared` `common/navigation`; `PendingTabSelection` in the app.

- **Domain to `shared/lib/src/common/`:** the `PendingIntent` entities, the
  failure, `PendingIntentRepository` (from `pending_intent_store.dart`) and the
  three use cases. The guest walls of `guest_access` and the new feature both
  need them, so `common` is their place (S5). The implementation goes to
  `common/data/repositories/pending_intent_repository_impl.dart`.
- **Presentation to `shared/features/pending_intent/`:** a
  `PendingIntentBloc`, created by its one widget (S13), and the `PendingIntentListener` widget, which shows the
  "Continue with …?" prompt. They replace `PendingIntentCoordinator`. Until
  WP4's `SessionListener` exists, the app reaches the listener through a
  `GlobalKey<PendingIntentListenerState>` in its container and calls
  `resume(user)`; the listener takes the known `actionTypes` too.
- **`PendingActionRegistry` and `PendingActionHandler` go.** The listener takes
  `actionLabel` and `onRunAction` callbacks from the app, and
  `ResolvePendingIntentUseCase` takes the known action types as a
  `Set<String>`.
- **`PendingIntentWriter` and `SavePendingIntentWriter` go.** The guard gets a
  `saveIntent` closure (WP5); the walls call the use case through their own
  `GuestWallBloc`, and `context.startSignIn` only opens the path.
  The save's two-second timeout moves into the repository implementation.
- **`PendingTabSelection` goes.** In WP3 the request is a
  `ValueNotifier<ClientMainTab?>` that the app registers under the name
  `requestedTab`; the shell takes it when it appears, and the session start
  and the listener write it. The work that adds `NavigationBloc` replaces it
  with this design: the requested tab is a field of the
  `NavigationBloc` state (S14), with the events `tabRequested(tab)` and
  `tabTaken()`. The shell reads it when it appears, selects the tab and adds
  `tabTaken()`, so a request made before the shell exists is kept.
- **`guest_access` stops importing `main_navigation`** (S5): what it needs
  moves to `common`.
- **`client_auth`:** the `pending_intent` feature is removed, with its four
  ARB strings moved to `shared`.

**Done when:** `client_auth` has no `pending_intent` folder, `guest_access`
declares `[]`, and the app's session tests pass.

### WP4: Session

Today: `SessionEndCoordinator` (310 lines) and `SessionStartCoordinator` (111
lines) in the app, `AccountStateCoordinator` in `client_profile`,
`AppAccountDeletionHandler` in the app with its contract in `shared`.

New feature `client_profile/lib/src/features/session/` (S11):

| Piece | Concept | What it does |
| --- | --- | --- |
| `SessionPhase` | Entity (sealed) | `active`, `starting`, `expiredPrompt`, `revokedNotice`, `reSigningIn`, `closing`, `endedSettling`, `deletionNoticePending`; each carries the stale user id where needed |
| `SessionRepository` | Repository, in memory | Holds the current phase and its stream (S7) |
| One use case per event | Use case | Reads the phase, decides the next one and stores it: session ended, prompt answered, notice acknowledged, flow closed, signed in, user changed, account state reported, deletion requested |
| `WatchSessionPhaseUseCase` | Use case | The current phase and its changes; the guard's `sessionEnded` closure reads it |
| `SessionBloc` | Bloc | Follows the phase, as `UserBloc` follows the user. Created once by `SessionScope` and provided above the app, never a singleton (S9) |
| `SessionListener` | Widget | Sits below the root navigator. Shows the dialog of a phase, opens `/sign-in` by path, reports answers as events, and calls the app's callbacks |

- **Use cases take primitives.** The user id and the load status come in as
  parameters from `SessionScope`, so no use case takes another (S6). This
  holds wherever `current_user` lives.
- **Callbacks the app passes to `SessionListener`:** `closeFlows`, `closePages`,
  `resumeIntent`, `selectTab`. Reloading the user goes through
  `RefreshCurrentUserUseCase`.
- **Router mechanics stay in the app.** Watching the root stack for "the flow
  closed without a sign-in" (`AuthFlowRoutes`) is part of `SessionScope`, which
  reports it as an event.
- **`AccountDeletionHandler` goes.** `NavigationBloc` gets an
  `accountDeletionRequested(dueOn)` event; it already carries the session
  commands of screens. `SessionScope` passes it to the session use case, which
  clears the tokens through `SessionRepository`.
- **Dialog strings** move from the app's ARB files to `client_profile`'s.
- **`session-navigation.md`** is rewritten around phases, with the same
  behaviour.

Removed: `session_end_coordinator.dart`, `session_start_coordinator.dart`,
`app_account_deletion_handler.dart`,
`account_status/presentation/coordinators/`,
`shared` `auth/domain/contracts/account_deletion_handler.dart`.

Two steps, each its own pull request: first the coordinators call the new use
cases with no behaviour change; then the Bloc and the listener replace the
coordinators.

**Done when:** no class is named `*Coordinator`, the phase rules are covered by
use-case tests without a router, and the app's session tests pass unchanged.

**As built.** Both steps landed in one pull request. The feature is
`client_profile/lib/src/features/session/` (declared in `architecture.yaml` as
`session: [current_user]`); `docs/agent-guidelines/session-navigation.md` is
rewritten around the phases.

- **Phases** (`SessionPhase`, sealed, in `Equatable` form) are the eight of the
  table, with a little data so the listener never decides anything:
  `SessionStarting(load)` and `SessionClosing(staleUserId, accountChange)` carry
  the answer of the reload they asked for, `SessionReSigningIn` carries
  `pushEnded` (the push of `/sign-in` ended), and
  `SessionDeletionNoticePending(dueOn, userSettled)` carries whether the guest
  loaded. `sessionEnded` is true for the five phases that hold a stale user id.
- **`SessionRepository`** (in memory) exposes `phase` and `changes` as abstract
  final fields, `hold` returning `Either` and `clearTokens` returning
  `FutureEither`: the `either_contracts` lint cannot be silenced with an
  `// ignore` (plugin diagnostics ignore it) and has no exemption for the
  in-memory repository that `AGENTS.md` allows, so the interface is shaped to
  pass it. A lint exemption would let it keep plain return types. WP2 meets the
  same gap for the holders it turns into repositories.
- **Use cases:** `ReportSessionEnded`, `AnswerSessionPrompt`,
  `AcknowledgeSessionNotice`, `CloseSessionFlow`, `EndSignInPush`,
  `StartSession` (the sign-in event), `ChangeSessionUser` (the user-changed
  event, plus the answer to the reload a phase asked for, `reloaded: true`),
  `ReportAccountState`, `RequestAccountDeletion` and `WatchSessionPhase`. Those
  that may ask for a reload of the user return how many (0 or 1);
  `SessionBloc` adds it to `SessionState.userReloads`, and the listener
  reloads once per increase. `HoldAccountRestrictionUseCase` is folded into
  `ReportAccountState` (it took `WatchCurrentUserUseCase`; the shown user comes
  in as primitives now).
- **`SessionListener`** (in `client_profile`, built in `AppOverlays` inside the
  `PendingIntentListener`) takes `navigatorKey`, `openPath`, `closeFlows`,
  `flowLeft`, `closePages`, `resumeIntent` and `selectTab` (nullable: null
  drops a waiting request) and an optional `onError`. Two callbacks beyond the
  four of the table: `openPath` (the listener opens `/sign-in` and the deletion
  notice by path through the root router) and `flowLeft` (the wait for a removed
  route to leave, kept between `selectTab(home)` and `resumeIntent`). The
  previous account's intent is forgotten by the listener itself
  (`ClearPendingIntentUseCase` and `selectTab(null)`); the container closure
  `forgetIntent` is gone.
- **`SessionScope`** creates and closes the `SessionBloc`, reports the API
  layer's session ends and account states, the changes of the user, the
  `signedIn` and `deletionRequested` commands, and watches the root stack while
  a re-sign-in runs (`flowClosed`).
- **`NavigationController`** (`NavigationBloc` does not exist yet) gets
  `accountDeletionRequested(dueOn)` with an `AccountDeletionRequestedCommand`
  and a `NavigationListener.onAccountDeletionRequested` callback; the later
  `NavigationBloc` keeps the same event. `DeleteAccountScreen` calls it;
  `AccountDeletionHandler` and `RecordingAccountDeletionHandler` are gone
  (`ClientTestRouter.deletionsRequested` reads the recorded commands).
- **Guard:** `sessionEnded` reads `WatchSessionPhaseUseCase().current`;
  `SessionEndCoordinator` is no longer registered.
- **Strings:** the seven `sessionExpired*` and `sessionRevoked*` keys moved to
  `client_profile`'s ARB files (ru, kk, en); the app tests read them from
  `ClientProfileLocalizations`.
- **Removed:** `session_end_coordinator.dart`, `session_start_coordinator.dart`,
  `app_account_deletion_handler.dart`, `account_state_coordinator.dart`,
  `hold_account_restriction_use_case.dart` and `AccountDeletionHandler`, with
  their tests; the use-case, repository, Bloc and listener tests replace them.
- **Behaviour differences:** none intended. The old one-refresh-at-a-time
  guard of the account state coordinator is gone because every refresh cancels
  the load before it. A pending deletion notice gives up after 15 seconds as
  before, and a session end that arrives while a sign-in is starting reloads
  the user instead of opening a prompt.

### WP5: App DI and the guard

- `apps/client_app/lib/di/app_session_module.dart`: an injectable `@module`
  that builds the guard, the router, `IncomingLinks` and what else
  `registerSessionObjects` registers today. `session_module.dart` and the call
  in `di.dart` go.
- `ClientAppRouteGuard` takes only closures and values (S3):

  | Parameter | Type | Calls (S8) |
  | --- | --- | --- |
  | `isSignedIn` | `bool Function()` | `WatchCurrentUserUseCase` |
  | `isPhoneVerified` | `bool Function()` | `WatchCurrentUserUseCase` |
  | `accountStatus` | `UserStatus? Function()` | `WatchCurrentUserUseCase` |
  | `sessionEnded` | `bool Function()` | `WatchSessionPhaseUseCase` |
  | `saveIntent` | `Future<void> Function(PendingIntent)` | `SavePendingIntentUseCase` |

- With WP4 done nothing below the guard needs the router, so the registration
  has no cycle and needs no lazy lookup through `sl`.
- Confirm with `build_runner` that a module method accepts
  `@LazySingleton(dispose: ...)`; otherwise use `@disposeMethod`.

**Done when:** the app registers nothing by hand and the guard's constructor
has no parameter of a class type with behaviour.

**As built.**

- **`AppSessionModule`** (`lib/di/app_session_module.dart`) is an
  injectable `@module`. It builds `ClientAppRouter` with its guard,
  `RouteEntryTransitions`, `IncomingLinks`, and the two objects WP3 left by
  hand: the `ValueNotifier<ClientMainTab?>` named `requestedTab`
  (`requestedTabName`) and the `GlobalKey<PendingIntentListenerState>`. Both
  are plain module getters, so nothing is registered by hand any more.
  `WatchCurrentUserUseCase`, `WatchSessionPhaseUseCase` and
  `SavePendingIntentUseCase` come in as method parameters, so the guard's
  closures need no `sl` lookup. The guard's constructor already took only
  closures; its tests are unchanged. WP7 removes `requestedTabName` with
  `NavigationController`.
- **`@LazySingleton(dispose: ...)` works on a module method** with a public
  top-level function (`disposeRouter`, `disposeRequestedTab`). A static
  method in the module class is read as a registration and fails the
  generator, and a private function cannot be named from the generated file.
- **The app is a micro package.** `lib/di/app_di.dart` carries
  `@InjectableInit.microPackage` and generates `ClientAppPackageModule`
  (`app_di.module.dart`), like every module. `configureDependencies` installs
  the module packages and then `ClientAppPackageModule` with one
  `GetItHelper`; `di.config.dart`, `session_module.dart` and
  `registerSessionObjects` are gone. The saved user is still resolved by
  `UserRepositoryImpl.create` when `SharedPackageModule` is installed, before
  the first route.
- **Tests.** `pumpClientApp(registerApp:)` takes a `FutureOr<void>
  Function(GetIt)`; `apps/client_app/test/support/register_app_objects.dart`
  installs `ClientAppPackageModule` over the fake environment and every app
  test passes it. `session_objects_test.dart` also checks that the module's
  objects are single instances.

### WP6: Current user access and phone verification

- **`User`, `UserStatus` and `AccountRestriction`** moved from `shared`
  `auth/domain/entities/` to `shared` `common/domain/entities/` in WP3:
  `current_user`, `auth` and `pending_intent` all need them, and a feature of
  `shared` imports no other (S5).
- **`current_user` moves to `shared`** (S9): the repository, the use cases,
  the remote data source interface with its model, and the Bloc, renamed
  `UserBloc`. `shared` gets its first remote data source, so it needs a
  `sharedRemoteDataSources` list that the app adds to `appRemoteDataSources`;
  the fake in `packages/client_test_support` and
  `docs/connect-your-backend.md` follow. `SessionScope` creates the one
  `UserBloc` and provides it; no other widget creates one.
- **The user cache is saved on the device.**
  - A local data source in `current_user/data/datasources/` stores the user
    as JSON through its model. The repository also keeps the value in memory,
    because the guard reads it synchronously.
  - At start the repository reads the saved user once, before the first
    route is decided. A storage failure counts as no saved user.
  - Written: after every successful load of the user.
  - Emptied: at a log-out, when a load answers that there is no session, and
    when an account deletion is requested. Another account signing in
    overwrites it.
  - **This changes behaviour at a cold start:** a person who was signed in
    sees the app at once with the saved user, not the splash, while the load
    runs. Until it ends the saved user may be out of date: a changed name, or
    an account restricted meanwhile. The load then corrects it, and the root
    stack follows.
  - The saved user is personal data on the device. Decide while implementing
    whether it goes to `SecureStorage` or `LocalStorage` of `core`; the
    recommendation is `SecureStorage`.
- **`CurrentUserReader`** (`shared` contract, `HolderCurrentUserReader` in
  `client_profile` `data/readers/`) goes. Its one reader,
  `settings_screen.dart` in `client_preferences`, reads `UserBloc`.
- **`CurrentViewerScope`** stays only if something still needs the user id
  without the Bloc; otherwise it goes too.
- **`PhoneVerificationGate`** (`shared` contract,
  `ClientPhoneVerificationGate` in `client_auth`, wired by the app) moves into
  `client_auth` `phone_verification` as a use case and a per-widget Bloc. Read
  the gate and its callers first; the shape is not designed yet.

**Done when:** `shared/features/auth/domain/contracts/` is gone.

**As built.**

- **`current_user` is a `shared` feature** (`features/current_user/`, listed
  in `architecture.yaml` as `current_user: []`): `UserRepository` and its
  implementation, `UserRemoteDataSource` with `AccountModel` (renamed from
  `UserProfileRemoteDataSource`; it still carries `logOut`), `UserLocalDataSource`,
  `CurrentUserState`, the use cases (`Get`, `Refresh`, `Watch`,
  `ClearCurrentUser`, moved unchanged apart from the repository type) and
  `UserBloc` (events `started`, `refreshRequested`). `sharedRemoteDataSources`
  holds `UserRemoteDataSource`; the app adds it to `appRemoteDataSources`,
  `SampleUserRemoteDataSource` in `client_test_support` answers it and
  `docs/connect-your-backend.md` mentions it. `shared` now builds `freezed`
  entities (its `build.yaml` generates them) and depends on `bloc_concurrency`.
- **One repository, with a lint refinement.** `UserRepository` holds the cache
  (`state`, `changes`, `isClosed`, `hold`, `dispose`) and does I/O
  (`hasSession`, `getCurrentUser`, `logOut`, `forgetSavedUser`, all `Either`).
  `either_contracts` exempts getters and `void` methods of any contract (the
  in-memory members), so a repository with I/O keeps a plain cache; every
  other member still returns `Either`. `AGENTS.md`, the lint README and the
  rule's test say so.
- **The saved user.** `UserLocalDataSource` stores it in `SecureStorage`
  (personal data) under `current_user`, as `AccountModel` JSON; an unreadable
  value is removed and reads as none. `UserRepositoryImpl.create` is a
  pre-resolved factory: the container reads the saved user once, before the
  first route, and a storage failure counts as no saved user. Written by
  `getCurrentUser` after the answer (a failed save is ignored). Emptied by
  `logOut`, by `GetCurrentUserUseCase` when there is no session, and by
  `RequestAccountDeletionUseCase`. The restriction details are not saved:
  the use cases add the held ones at the next load. The restored state has the
  user and an initial status, so `clientRoutesForUserState` opens the shell at
  once (a test pins it).
- **Behaviour change at a cold start** as described above: a signed-in person
  sees the shell with the saved user while the load runs; a failed load keeps
  that user (and `lastFailure`) instead of the splash with a retry.
- **`CurrentUserReader` and `CurrentViewerScope` are gone**, and with
  `CurrentViewerScope` the unused `ViewerChangeListener` that only read it.
  `settings_screen.dart` reads `UserBloc`. `SessionScope` creates the one
  `UserBloc` and no other widget does: `SignedInSwitch` moved to
  `client_profile` `profile_tab` and reads it from the context, and the test
  router of `client_test_support` provides it the same way.
- **Phone verification.** `PhoneVerificationGate` and
  `ClientPhoneVerificationGate` are gone; nothing outside tests called them.
  `client_auth` `phone_verification` gets `CheckPhoneVerifiedUseCase`
  (`PhoneVerificationCheck`: verified, signedOut, flowRequired, declined; it
  waits at most 5 s for a running load), `PhoneVerificationRequirementBloc`
  (a request checks, the closed flow reloads the user through the shared
  `RefreshCurrentUserUseCase`, a second request while the flow is open is
  ignored) and the self-contained widget `RequirePhoneVerification`
  (`builder(context, verify)`, `onVerified`, optional `onNotVerified`), which
  opens `ClientAuthPaths.phoneVerification` on the root router. The flow tests
  run through a host page with that widget; `client_test_support` lost the
  gate, its prompts and the `CurrentUserReader` provider.
- **`HolderCurrentUserReader` and the `readers` folder** went with the
  reader; `shared/features/auth/domain/` no longer exists.
- **Vocabulary check.** `check_vocabulary.dart` now reports one finding, the
  `services` folder of `shared` `navigation/domain/` (`NavigationController`,
  replaced by `NavigationBloc`, S14). `make check` keeps it report-only until
  that package lands; then add `--strict`. `AppVersionGate` is not flagged
  and stays.
- **Not changed:** no golden image. `LogOutUseCase`, `RefreshCurrentUserUseCase`
  and `ClearCurrentUserUseCase` still take use cases or each other (WP8).

### WP7: Tab screens and small widgets leave the app

| File | Goes to |
| --- | --- |
| `shell/home_tab_screen.dart` and its two ARB strings | `client_home` (S12) |
| `shell/notifications_tab_screen.dart` | `client_notifications`; it reads `UserBloc`, now in `shared` |
| `shell/page_width_limit.dart` | `shared` `common/presentation/widgets/`, if it needs only `design_system` |

Stay in the app: `main_navigation_screen.dart`, `client_main_navigation.dart`,
`app_overlays.dart`, `bottom_nav_visibility_observer.dart`, `splash_screen.dart`,
`root_navigation_screen.dart`, `client_root_route_resolver.dart`, `links/`.

**Done when:** every file left under `apps/client_app/lib/src/` imports two or
more modules or the root router.

**As built.**

- **`client_home`** was made with `create_feature_module.dart` (feature
  `home_tab`); the generator's placeholder data source, repository and use
  case were removed, because the Home tab needs no backend, so the module
  registers no remote data source. It holds `HomeTabScreen`, its two strings
  (ru, kk, en) and `ClientHomeRouter`, which carries the generated
  `HomeTabRoute` that the app router places in the tab shell. It is listed in
  `architecture.yaml`, the root workspace, the app `pubspec.yaml`, the app's
  `configureDependencies`, the app's localization delegates and
  `client_test_support` (delegates).
- **`NotificationsTabScreen`** moved to `client_notifications` as a feature of
  its own, `notifications_tab` (it combines `notification_center` and
  `push_permission`, declared in `architecture.yaml`). Those two features each
  got one public presentation file (`notification_center_presentation.dart`,
  `push_permission_presentation.dart`), and the module barrel no longer exports
  their widgets or `NotificationCenterBloc`. `pathForNotificationTarget` moved
  with the screen into the module (`notifications_tab/presentation/navigation/`)
  and the barrel exports it, so the app's `PushHost` still uses it.
- **`PageWidthLimit`** moved to `shared` `common/presentation/widgets/`, with its
  test; `main` later removed it (the tablet rail layout in `shared` centres the
  page itself), so it is gone.
- **`NavigationBloc` (S14)** replaces `NavigationController` in `shared`
  `navigation/presentation/blocs/navigation/`; the `services` folder is gone,
  so the vocabulary check is clean. Every command is an event (`openPath`,
  `pushPath`, `pop`, `authenticated`, `loggedOut`, `userRefreshRequested`,
  `accountDeletionRequested`) that its handler passes on by emitting a state
  with the command and a growing `commandCount`, so two equal commands in a row
  both reach the listener. `NavigationListener` is now a stateless
  `BlocListener` on the Bloc above it (`navigation/presentation/widgets/`).
  `requestedTab` is a field of the state with the events `tabRequested(tab)` and
  `tabTaken()`; the shell takes it when it appears (state at the first frame
  plus a listener) and adds `tabTaken()`. `AppSessionModule` lost
  `requestedTab` and `requestedTabName`.
- **`SessionScope`** gets the Bloc from the container (`@injectable`, never a
  singleton), provides it with `BlocProvider.value` and closes it. The screens
  of `client_auth` and `client_profile` add events through `context.read`.
- **`client_test_support`**: `RecordingNavigationBloc` replaces
  `RecordingNavigationController`; `ClientTestRouter.navigation.sent` keeps its
  meaning.
- **Checks:** `check_vocabulary.dart --strict` and
  `check_bloc_providers.dart --strict` are now in `make check` and in the
  repository checks workflow (both pass); `AGENTS.md`, `tool/README.md` and
  `docs/agent-guidelines/session-navigation.md` say so.
- **Not changed:** no golden image. What stays in `apps/client_app/lib/src/`
  is the list above.

### WP8: No use case takes a use case

Twelve use cases break S6:

| Use case | Takes |
| --- | --- |
| `client_preferences` `app_theme/load_user_theme` | `GetUserThemeUseCase`, `SetUserThemeUseCase` |
| `client_profile` `profile_tab/get_app_build_details` | `GetAppInfoUseCase` (`shared`) |
| `client_profile` `current_user/clear_current_user` | `RefreshCurrentUserUseCase` |
| `client_profile` `current_user/refresh_current_user` | `GetCurrentUserUseCase` |
| `client_profile` `sessions/revoke_other_sessions` | `RevokeSessionUseCase`, `GetSessionsUseCase` |
| `client_profile` `log_out/log_out` | `ClearCurrentUserUseCase` |
| `client_profile` `account_status/hold_account_restriction` | `WatchCurrentUserUseCase` |
| `client_profile` `data_export/download_data_export` | `OpenDataExportUseCase`, `LoadDataExportUseCase` |
| `client_auth` `phone_verification/resend_phone_verification_code` | `RequestPhoneVerificationCodeUseCase` |
| `client_auth` `maintenance/resolve_outage` | `LoadMaintenanceUseCase` |
| `client_notifications` `push_permission/enable_push` | `SyncPushTokenUseCase` |
| `client_notifications` `push_token/watch_push_token_rotation` | `SyncPushTokenUseCase` |

For each: call the repositories directly, or move the shared logic into the
repository. Four cross a feature boundary (`profile_tab`, `log_out`,
`account_status`, `push_permission`): a layer file exports no repository, so
the repository they share moves to the module's `common/domain/repositories/`.

**Done when:** the S6 lint of WP1 passes.

**As built.** `no_same_kind_dependency: error` is in `analysis_options.yaml`
and the whole workspace passes it. The lint found more than the twelve use
cases of the table, and each finding was settled by the rule above:

- **Use cases that call repositories now:** `LoadUserThemeUseCase`
  (`AppThemeRepository`), `GetAppBuildDetailsUseCase` (`DeviceInfoRepository`
  of `shared`, which the barrel already exported), `RevokeOtherSessionsUseCase`
  (`SessionsRepository`; a session that is already gone still counts as
  revoked), `ResendPhoneVerificationCodeUseCase`
  (`PhoneVerificationRepository`; it validates the phone and maps the answer
  itself), `DownloadDataExportUseCase` (`DataExportRepository` and
  `ExternalLinkRepository`; `OpenDataExportUseCase` is gone, nothing else
  used it), `EnablePushUseCase` and `WatchPushTokenRotationUseCase`
  (`PushRepository` and `PushTokenRepository`).
- **`ResolveOutageUseCase`** reads the window from the `MaintenanceStatus` it
  is given, which the Bloc fills from the last load, so it takes nothing.
- **Current user:** `GetCurrentUserUseCase` is folded into
  `RefreshCurrentUserUseCase`, which now takes `UserRepository` and
  `AccountRestrictionRepository`. The running load (its cancel token) lives in
  `UserRepository` (`loadToken`, `startLoad`, `endLoad`, `cancelLoad`), so
  `ClearCurrentUserUseCase` is gone: `LogOutUseCase` cancels the load and holds
  the signed-out state through the repository.
- **Repositories over repositories:** `AppLanguageRepositoryImpl` calls
  `SettingsDataSource` directly and `InterfaceLanguageRepository` is gone.
  `DataExportIdRepository` became `DataExportIdLocalDataSource`
  (`common/data/datasources`, plain methods that throw);
  `DataExportRepositoryImpl` and `LocalAccountDataRepositoryImpl` use it, and
  `SubmitAccountDeletionUseCase` clears the held restriction itself.
  `AuthSessionSupport` moved from `data/repositories` to `data/support`: it
  is a helper, not a repository.
- **Push token:** `PushTokenRepository`, its implementation and its data
  sources moved to `client_notifications` `common/` (two features use it), and
  `push_permission` no longer lists `push_token` in `architecture.yaml`.
- **Behaviour notes:** the analytics events the removed inner use cases sent
  are kept where the work now happens, except the set-theme event of the first
  load and the app-info event of `GetAppBuildDetailsUseCase`, which no longer
  have an inner use case to send them; a failed revoke in "sign out other
  devices" is tracked once (`revoke_others`) instead of twice; a deletion
  clears the held restriction even when the device cannot clear the tokens.
- No golden image changed.

### WP9: Tests and documents

- Update the fakes in `packages/client_test_support` and the tests that name
  a removed class.
- Update `docs/connect-your-backend.md` and `tool/README.md` where they name
  one.
- Run `./tool/scripts/run_all_tests.sh` and `dart test test/tool`: the change
  touches `core`'s users, `shared` and root configuration.

### WP10: No Bloc above several screens

- Check every `BlocProvider` against S13 and S15. Found so far: the
  confirm sheets of `delete_account` and `sessions` reuse their own screen's
  Bloc with `BlocProvider.value`, which S13 allows.
- Add a test or lint that lists the Blocs provided outside a screen, a
  self-contained widget or a tab route, and allows only S13's exceptions.

**Done when:** the check passes.

## Acceptance criteria

- [ ] S1 to S15 are written into `AGENTS.md`.
- [ ] No Bloc is provided above several screens except those S13 and S15
      name.
- [ ] `dart analyze`, `make check`, every package's tests and
      `dart test test/tool` pass.
- [ ] No folder under `lib/` is named `contracts`, `coordinators`, `gateways`,
      `storage`, `readers` or `services`, and no class carries a suffix "Goal"
      rules out.
- [ ] `apps/client_app` registers its objects through injectable only.
- [ ] `ClientAppRouteGuard` takes closures and values only.
- [ ] Every feature of `shared` declares `[]` in `architecture.yaml`.
- [ ] No Bloc, use case, repository or data source takes another of its kind.
- [ ] No file under `apps/client_app/lib/src/` needs only one module.
- [ ] The app's session tests pass with the same expectations as before,
      except those of a cold start, which expect the saved user.

### Acceptance result

Checked on the branch of WP9 and WP10 with Flutter 3.50.0.

| Criterion | Result | Evidence |
| --- | --- | --- |
| S1 to S15 are written into `AGENTS.md` | Met, by reading | The rules S1 to S6 and S13 to S15 are in "Apps", "Features inside a module", "Feature architecture" (use cases, Blocs, data sources, DI) and "Navigation"; S7 to S12 are placement decisions and appear as their outcome (the user repository cache, no service in the vocabulary, `UserBloc` and `SessionBloc` in the list of app-level Blocs). Not covered by a command. |
| No Bloc is provided above several screens except S13 and S15 | Met | `dart run tool/validation/check_bloc_providers.dart --strict` prints "Every Bloc is provided where a Bloc may be." Its allowed list is exactly `NavigationBloc`, `UserBloc`, `SessionBloc`, `ThemeBloc`, `LocaleBloc`, `MaintenanceBloc`, `AppUpdateBloc`. WP10 closed one gap: `BlocProvider.value` in a scope or the app is now held to the same list when the call names the Bloc (sheets may still hand on their screen's Bloc). `dart test test/tool/validation/check_bloc_providers_test.dart`: 8 tests pass. |
| `dart analyze`, `make check`, every package's tests and `dart test test/tool` pass | Met | `dart analyze`: no errors or warnings; the remaining infos are formatting and style hints that were there before (line length, directive order, `check_brand.dart`). `make DART=dart FLUTTER=flutter check`: every validator passes. `./tool/scripts/run_all_tests.sh`: "All test suites passed." `dart test test/tool`: 181 passed, 1 skipped. |
| No folder under `lib/` named `contracts`, `coordinators`, `gateways`, `storage`, `readers` or `services`, and no class suffix the goal rules out | Met for apps and modules | `check_vocabulary.dart --strict` passes inside `make check`. `modules/core` (`lib/storage`, `lib/api/storage`, `lib/shared/services`) and `modules/design_system` are skipped by the validator because their internals are out of scope. |
| `apps/client_app` registers its objects through injectable only | Met | `grep` for `registerSingleton`, `registerFactory`, `registerLazy` and `registerSessionObjects` in `apps/client_app/lib` finds only `di/connect_backend_example.dart`, the documented example that a backend author copies (`docs/connect-your-backend.md`); nothing in the app calls it. The app's own objects come from `@module` classes (`app_di.dart`, `app_session_module.dart`). |
| `ClientAppRouteGuard` takes closures and values only | Met | Its constructor takes `isSignedIn`, `isPhoneVerified`, `saveIntent`, `accountStatus`, `sessionEnded` and `nextFrame`, all closures. |
| Every feature of `shared` declares `[]` in `architecture.yaml` | Met | The nine features of `shared` (`app_info` to `preferences`) all declare `[]`; `test/tool/validation/architecture_features_test.dart` passes. |
| No Bloc, use case, repository or data source takes another of its kind | Met | The S6 lints run inside `dart analyze` and report nothing; the package tests pass. |
| No file under `apps/client_app/lib/src/` needs only one module | Met | Every file imports either no feature module, or several, or the app's own router (`root_navigation_screen.dart` and `client_root_route_resolver.dart` choose between routes of the whole app, which is app-level). |
| The app's session tests pass with the same expectations as before, except the cold start | Met | `apps/client_app` tests pass in `run_all_tests.sh`. |

WP9 changes: the stale data source path in `README.md` and
`docs/connect-your-backend.md` (it moved to `common/data/datasources/`), the
missing example test in `packages/client_test_support/README.md`, "contract"
for a repository or data source interface in the lint and test-support
READMEs, and two test mocks named `_MockStore`.

## Out of scope

- New behaviour: every session, sign-in and pending-intent flow works as it
  does today, except the cold start with a saved user (WP6).
- `modules/core` and `modules/design_system` internals.
- Names that only sound like a removed concept and are something else: the
  `AppVersionGate`, `LanguageSelection` and `ThemeSelection` entities,
  `ui_failure_handler_mixin.dart`, `supported_locale_resolver.dart`,
  `client_root_route_resolver.dart`.
- Golden images, regenerated with the `Update Goldens` workflow where a move
  changes them.
