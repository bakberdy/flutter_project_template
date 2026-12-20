# Specification: bring the codebase in line with AGENTS.md

This plan lists every gap between the code and the rules in
[`AGENTS.md`](../../AGENTS.md), and the work that closes each one. It adds no
rule: where it says what a rule requires, `AGENTS.md` is the authority. When
every work package below is done and the acceptance criteria hold, the
codebase follows the rules completely.

## Baseline

- **Audited revision:** `main` at `a0031bd` (after the rules change).
- **Method:** by reading the code and searching it. Three separate audits
  covered the 28 Blocs and the presentation code of every module and the app.
- **Checks:** WP0 ran them on Flutter 3.50.0 (the version in `.fvmrc`); the
  results are under WP0.

Line numbers below refer to the audited revision.

## Progress

| Package | State |
| --- | --- |
| Decisions | Done: each takes its recommendation and is written into `AGENTS.md` |
| WP0 | Done |
| WP1 | Done, except `--depends-on` (dropped, see WP1) |
| WP2 | Done: every module is split into one-job features (D1 and D2 included) |
| WP3 | Done: no Cubit is left and every Bloc holds one `ButtonStatus` per button. The items marked WP4 in its table (`FieldState`, per-row buttons, splits in widgets) are left to WP4 |
| WP4 | Done: widgets render the `StateStatus`, `FieldState` and `ButtonStatus` values of their Blocs; the root stack's session history lives in `CurrentUserState` |
| WP5 | Done: paths come from the path classes, settings and the photo access page open by path, and the declarative root stack keeps its route objects (D2) |
| WP6 to WP8 | Open |

## Decisions

Some findings were not clear violations and needed a rule decision first. Each
was decided as recommended below, and the answer is in `AGENTS.md`.

| # | Question | Found in | Recommendation |
| --- | --- | --- | --- |
| D1 | Can a Bloc hold app-wide state rather than one screen's? `UserBloc` is a `@LazySingleton` read by gates and coordinators. | `client_profile/.../profile/presentation/blocs/user/` | No. Move the current user to a domain holder (a `CurrentUserHolder` stream with `GetCurrentUserUseCase` owning timeout and cancellation); screen Blocs read it through use cases. |
| D2 | Is a navigation command bus a Bloc? `CoreNavigationBloc` keeps a command queue and route stack, with no use cases. | `shared/.../shell/presentation/blocs/core_navigation/` | Not a Bloc: turn it into a `NavigationController` service in `shared`, and make its commands take paths instead of `PageRouteInfo` (see WP5). |
| D3 | May a widget call a use case directly for a background effect with no screen state (push listeners, badge sync)? | `push_host.dart:48-91`, `notification_badge_sync.dart:72-78`, `notification_center_view.dart:67-89` | Yes, but only in a host widget with no visible state of its own. Add that exception to the Blocs rules. |
| D4 | Where do test doubles live for `core`, `design_system` and the root tests, which cannot depend on `client_test_support`? And are mocktail `Fake` classes allowed like `Mock`? | `core/test/support/posting_session_refresher.dart`, `design_system/test/support/fake_illustration.dart`, 3 files with `extends Fake implements` | Allow mocktail `Fake` like `Mock`. Allow fakes in `test/support/` of `core` and `design_system` only. |
| D5 | Inside one module, must navigation use paths even when the next page needs an entity (`AuthCodeRoute(phone, request)`)? | `auth_phone_screen.dart:123-125`, `phone_verification_phone_screen.dart:87-89`, `phone_verification_code_screen.dart:73` | Keep route objects for in-module steps that carry a flow's entities ("where a path makes sense"), and say so in the Navigation rules. Pages reachable from outside the module, or that need only primitives, use paths. |
| D6 | May domain code import `package:flutter/foundation.dart` for `ValueListenable` or `ChangeNotifier`? | 5 domain files (WP6) | No. Use a `Stream` or a plain Dart listenable in domain; keep Flutter types in presentation. |
| D7 | Which Android without Google services do we target? | Platforms (WP7) | Generic `nogms` (no store SDKs) first; store-specific push and sign-in come later as separate gateways. |

## Work packages

The order matters: WP1 creates what the other packages use, and WP2 changes
the folders that WP3 to WP6 edit.

### WP0: Baseline checks

1. Run `dart analyze`, `make check`, `dart run tool/validation/check_leftovers.dart`, `./tool/scripts/run_all_tests.sh` and `dart test test/tool` on `main`.
2. Record every failure here, under the work package it belongs to.

**Done when:** the results are recorded and every new gap has a work package.

**Results:**
- `dart analyze`: no errors or warnings; 25 infos (line length, initializing
  formals, `check_brand.dart` members). They are not errors in CI and stay out
  of scope.
- `make check`, `check_leftovers.dart`, `dart format` and `dart test test/tool`:
  pass. `make check` needs `DART=dart` without fvm, as in CI.
