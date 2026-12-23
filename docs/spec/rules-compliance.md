# Specification: bring the codebase in line with AGENTS.md

The decisions about in-memory repositories, about what the route guard reads and
about `common/` no longer apply. [`AGENTS.md`](../../AGENTS.md) says where state
and code live now.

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
| WP6 | Done: every model sits in its own folder, uses `json_serializable` and extends its entity where one exists; no domain file imports Flutter |
| WP7 | Done: web and desktop leftovers, widget methods, forms, localization and accessibility, tablet and landscape layouts with a navigation rail, and the `gms`/`no-gms` builds with Firebase push (the Android and iOS builds are checked in CI) |
| WP8 | Done, with the six app tab guideline checks skipped (see WP8) |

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
badge reads the unread count through `NotificationReadStateRepository` in `common`, so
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

The first count missed that no module used `json_serializable`: every model wrote its JSON by hand or had none, and `client_profile` named its models `*Record`.

- Done: **`client_preferences`.** `ConsentModel`, `LegalDocumentModel` and `LegalDocumentSummaryModel` sit in their own folders, extend their entities and convert through `json_serializable`. `Consent` moved to `common/domain` next to its model; the document language moved from `LegalDocument` to `LegalDocumentDetails`, since the data source's document carries none.
- Done: **`client_notifications`.** `NotificationModel`, `NotificationPageModel`, `NotificationSettingModel` and `NotificationTargetModel` extend their entities; the mapper extension and the cache's handwritten JSON are gone. A setting model keeps the kind code so the repository still drops kinds the app does not know.
- Done: **`client_profile`.** The six records became `AccountModel` (extends `User`), `DeviceSessionModel` (replaces `SessionRecord` and its `SessionPlatform` copy), `OwnProfileModel` and `EditableProfileModel` (one per feature, replacing the shared `ProfileRecord`), `DataExportModel`, `DeletionPreviewModel` and `DeletionRequestedModel`. Both mapper extensions are gone.
- Done: **`client_auth`.** `SmsCodeRequestModel`, `LinkedAccountModel`, `LegalDocumentTextModel`, `ConsentDocumentModel`, `AppVersionGateModel`, `MaintenanceWindowModel` and `AccountRestrictionModel` extend their entities; converters map the wire codes onto `AppUpdateKind` and `UserStatus`, so the data copies `UpdatePolicy` and `RestrictionKind` are gone. `AppVersionGate` and `MaintenanceWindow` moved to `common/domain`, next to the common `AppConfigModel`. Transport-only data keeps no entity but follows the folder, suffix and `json_serializable` rules: `AppConfigModel`, `SessionTokensModel`, `DeviceDescriptionModel`, `ConsentGrantModel`, `RegistrationResultModel` and the variants of the sealed sign-in and phone verification results. `HttpAppConfigRemoteDataSource` reads through `AppConfigModel.fromJson`.
- Done: **domain files that import Flutter** (D6). `PushReceivedSignal` and `NotificationUnreadTracker` report through streams; the other three files listed before were already fixed.
- Equality: `Equatable` compares `runtimeType`, so a model is not `==` to an entity built in code. Comparisons of a saved value with an edited one compare fields (the profile draft compares the name).
- The failure mappers stay.

**Done when:** every model sits in its own folder, uses `json_serializable`, extends its entity where one exists and converts from it with `fromEntity` where an entity is sent, and no domain file imports Flutter.

### WP7: Platforms, devices and UI rules