- Package tests: pass in every package run from its own folder, which is how CI
  runs them. `./tool/scripts/run_all_tests.sh` runs them from the root, where 6
  golden tests of `shared` failed: `auth_hero_test.dart` and
  `registration_wall_test.dart` served the design system's assets only, so the
  `shared` illustration was missing. Fixed: `shared`'s
  `test/support/package_assets.dart` serves both packages' assets and the two
  tests use it.
- Flutter 3.50.3 writes the generated l10n files differently from 3.50.0. Use
  the `.fvmrc` version, so generated files match CI.
- The analysis server can keep results from an earlier version of the lint
  plugin; after a change to `packages/project_lints`, clear `~/.dartServer`.

### WP1: Foundations (core, tooling, configuration)

1. **`ButtonStatus`.** Add `enum ButtonStatus { enabled, disabled, loading }` with `isEnabled` and `isLoading` in `modules/core/lib/bloc/button_status/button_status.dart`. Export it from the `core` barrel and test it.
2. **Feature lists.** Add a `features:` map to every feature module and to `shared` in `architecture.yaml`, as WP2 defines them.
3. **Lints** in `packages/project_lints`, each with tests:
   - `cross_feature_import`: allow an import of another feature only when it is declared in `architecture.yaml`, targets that feature's `domain/<feature>_domain.dart` or `presentation/<feature>_presentation.dart`, and comes from a layer the table in `AGENTS.md` allows.
   - New: a layer public file may export only from `domain/usecases`, `domain/entities`, `domain/failures` (domain file) and `presentation/widgets` (presentation file), each export with `show`.
   - New: reject `extends Cubit<`.
   - New: a Bloc may not inject a type from `domain/repositories`, `data/` or a data source, and may not call `Analytics.track`.
   - New: reject a loop in a module's `features` map (in the architecture policy).
   - Update [`packages/project_lints/README.md`](../../packages/project_lints/README.md).
4. **Generator.** `create_feature_module.dart` writes the `features` map for the new module. ~~`--feature` adds a feature with `--depends-on <features>`.~~ Dropped: the generator creates a module with one feature, which has nothing to depend on. Update [`tool/README.md`](../../tool/README.md).
5. **Workflow comment.** In `.github/workflows/widgetbook-pages.yml`, correct the header comment that says the catalogue has no `web/` folder.

**Done when:** the new lints fail on the current code where the packages below say they should, and pass on a fixture that follows the rules.

### WP2: One job per feature, declared dependencies, layer files

Each feature is split into features that each do one job. The names below are
the target; confirm or rename them in review before the moves start.

**`client_auth`**

| Today | Target features | Depends on |
| --- | --- | --- |
| `auth` (sign-in with phone or with a provider, phone verification, account link, the flow screens) | `sign_in_with_provider`: done, one `SignInWithProviderUseCase(IdentityProvider)` (the existing enum) replacing `SignInWithAppleUseCase` and `SignInWithGoogleUseCase`; `AuthProviderBloc`; `ProviderSignInButtons` widget | — |
| | `sign_in_with_phone`: request and verify the SMS code; `AuthCodeScreen`, phone form widget | — |
| | `phone_verification`: request and verify a code for a provider account; phone and code screens | — |
| | `account_link`: confirm linking an existing account; link screen | — |
| | `sign_in`: `AuthWrapperScreen` and `AuthPhoneScreen`, which put the methods together | `sign_in_with_provider`, `sign_in_with_phone`, `phone_verification`, `account_link` |
| `app_update` (update prompt and maintenance) | `app_update`: load, dismiss, open store | — |
| | `maintenance`: load maintenance, dismiss the banner, resolve an outage | — |
| `pending_intent` | unchanged | — |
| `registration` | unchanged | — |

`auth`: split. `sign_in` depends on `sign_in_with_phone` and
`sign_in_with_provider` only: it reaches the other flows by route. Its screen
keeps `AuthPhoneBloc` and `AuthProviderBloc`, which call the two features' use
cases through their domain files; WP3 merges them into one Bloc with a
`ButtonStatus` per button. The data sources, repositories, entities, failures
and the helpers several flows share are in `common`. The phone number check is
`PhoneNumber.isComplete`, so `phone_verification` does not need
`sign_in_with_phone`. Open: one `SignInWithProviderUseCase(SignInProvider)` in
place of the Apple and Google use cases.

`app_update` and `maintenance`: done. The app config data source and model, the
storage failure and the illustration both overlays show are in `common`.

**`client_notifications`**

| Today | Target features | Depends on |
| --- | --- | --- |
| `notification_center` (list, open, mark all read, unread badge) | `notification_center`: the inbox (load, page, open, mark all read) | — |
| | `notification_badge`: refresh and show the unread count | — |
| `notification_settings` | unchanged | — |
| `push` (prompt, token, incoming messages) | `push_permission`: the prompt, enabling push, opening settings | — |
| | `push_token`: sync, unregister, rotation | — |
| | `push_messages`: foreground and opened messages | — |

Done. `push_permission` and `push_messages` depend on `push_token` (enabling
push and the push host sync the token). The push gateway, its entities and
`PushWatchParams` are in `common`, since all three push features use them. The
badge reads the unread count through `NotificationReadState` in `common`, so
it imports nothing from `notification_center`.

**`client_preferences`**

| Today | Target features | Depends on |
| --- | --- | --- |
| `legal_documents` | unchanged | — |
| `user_preferences` (theme, language, consents, settings screen) | `app_theme`, `app_language`, `consents` | — |
| | `settings`: `SettingsScreen` | `app_theme`, `app_language`, `consents` |

Done. `settings` depends on `app_language` and `consents` only: it opens the
appearance screen by its route, which needs no import of `app_theme`. It reads
the chosen language through `WatchUserLanguageUseCase` (an `AppLanguageHolder`
that the language use cases update) instead of `LocaleBloc`. The remote
`SettingsDataSource`, the local key-value source and the language sync are in
`common/data`, since more than one feature uses them.

**`client_profile`**

| Today | Target features | Depends on |
| --- | --- | --- |
| `account_status` (restriction and deletion screens, support contact) | `account_status`: the three screens | `support_contact` |
| | `support_contact`: get and open the support contact | — |
| `profile` (current user, log out) | Done: `current_user` (see D1), `log_out` | `log_out`: `current_user` |
| `profile_tab` (composition folder) | `profile_tab` feature: `UserProfileScreen` | `own_profile`, `current_user`, `log_out`, `profile_photos` |
| `data_export`, `delete_account`, `own_profile`, `profile_editor`, `profile_photos`, `sessions` | unchanged | — |

`support_contact`: done. Its presentation file exports `ContactSupportButton`,
which creates its own Bloc and shows its own failure, so the restricted screen
no longer provides the Bloc.

**`shared`**

| Today | Target features | Depends on |
| --- | --- | --- |
| `shell` (navigation Bloc and listener, guest and registration walls, bottom navigation, pending action and intent contracts) | Done: `navigation` (see D2), `guest_access` (walls, pending action and intent contracts), `main_navigation` (bottom navigation, tab reselection) | `guest_access`: `main_navigation` |
| `app_info`, `auth`, `notifications`, `preferences` | unchanged | — |

For every edge in these tables, the feature depended on gets the layer files
the importer needs: `domain/<feature>_domain.dart` and/or
`presentation/<feature>_presentation.dart`, exporting only use cases,
entities, enums, failures and self-contained widgets.

**Also in this package:**
- Done: `ProfileTabScreen` is in `profile_tab`. It uses `SignedInSwitch`, a self-contained widget of `current_user` (`current_user_presentation.dart`), so `profile_tab` depends on `current_user`. The app router still lists its literal path (WP5).
- Done: `profile_tab` is `features/profile_tab` with `UserProfileScreen`, the `UserProfileBloc` (it now creates it; `ProfileScope` is gone) and `ProfileGuestWall`. It depends on `own_profile`, whose `OwnProfilePage` builds the page with the profile and the photo actions; `own_profile` depends on `profile_photos`, whose `ProfilePhotosHost` creates its own Bloc.
- Done: `AccountStateCoordinator` is in `account_status/presentation/coordinators`, with the app actions as callbacks; `account_status` depends on `current_user`. Done: `HoldAccountRestrictionUseCase` keeps a reported restriction and decides whether the user loads again; the coordinator only runs the refresh.
- Mirror every move in the tests, the DI registrations, the routers and the module barrels.

**Done when:** every feature is listed in `architecture.yaml`, `cross_feature_import` passes, and there is no folder beside `common` and `features`.

### WP3: Blocs hold screen state only

For all 28 Blocs:
- **Status:** use `StateStatus` for the screen. Replace the own status enums in `notification_center`, `notification_settings`, `push_prompt` and `maintenance`, and add a status where there is none (`app_update`, `profile_photos`).
- **Inputs:** use `FieldState<T>` for every input. No Bloc uses it today.
- **Buttons:** use one `ButtonStatus` per button. This replaces every `busy`, `working`, `saving`, `retrying`, `uploading`, `markingAll` or `revoking*` flag, and every per-action `StateStatus`.
- **Retry:** a Retry button gets its own `ButtonStatus`. This removes the duplicate `failure`, `loadFailure`, `listFailure` and `previewFailure` fields kept "while a retry runs".
- **Public methods:** replace the public methods called from widgets with events (`ThemeBloc.setThemeMode`, `start`, `applySystemThemeMode`; `LocaleBloc.setLocale`).