**Build variants and Firebase push** (done)
- **The services value.** `Env.services` reads the `SERVICES` define, `gms` or `no-gms`, into `MobileServices` in `core` (`gms`, `noGms`). It has no default: a build without it stops when the app builds its dependency injection, with a `StateError` that says what to pass (tests never read it). It is passed as its own `--dart-define=SERVICES=<value>` next to the env file; iOS builds always pass `gms`.
- **Android variants.** `build.gradle.kts` has a second flavor dimension, `SERVICES` (`gms`, `nogms`), after `ENVIRONMENT`: `developmentGms`, `productionNogms`, ... Signing and the app identity still come from the `ENVIRONMENT` flavor, and both services builds keep the same application id.
- **Mismatch.** Flutter hands the defines to Gradle (`-Pdart-defines`); each variant checks before it builds that `SERVICES` matches its flavor and stops otherwise (`check<Variant>ServicesDefine`, run before `pre<Variant>Build`). `make`, Fastlane and the workflows derive both values from one setting.
- **The `nogms` APK.** Its runtime classpath leaves out `com.google.android.gms`, `com.google.firebase`, `com.google.android.libraries.identity.googleid` and `androidx.credentials:credentials-play-services-auth`; `proguard-nogms.pro` tells R8 not to warn about them. The `firebase_*` plugin wrappers stay; the Dart code of a `no-gms` build never calls them. The `google_sign_in` plugin cannot be created without its library, which would stop every plugin registered after it, so its module is left out too and `src/nogms` holds an empty stand-in for its entry class.
- **Firebase push.** `FirebasePushGateway` (`client_notifications/lib/src/common/data/gateways/`) implements `PushGateway` on `firebase_messaging`; every platform error is a failure and the streams never error. It is registered with `@gmsServices`, `UnavailablePushGateway` with `@noGmsServices`, and the app builds the container with `sl.init(environment: Env.services.name)`.
  - Off iOS and Android, or while the Firebase project is not configured, it answers as `UnavailablePushGateway`.
  - Firebase starts on the gateway's first call (`FirebasePushSetupDataSource`), not in `main`: the app knows nothing of Firebase. Its options come from the new env keys `FIREBASE_API_KEY`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_ANDROID_APP_ID` and `FIREBASE_IOS_APP_ID`; no `google-services.json`, `GoogleService-Info.plist` or Google services Gradle plugin is in the repository. The background handler, `firebaseBackgroundMessageHandler`, is registered there too.
  - A push carries `notification_id`, `kind`, `target_type` and `target_value` in its data part (`PushMessageModel`).
  - It keeps FCM's registration token API, which `firebase_messaging` 17 marks deprecated for installation ids: that successor is opt-in per app, turns the token API off and needs a backend that sends to installation ids.
  - iOS has the `aps-environment` entitlement and the `remote-notification` background mode.
- **Google sign-in** is registered with `@gmsServices`; a `no-gms` build registers `UnavailableGoogleIdentityProvider`, so the sign-in screen offers no Google button.
- **Tooling.** `make client-dev|client-prod` take `PLATFORM=android|ios` (Android names `developmentGms`, iOS `development`) and `SERVICES=gms|no-gms`; the APK targets take `SERVICES`; the iOS targets pass `gms`. The Android Fastlane Play lanes build `gms`, and `nogms_development` and `nogms_production` build signed `nogms` AABs without uploading them. The deploy workflows pass `SERVICES=gms` and the optional `<FLAVOR>_FIREBASE_*` secrets.
- **CI check.** `client-services-check.yml`, run by pull request validation when an Android build can change, refuses a `productionNogms` build with `SERVICES=gms`, builds `productionGms` and `productionNogms` in release, lists the classes each APK defines with `dexdump`, and fails unless the `gms` APK defines Google services and Firebase classes and the `nogms` APK none.
- **Tests:** `MobileServices` parsing, the gateway against a mocked `FirebaseMessaging` (permissions, token, messages, failures, the answer off iOS and Android and without a project), the push model, and the gateway and Google provider each build registers (`SelectiveGetItHelper` in `client_test_support`), including no Google button in `no-gms`.
- **Verified only in CI:** the Gradle build itself (the flavor dimension, the exclusions, the R8 rules, the define check), the APK check and the output paths, and the iOS build with Firebase through Swift Package Manager; this work had no Android SDK or Xcode. Push on devices needs a Firebase project.