Per Bloc (paths shortened to module/feature):

| Bloc | Change |
| --- | --- |
| client_auth common `LegalDocumentTextCubit` | Done: `LegalDocumentTextBloc` (event `started`, state `{StateStatus, LegalDocumentText?}`), three files. The sheet shows the failure message; the text and the title fallback come from `LegalDocumentText` (`content`, `titleOr`) |
| client_profile `SupportContactCubit` | Done: `SupportContactBloc` (events `started`, `contactPressed`); `ButtonStatus contactButton` |
| `AppUpdateBloc` | Done: `DismissAppUpdateUseCase(AppUpdate)` returns the notice left and `OpenStoreUseCase(AppUpdate)` finds the URL; `ButtonStatus updateButton` loads while the store opens. The store scheme of the platform comes from `ClientPlatform` in `core`, so the domain imports no Flutter |
| `MaintenanceBloc` | Done: `LoadMaintenanceUseCase` and `ResolveOutageUseCase(shown)` return `MaintenanceStatus {notice, blocking, window}`; `DismissMaintenanceBannerUseCase` takes the notice and returns the one left; `ButtonStatus retryButton` replaces `retrying` |
| `AuthCodeBloc`, `AuthPhoneBloc`, `PhoneVerificationLinkBloc` | `AuthPhoneBloc`: done, see `AuthProviderBloc`. `AuthCodeBloc`: done, `submitButton` and `resendButton` replace the status guards (each is disabled while the other runs; Continue stays disabled once the code is verified). Open: `FieldState` for the code, and the full-code and unusable-code checks still in the screen (WP4). `PhoneVerificationLinkBloc`: done, `confirmButton` (droppable) replaces the status guard |
| `AuthProviderBloc` | Done: merged with `AuthPhoneBloc` into the sign-in screen's `SignInBloc`. `GetAuthProvidersUseCase` (in `sign_in_with_provider`) returns the providers this platform offers, so `SignInWithProviderUseCase.isAvailable` is gone; `providerButtons` holds one `ButtonStatus` per provider and `getCodeButton` the SMS one, which replace the status guards; `AuthProviderButtons` takes the map |
| `PhoneVerificationCodeBloc`, `PhoneVerificationPhoneBloc` | Done: the phone Bloc keeps the `PhoneCodeRequestOutcome` and the screen goes on from it; the new `ResendPhoneVerificationCodeUseCase` returns the next `PhoneCodeStep` (a new code, or verified meanwhile); `getCodeButton`, `submitButton` and `resendButton`. Open: `FieldState` for the number and the code (WP4) |
| `RegistrationBloc` | Done: `RegistrationData` holds the ticked consents and knows `requiredGranted`; `UpdateRegistrationConsentsUseCase` ticks one and `LoadRegistrationDataUseCase` keeps the ticked ones the reloaded documents still ask for; events `started`, `retried`, `documentsChanged` (unticks all) replace the `retrying` and `resetConsents` branches; a newer load wins through `restartable`, not a language check; `retryButton`, `continueButton` and `submitButton` (disabled once the account is created) replace the submit guards; editing the name clears any submit error. Open: a `FieldState` for the name (WP4, with the form) |
| `NotificationCenterBloc` | Done: `LoadNextNotificationsUseCase(shown)` returns the merged list (a list with no next page or the kept copy comes back as it is); `OpenNotificationUseCase` returns `OpenedNotification {list, path}`; `MarkAllNotificationsReadUseCase(shown)` returns the list read; `NotificationList` knows `canLoadMore` and `hasUnread`; `StateStatus` for the screen and the next page; events `started`, `refreshed` (silent keeps the list), `retried`; `retryButton` and `markAllButton` replace `markingAll`, `loadingMore` and the kept `failure`. Open: the view splits today and earlier itself (WP4) |
| `NotificationSettingsBloc` | Done: `StateStatus` replaces the own status enum; event `NotificationSettingsRetried` and `retryButton` replace the kept `loadFailure`; `toggleButtons` holds one `ButtonStatus` per kind being saved. Open: the screen splits the optional and locked kinds itself (WP4) |
| `PushPromptBloc` | Done: `GetPushPromptUseCase` and `EnablePushUseCase` return a `PushPrompt` and never fail (whatever cannot be read shows nothing), so the Bloc has no fallback; `enableButton`, `settingsButton` and `dismissButton` replace `busy` |
| `LegalDocumentBloc` | Done: `LoadLegalDocumentUseCase` returns the shown document for its own language; event `retried` and `ButtonStatus retryButton` replace the kept `failure`. Open: one `ButtonStatus` per language (WP4, with `LegalDocumentContent`) |
| `LegalDocumentsBloc` | Done: event `retried` and `ButtonStatus retryButton` replace the kept `failure` |
| `LocaleBloc` | Done: `SetUserLanguageUseCase` takes the raw code (null is "system default") and fails on an unsupported one; `setLocale` is gone |
| `SettingsBloc` | Done: `SetConsentUseCase(consents, code, granted)` finds the consent and returns the updated list; event `retried` and `ButtonStatus retryButton` replace the kept `loadFailure`. Open: one `ButtonStatus` per consent instead of `saving` (WP4, with `settings_content.dart:146`) |
| `ThemeBloc` | Done: `ResolveAppliedThemeUseCase` picks the applied theme; the public methods are events; a system change emits the resolved state and the Bloc drops an equal one |
| `DataExportBloc` | Done: `DownloadDataExportUseCase` checks readiness, opens, and reads the export again after an expired or not-ready answer; `requestButton`, `refreshButton`, `downloadButton` replace `working`; event `retried` and `retryButton` replace the kept `loadFailure`. Open: move `canRequestAgain` out of the screen (WP4) |
| `DeleteAccountBloc` | Done: `ButtonStatus deleteButton` (enabled once the consequences load, disabled once requested) replaces the guard and `requestStatus`; event `retried` and `retryButton` replace the kept `previewFailure`; one screen `status` |
| `OwnProfileBloc` | Done: `ButtonStatus retryButton` replaces the kept `failure`; a retry or refresh keeps the last status on screen |
| `UserBloc` | Done per D1: the user lives in `CurrentUserHolder` (`current_user/domain/contracts`, in memory in `data/storage`); `RefreshCurrentUserUseCase` owns the load, its timeout, cancellation and dropping a stale answer; `WatchCurrentUserUseCase` and `ClearCurrentUserUseCase` read and forget it; `CurrentUserBloc` is created per widget and only follows the holder. The shell screens still share the one `CurrentUserBloc` that `SessionScope` provides. |
| `UserProfileBloc` | Done: `GetAppBuildDetailsUseCase` (profile_tab domain) returns the app info and whether its details are shown |
| `ProfileEditorBloc` | Done: `UpdateProfileDraftUseCase(saved, draft, name)` returns the draft and whether it is dirty (moves the `dirty` getter and the screen's rule); `saveButton` (enabled while dirty) and `retryButton`; one screen `status`. Open: a `FieldState` for the name (WP4, with the form) |
| `ProfilePhotosBloc` | Done: `PhotoOutcome` is a domain entity that knows whether the avatar stays hidden; `ChangePhotoUseCase` returns it (a cancelled picker is `unchanged`, denied access is `accessDenied`); `changeButton` and `removeButton` replace `uploading`, one action at a time. `RemovePhotoUseCase` keeps `Unit`. No screen `StateStatus`: it is a host widget, not a screen |
| `SessionsBloc` | Done: the use cases return a `SessionList` (`current`, `others`, `canRevokeOthers`); `RevokeSessionUseCase` returns a `SessionsChange` (the sessions left and whether this device was signed out); `RevokeOtherSessionsUseCase` reads the list again after a partial failure itself; `retried` event; `retryButton`, `revokeButton` (rows), `revokeOthersButton` and `confirmButton` replace `listFailure`, `busy`, `revokingSessionId` and `revokingOthers`. Open: the row buttons share one `ButtonStatus` (all rows are disabled together while a revoke runs) |
| `CoreNavigationBloc` | Done per D2: `NavigationController` (`navigation/domain/contracts`) passes `NavigationCommand`s (paths, pop, authenticated, logged out, refresh user) to the app's `NavigationListener`. The route-object commands, the stack copy and the deep-link command had no caller in the app and are gone. |

**Done when:** no Cubit is left, the new Bloc lint passes, and every Bloc test checks the `ButtonStatus` of each button.

### WP4: Widgets only render state

Remove every derivation from the widgets; each value comes from the Bloc as
WP3 defines it.

**`client_auth`**
- Done: `SignInBloc` and `PhoneVerificationPhoneBloc` hold the `country` (from the device region in `started`) and the number as a `FieldState<String>` (invalid with an `InvalidPhoneNumberFailure`, reset by any edit); they build the `PhoneNumber` themselves, and the phone screens keep only their text controller.
- Done: `AuthProviderButtons` takes one `ButtonStatus` per provider.
- Done: `AuthCodeBloc` and `PhoneVerificationCodeBloc` keep the code as a `FieldState<String>` (cleared and invalid after a wrong code, no longer enabled after an unusable one until a new code comes); `SmsCodeRequest.accepts` decides when Continue is enabled; the Blocs drop a submit or resend their button does not allow, so the screens send events without reading the state.
- Done: `PhoneVerificationLinkState.cancelButton` is disabled while the link runs and once it is done; the screen renders `confirmButton` and `cancelButton`.
- Done: `RegistrationState.name` is a `FieldState<String>` that a `DisplayNameFailure` marks invalid; the consents load state takes the `StateStatus` and the retry `ButtonStatus`.
- Done: `WatchCountdownUseCase` ticks a `Countdown` once a second by the clock; `AuthOtpLimitSheet` and `AuthResendCountdown` each create a `CountdownBloc` whose `actionButton` is enabled once it is over (a new code gives the countdown a new key); neither widget keeps a timer.
- Done: `maintenance_overlay.dart` renders the Bloc's `retryButton`.

**`client_notifications`**
- Done: `NotificationSettingList` (from both settings use cases) splits the optional and the locked kinds; `toggleButtons` holds a `ButtonStatus` for every optional kind and the switch is inert unless it is enabled.
- Done: the push prompt banner calls an action only while its `ButtonStatus` is enabled.
- Done: `NotificationList.today` and `earlier` group the items (`AppNotification.isFromDayOf`); `nextPageButton` says when the end of the list reads the next page (disabled after a failure) and "Load more" is its own event and `loadMoreButton`; "Read all" is pressable only while `markAllButton` is enabled.

**`client_profile`**
- Done: the profile editor keeps the name in a `FieldState<String>` (its `failure` is a `DisplayNameFailure` after a refused save; `FieldState` in `core` now holds a typed `Failure` instead of an error string) and `leaveFreely` for the back gesture; the screen shows the field's failure and no snackbar for it.
- Done: the load states of the own profile, editor, sessions, data export and delete account screens take the `StateStatus` and the retry `ButtonStatus` instead of a `switch` and a `retrying` flag.
- Done: `CanRequestDataExportUseCase` decides whether a new export can be asked for (`requestButton`); `SessionsState` holds `listShown`, one `ButtonStatus` per session (`revokeButtons`) and the confirm sheet's `cancelButton`; `DeleteAccountState.cancelButton` is disabled while the deletion runs.
- Done: `AccountHeader` and `OwnProfilePhotos` take the photo `changeButton` instead of an `uploading` flag.
- Done: `AccountRestriction.isBan` and `endShownAt(now)` replace the `banned` and `ended` checks in `account_restricted_screen.dart`.
- Kept: `profile_photos_host.dart` combines the Bloc's `hidden` with the page's `hasPhoto()` callback, a primitive its parent supplies; `user_profile_screen.dart` already renders only the Bloc's state.

**`client_preferences`**
- Done: `SettingsBloc` holds one `ButtonStatus` per consent (`consentButtons`, disabled when the consent cannot be withdrawn, loading while it is saved); `ThemeBloc` and `LocaleBloc` hold one per row (`themeButtons`, `languageButtons`; `ThemeSelection` and `LanguageSelection` in the domain say which rows can be chosen); `LegalDocumentBloc` holds the `selectedLanguage` of the chips (they stay selectable while a language loads, by design, so they need no `ButtonStatus`); the load states take the `StateStatus` and the retry `ButtonStatus` instead of a failure and a `retrying` flag.
- Kept: `settings_screen.dart` reads whether a user is signed in from the app's `CurrentUserReader` (a primitive the app supplies) and shows the chosen language by its localized name; both are rendering, not a business rule.

**`shared` and the app**
- Done: `LogoutOptions` takes `thisDeviceButton`, `allDevicesButton` and `cancelButton` (the `LogoutScope` enum is gone) and `OtpLimitDialog` takes `retryButton` instead of `ready`; the catalogue now depends on `core` for `ButtonStatus`.
- Done: `CurrentUserState` keeps `lastSettledWasGuest`, `accountChanges` and `lastFailure`, moved on by its `loading`, `loaded`, `failed` and `signedOut` transitions that the current-user use cases call; `RootNavigationScreen` and its failure page are stateless and `clientRoutesForUserState` reads the state alone.

**Done when:** no widget computes `loading`, `enabled` or `onPressed` from anything but its own `ButtonStatus`, and no `setState` holds what a Bloc owns. Only local layout state remains in `debug_overlay.dart` and `overscroll_pin.dart`.

### WP5: Navigation

- Done: **app router paths.** `ClientAppPaths` holds the app's paths and `ClientAppRouteMeta.showBottomNav` the meta key that `bottom_nav_visibility_observer.dart` reads. The profile editor comes from `clientProfileTabRoutes`, so its path stays in `ClientProfileNavigationPaths`; that class lost the unused `profile` entry.
- Kept: **the declarative root stack.** `client_root_route_resolver.dart` builds `MainNavigationRoute`, `AccountRestrictedRoute` and `AccountDeletionRoute`, and `root_navigation_screen.dart` reads `DeletionNoticeRoute.name`. `AutoRouter.declarative` takes route objects only, and this is the app's root composition from the session state, not navigation a person starts, so it stays under D2.
- Done: **`CoreNavigationEvent`** took `PageRouteInfo`; its replacement, `NavigationController`, takes paths only (D2).
- Done: **`settings_screen.dart`** opens `ClientPreferencesPaths.locale` and `.appearance` by path.
- Done: **imperative `MaterialPageRoute`.** `PhotoAccessDeniedScreen` is a `@RoutePage` in `profile_photos`, opened at `ClientProfileNavigationPaths.photoAccessDenied` through `clientProfileOverlayRoutes`; it opens the app settings through `OpenAppSettingsUseCase`, so `ProfilePhotosBloc` lost `settingsRequested`. The failure mixin's full-screen state is a full-screen dialog (`showDialog` with `Dialog.fullscreen`), not a page. `debug_overlay.dart` is a developer tool and stays.
- Done: **in-module route objects** in `client_auth` (D5). The registration consents step opens the profile step by its path. `PhoneVerificationLinkRoute(link:)` carries the pending link entity, a step of one flow, and stays.

**Done when:** no literal path is left outside the path classes, and no module or the app navigates to another module's page with a route object.

### WP6: Models, data and domain

- **Model folders.** All 12 models are flat in `data/models/`: move each to `data/models/<model_name>/`.
- **Models that don't extend their entity:**
  - `legal_document_model.dart` and `legal_document_summary_model.dart` (client_preferences)
  - `consent_model.dart`
  - `notification_setting_model.dart`
  - `notification_model.dart`
- **Entity-model mapper extensions.** Replace these with `Model.fromEntity` and the model as entity:
  - `own_profile/data/mappers/own_profile_mapper.dart`
  - `profile_editor/data/mappers/profile_editor_mapper.dart`
  - `notification_center/data/mappers/notification_mapper.dart`

  The failure mappers stay.
- **Domain files that import Flutter** (per D6):
  - `app_update/domain/usecases/open_store_use_case.dart`
  - `shared/.../notifications/domain/contracts/notification_unread_tracker.dart`
  - `shared/.../shell/domain/contracts/pending_action_registry.dart` and `main_tab_reselection.dart`
  - `client_notifications/lib/src/common/domain/push_received_signal.dart`

**Done when:** every model sits in its own folder, extends its entity and converts with `fromEntity`, and no domain file imports Flutter.

### WP7: Platforms, devices and UI rules

**Build variants**
- Add a second Android flavor dimension, `SERVICES` (`gms`, `nogms`), next to `ENVIRONMENT` in `apps/client_app/android/app/build.gradle.kts`, plus a Dart define, `make` targets, Fastlane lanes and CI.
- `google_sign_in` is the only Google services dependency (`client_auth/pubspec.yaml:40`). The `nogms` build registers no Google provider and contains no `com.google.android.gms` classes; CI checks this on the `nogms` APK.

**Tablets and landscape**
- Remove `android:screenOrientation="portrait"` (`AndroidManifest.xml:64`). iOS already allows every orientation and the iPad device family.
- The shell is a floating bottom bar only (`main_navigation_screen.dart:64-83`). Add a navigation rail for wide windows, as a design system component in the catalogue.
- Add width size classes to the design system tokens. Lay out wide and landscape windows for the screens whose content stretches across the width:
  - the auth screens (`auth_phone`, `auth_code`, the three phone verification screens)
  - `registration_step_layout.dart:58-66` and `auth_bottom_action.dart`
  - the notification center header (`notification_center_view.dart:134`, 60 % of the height)
- `PageWidthLimit` (`app.dart:45`) stays as the overall cap.

**Web and desktop**
- Remove `kIsWeb` branches from feature and UI code:
  - `google_sign_in_identity_provider.dart:28`
  - `sign_in_with_apple_identity_provider.dart:17`
  - `system_app_language_data_source.dart:28`
  - `ds_apple_button.dart:82`
  - and, as dead code, in `core` (`device_info_service.dart:19`, `api_client_factory.dart:116`)
- Remove custom hover styling: `ds_card.dart:134` and `ds_accordion.dart:109, 134`.
- Remove the desktop layout `OtpLimitLayout.content` (`otp_limit_dialog.dart:14-16`).

**Methods that return a widget**
- `ds_tabs.dart:243` (`_buildBar`) and `ds_time_wheel.dart:128` (`neighbourRow`) become widget classes.

**Tokens and literal values**
- Replace with `Ds*` tokens, adding the tokens if needed:
  - `notification_center_view.dart:165, 243, 250, 428, 456`
  - `own_profile_skeleton.dart:6, 64-65, 88`
  - `own_profile_content.dart:29` (use `DsSize.avatar80`)
  - `session_list_item.dart:28`
  - `legal_text_block.dart:82, 86`
  - `ui_failure_handler_mixin.dart:65`
  - the zero paddings in `auth_bottom_action.dart:34` and `push_prompt_banner.dart:64`
- Replace the raw Material components `AppBar` (`guest_wall.dart:73`) and `CircularProgressIndicator` (`splash_screen.dart:10`) with design system components.

**Localization**
- Move these literals into ARB messages:
  - `sessions_screen.dart:273, 287`
  - `legal_text_block.dart:103, 181, 240`
  - `maintenance_time_format.dart:16`
  - the raw language-code fallback in `legal_document_format.dart:16`
- Use `context.l10n` in `notifications_guest_wall.dart:13` and `profile_guest_wall.dart:13`.

**Forms**
- Add `keyboardType: TextInputType.name` in `registration_profile_screen.dart:124-140` and `profile_editor_form.dart:71`.

**Accessibility in code**
- Give single-session revoke a semantics action or a button (`session_list_item.dart:25-48`; today it is swipe-only).
- Give the notification type glyph a `semanticLabel` (`notification_item.dart:79`).

**Done when:** `make check` passes, the `nogms` check passes, and the screens listed under WP4 lay out at tablet width and in landscape.

### WP8: Tests

**Accessibility tests.** Each screen below gets a test that calls
`expectAccessibilityGuidelines` and renders at 200 % text on a 360 dp width.
Today only the profile editor and own profile tests do.

- **client_auth:** `AuthPhoneScreen`, `AuthCodeScreen`, `AuthWrapperScreen`, `PhoneVerificationWrapperScreen`, `PhoneVerificationPhoneScreen`, `PhoneVerificationCodeScreen`, `PhoneVerificationLinkScreen`, `RegistrationScreen`, `RegistrationProfileScreen`, `RegistrationConsentsScreen`, and the `MandatoryUpdateOverlay` and `MaintenanceOverlay`
- **client_notifications:** `NotificationSettingsScreen`, `NotificationCenterView` (it is tested only at 320 × 640 today)
- **client_profile:** `AccountDeletionScreen`, `AccountRestrictedScreen`, `DeletionNoticeScreen`, `DataExportScreen`, `DeleteAccountScreen`, `SessionsScreen`, `UserProfileScreen`, `PhotoAccessDeniedScreen`
- **client_preferences:** `SettingsScreen`, `UserPreferencesAppearanceScreen`, `UserPreferencesLocaleScreen`, `LegalDocumentsScreen`, `LegalDocumentScreen`
- **client_app:** `HomeTabScreen`, `NotificationsTabScreen`, `ProfileTabScreen`, `MainNavigationScreen`, `RootNavigationScreen`, `SplashScreen`
- **shared:** `guest_wall_test.dart:204-227` switches from `meetsGuideline` to the helper.

**Test doubles** (per D4):
- `client_notifications/test/features/push/domain/push_use_cases_test.dart:28, 70`: `_FakeGateway`, `_MemoryStore`
- `client_profile/test/features/account_status/.../account_status_screens_test.dart:29` and `support_contact_use_cases_test.dart:10`: `_Source`
- `apps/client_app/test/src/session/session_end_coordinator_test.dart:33`: `_ServerSessionRefresher`
- `apps/client_app/test/di/connect_backend_example_test.dart:11, 136`: `_MemoryTokens`, `_SampleStandIn`

These move to `packages/client_test_support` or become mocktail mocks. The
fakes in `core` and `design_system` stay where D4 allows them.

**Also:** every Bloc changed in WP3 gets tests for each `ButtonStatus`
transition, and every new use case gets tests.

**Done when:** each listed screen has the accessibility test, and no test
double is left outside the places D4 allows.

## Acceptance criteria

The codebase follows `AGENTS.md` completely when:

- [x] Decisions D1 to D7 are written into `AGENTS.md`.
- [ ] `dart analyze` reports nothing with the new lints enabled, and `make check`, `check_leftovers.dart`, every package's tests and `dart test test/tool` pass.
- [ ] Every feature of every module and of `shared` is listed in `architecture.yaml`, does one job, and imports another feature only through a declared dependency's layer files.
- [ ] No `Cubit` is left; every Bloc holds only `StateStatus`, `FieldState`, returned data and one `ButtonStatus` per button; no Bloc holds business logic.
- [ ] No widget derives state or keeps a `setState` copy of Bloc state.
- [ ] No literal path or cross-module route object is left.
- [ ] Every model is in its own folder, extends its entity and converts with `fromEntity`; no domain file imports Flutter.
- [ ] The `gms` and `nogms` Android builds exist, and the `nogms` build contains no Google services code.
- [ ] Every screen adapts to tablet widths and landscape, and Android is no longer locked to portrait.
- [ ] Every screen has an accessibility test at 200 % text on 360 dp.

## Out of scope

- New product features (other sign-in methods, offline storage, remote config and the like).
- Store-specific SDKs for devices without Google services (D7).
- Golden images, which change as a consequence and are regenerated with the `Update Goldens` workflow.