**Tablets and landscape** (Done)
- Done: `DsWindowSize` in the design system tokens gives a window's width class with the Material 3 breakpoints (`compact` under 600, `medium` to 839, `expanded` from 840) and whether it is `short` (under 480 high, a phone in landscape); `context.dsWindowSize` reads it. `usesNavigationRail` is true in every window but a compact, tall one.
- Done: `DsNavigationRail` (`design_system` `mobile/navigation`, in the catalogue under Base / Mobile / Navigation) stacks `DsNavigationItem`s in a 96 wide strip at the start edge, keeps the start-side notch, scrolls in a short window, moves focus with ↑ / ↓ and is a named navigation group for screen readers.
- Done: `MainNavigationLayout` in `shared`'s `main_navigation` (`ui_mobile.dart`, in the catalogue under Product / Mobile / Main navigation) shows the `BottomNavigation` in a compact, tall window and the rail otherwise; the body keeps its place, so a rotation keeps the tabs' state. The app's `ClientMainNavigation` (was `ClientMainNavigationBar`) builds the shell with it, and `MainTabReselection` works unchanged.
- Done: `DsContentWidth` (`design_system` `common/containers`, in the catalogue) keeps a page at `DsSize.pageMaxWidth` and, with `DsContentWidth.form`, a form at `DsSize.contentFormMaxWidth` (480), centred. `DsFiniteWidth` stays internal: it gives an unbounded width a fallback, a different job, so it was not renamed.
- Done: the shell keeps its page at `DsSize.pageMaxWidth`, centred beside the rail, which sits at the window edge with a hairline along its end; the side margins count against the notch padding. The app has no overall width cap any more: on a phone in portrait the window is narrower than the cap, and every other window shows the rail.
- Done: the auth screens (`AuthPhoneScreen`, `AuthCodeScreen`, the phone verification steps and the link step) and the registration steps keep their content at the form width. `AuthActionScaffold` (`client_auth/common`) replaces the bottom bar of `registration_step_layout.dart` and the phone verification phone step: its `AuthBottomAction` moves to the end of the scrolling content in a short window with the keyboard closed. The profile editor field keeps the form width too.
- Done: the notification center header no longer stacks its actions at large text in a window wider than a phone, and in a short window the header and banners take at most 40 % of the height, so the list keeps rows.
- Done: `clientLayouts` in `client_test_support` now also runs every layout-matrix test in `clientWindowLayouts`: 360 × 800, 800 × 360, 768 × 1024, 1024 × 768 and 1366 × 1024, with no overflow. The WP4 screens without a matrix test (notification center and settings, the preferences screens, the user profile screen) check the same windows, and `app_windows_test.dart` opens every tab of the app in each window, with the rail where it belongs and the tab kept across a rotation.
- Kept: list-and-detail panes for tablets are out of scope; wide windows show one centred column.
- Kept: the only `android:screenOrientation="portrait"` left is on the image cropper's `UCropActivity`, as that library documents; the app's own activity rotates. iOS already allows every orientation and the iPad device family.
- Golden images that show the changed screens are refreshed with the `Update Goldens` workflow.

**Web and desktop**
- Done: the `kIsWeb` branches are gone from the identity providers, `system_app_language_data_source.dart` and `core` (`device_info_service.dart`, `api_client_factory.dart`).
- Kept: `ds_apple_button.dart` and the native pickers keep `!kIsWeb` before their iOS platform views, because the catalogue renders the design system on the web.
- Done: `DsCard` and `DsAccordion` have no hover styling; their tests check that hover changes nothing.
- Done: `OtpLimitDialog` lost its desktop `content` layout (`OtpLimitLayout`); its golden changes.

**Methods that return a widget**
- Done: `DsTabs._buildBar` became `_TabsBar` and the time wheel's `neighbourRow` became `_NeighbourRow`.

**Tokens and literal values**
- Done: `own_profile_content.dart` uses `DsSize.avatar80`.
- Kept: the other values listed before are named layout constants, not design values: scroll distance, refresh timeout, text-scale threshold, skeleton bone widths and line share, zero insets and elevation, and the bold and italic of Markdown spans. `check_design_tokens.dart` accepts them.
- Done: `SplashScreen` shows `DsProgress` instead of `CircularProgressIndicator`.
- Done: `GuestWall` moved to `shared`'s `mobile` widgets (`ui_mobile.dart`) and shows a `DsAppBar` with Back when a full page passes its `backBarTitle` (was `showBackBar`).

**Localization**
- Done: the session row title and detail separator are ARB messages (`sessionsDeviceTitle`, `sessionsDetailsSeparator`); the guest walls use `context.l10n`.
- Done: `MaintenanceTimeFormat.dateTime` lets `intl` join the date and the time for the locale.
- Kept: the Markdown punctuation in `legal_text_block.dart` (a list bullet, `: `, the link address in brackets) is formatting, not copy, and `legalLanguageName` shows the code only for a language the app has no name for.

**Forms**
- Done: `keyboardType: TextInputType.name` in `registration_profile_screen.dart` and `profile_editor_form.dart`.

**Accessibility in code**
- Done: a session row offers "End session" as a custom semantics action next to the swipe, and has a test.
- Done: `NotificationItem` takes `typeLabel`, read out for its glyph; `notificationKindLabel` moved to `client_notifications/common` for its second user.

**Done when:** `make check` passes, the `nogms` check passes, and the screens listed under WP4 lay out at tablet width and in landscape.

### WP8: Tests

**Status: Done.**
- Every listed screen has a guideline check and a 200 % text check at 360 dp. The wrapper screens (`AuthWrapperScreen`, `PhoneVerificationWrapperScreen`, `RegistrationScreen`) only host an outlet; the tests of the screens they show load them through their wrapper routes. `RootNavigationScreen` and `MainNavigationScreen` are covered by the tab tests, which render inside them.
- The Home tab overflowed at 200 % text and now scrolls.
- Kept: the guideline check of the three app tabs is skipped (signed in and guest). It fails only on the unlabelled buttons of the third-party widget inspector in `DebugOverlay`, which shows in debug builds only; the 200 % text check runs on every tab.
- The named test doubles are mocktail mocks now (also `_StateUserReader` in the session end coordinator test).
- Missing `ButtonStatus` transitions are tested: phone verification code, phone and link Blocs, profile editor save, data export request and refresh, photo removal, and a second Retry failure in the preferences Blocs.

The original plan:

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
- [ ] `dart analyze` reports no error or warning with the new lints enabled (20 infos remain from before this work), and `make check`, `check_leftovers.dart`, every package's tests and `dart test test/tool` pass.
- [x] Every feature of every module and of `shared` is listed in `architecture.yaml`, does one job, and imports another feature only through a declared dependency's layer files.
- [x] No `Cubit` is left; every Bloc holds only `StateStatus`, `FieldState`, returned data and one `ButtonStatus` per button; no Bloc holds business logic.
- [x] No widget derives state or keeps a `setState` copy of Bloc state.
- [x] No literal path or cross-module route object is left.
- [x] Every model is in its own folder, extends its entity and converts with `fromEntity`; no domain file imports Flutter.
- [x] The `gms` and `nogms` Android builds exist, `Env.services` carries `gms` or `no-gms`, the `gms` builds push through Firebase on iOS and Android, and the `nogms` build contains no Google services code (the Android and iOS builds are checked in CI).
- [x] Every screen adapts to tablet widths and landscape, and Android is no longer locked to portrait.
- [x] Every screen has an accessibility test at 200 % text on 360 dp (the guideline check of the three app tabs is skipped, see WP8).

## Out of scope

- New product features (other sign-in methods, offline storage, remote config and the like).
- Store-specific SDKs for devices without Google services (D7).
- Golden images, which change as a consequence and are regenerated with the `Update Goldens` workflow.
