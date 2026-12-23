# client_test_support

Test-only fakes, a fake environment and widget-test helpers for the
mobile app (`apps/client_app` and `modules/client_*`).

- A **dev dependency** of `apps/client_app` and every `modules/client_*`; never
  imported from a `lib/` (`test/tool/validation/test_support_scope_test.dart`
  checks it).
- The repo rule "no handwritten fakes" is overridden for this package only.
- Import `package:client_test_support/client_test_support.dart`. Import a data
  source interface of a module from its `src/` only inside a fake (with
  `// ignore_for_file: implementation_imports`).

## What a UI test runs on

```
 test ──► ClientFakeEnvironment.create(viewer: ...)
          core (real, on in-memory plugin mocks) + every client module on the
          real container: real blocs, use cases, repositories
          remote data sources  ──► fakes (lib/src/<module>/…)
          every other ApiClient request ──► fails at once, offline
 test ──► pumpClientRoutes(tester, routes:, path:, locale:, size:, textScale:)
          the real screen through the module's real routes, in a
          MaterialApp.router with the real theme and every localization,
          inside what apps/client_app/lib/app/app.dart provides
          ──► ClientTestRouter (what the screen asked the shell to do)
```

Nothing is mocked: a bloc or use case under test is the production class.

## The API

### `ClientFakeEnvironment`

```dart
final env = await ClientFakeEnvironment.create(viewer: ClientViewer.guest);
addTearDown(env.dispose);
await env.setViewer(const ClientViewer.signedIn(phoneVerified: false));
env.viewer;                  // the viewer now
env.apiRequestsWithoutFake;  // 'GET /path' of every request no fake or sample answered
```

`create` resets the global container (`sl`) and `FakeCallControl`: call it in
every test or `setUp`. `logging: true` turns the Talker log on (silent by
default).

`env.secureStorage` is what the secure storage of the device holds; with
`env.secureStorage.broken = true` every call of it fails. `env.restart()` starts
the app again on what this run saved, and `pumpClientApp(restartOf: app)` does
the same with the real app.

The app signs people in through Keycloak. The browser is
`sl<FakeBrowserAuthorizationDataSource>()`: it records what was asked, makes
the viewer signed in, `cancelNext()` closes it, `error` is thrown by the next
try and `hold` keeps it open. For the page that changes the password,
`outcome` says how it ends, `session` whose session it brings back,
`openedPasswordPages` how often it was opened and `endedSessions` which sessions
the app ended; `fakeToken` builds a token with the claims the app reads.
`registerSampleBackend(sl)` gives a running app
sample data for everything a realm does not answer
(`apps/client_app/dev/sample_backend_main.dart`).

### `ClientViewer`: who looks at the screen

| Viewer | Code |
|---|---|
| guest | `ClientViewer.guest` (no tokens, no current user) |
| signed in, active, phone verified | `const ClientViewer.signedIn()` |
| phone not verified | `ClientViewer.signedIn(phoneVerified: false)` |
| suspended | `ClientViewer.suspended(reason:, blockedUntil:)` |
| banned | `ClientViewer.banned(reason:)` |
| deletion pending | `ClientViewer.deletionPending(dueOn: DateTime(...))` |
| deleted | `ClientViewer.deleted()` |

- "Restricted" is not a state of its own in the code: a restricted account is
  suspended or banned (`viewer.isRestricted`).
- `UserStatus.deletionRequested` is the deletion-pending state; its due date
  travels in route arguments (`AccountDeletionRoute.dueOn`) and in the fake of
  the delete-account flow, not in the current-user answer: `viewer.deletionDueOn`
  holds it for fakes.
- The `User` entity has no age field.
- Viewers compare by value but are not `const`-comparable: write the `when:`
  set of a `ShownWhen` without `const`.
- How the viewer reaches the app (nothing is mocked): `setViewer` writes or
  clears the refresh token in the real `TokenStorage`; the fake
  `UserRemoteDataSource` of `shared` (its current-user request) answers with the account
  status and phone; the real `UserBloc` loads that as the `User` every screen
  reads, and for a restricted viewer it also gets the reason and the end date.
  After `setViewer` on a pumped screen call `await shell.refreshViewer(tester)`.
- Fakes that play a server rule ("a guest gets 401") read
  `sl<ClientViewerSession>().viewer` when they answer.

### `pumpClientRoutes` and `ClientTestRouter`

```dart
final shell = await pumpClientRoutes(
  tester,
  routes: clientProfilePublicRoutes,  // the module's real route list
  path: ClientProfilePaths.dataExport,  // an absolute path, as the module's paths class builds it
  locale: const Locale('ru'),         // en (default), ru, kk
  size: clientPhoneSize,              // 360 x 800; clientNarrowPhoneSize is 320 x 640
  textScale: 1.0,                     // 2.0 is 200 %
  wrap: (app) => ...,                 // optional: a provider above everything
);
```

It provides above the router what `app.dart` provides to screens: the real
`UserBloc` (loaded), `LocaleBloc`, `ThemeBloc`, a recording
`NavigationBloc` and `MainTabReselection`. It settles with timed pumps (1 s of fake time) and returns the
handle:

| `ClientTestRouter` | |
|---|---|
| `pushedPaths` | every path a screen asked the shell to open (`pushPath`, `navigatePath`, `context.startSignIn`...), with its query. A path the routes under test do not contain is recorded and answered without opening anything (the screen stays on top); a path they contain opens for real. |
| `signInRequested`, `registrationRequested`, `authWallRequested`, `authRequests` | the sign-in paths a screen opened (`/sign-in?mode=…`); the shell answers them without opening a page |
| `pendingIntent()` | the pending intent a screen saved before asking for sign-in, read from the real `PendingIntentRepository` (null when none) |
| `deletionsRequested` | dates the delete-account flow handed to the shell |
| `currentUser`, `navigation`, `root`, `tabReselection` | the current user as the app sees it, the recording navigation Bloc (its `sent` commands), the real root router (e.g. `shell.root.pushPath(...)`), the tab-reselect signal |
| `refreshViewer(tester)` | re-read the viewer after `env.setViewer` |

**What it is not:** the real app router with its guard (the auth walls of
`ClientAppRouteGuard`, gate paths, the shell, tabs, overlays, deep links) is
tested separately in `apps/client_app`. Here the guard only records. A screen
that needs the tab shell around it is out of scope.

### `pumpClientApp` and `ClientAppHandle`

The whole app, not one screen: it pumps the real `App` (passed in as `app:`
because this package never imports `apps/client_app`) with its real router,
route guard, shell, tabs, walls, overlays and session handling, on the fake
environment. Use it for what only the shell decides: the auth walls, gate
paths, deep links, resume after sign-in, account-state screens.

```dart
final app = await pumpClientApp(
  tester,
  app: const App(),
  registerApp: registerAppObjects, // what the app adds to the container
  viewer: ClientViewer.guest,      // or signedIn, restricted, ...
  locale: const Locale('ru'),      // system locale
  size: clientAppPhoneSize,        // 360 x 800
  textScale: 1.0,
  onboarding: false,               // true: the guest onboarding shows
  initialLink: '/ru/about',      // a cold start from a link
  seed: (env) async {},            // seed the fakes before the first frame
);
await app.open(ClientProfilePaths.dataExport);   // pushPath, then settle
app.shows(AuthWrapperRoute.name);  // on the active route chain?
app.rootStack;                     // names of the root stack, bottom first
app.topRoute;                      // topmost route of the root stack
app.settle();                      // timed pumps, never pumpAndSettle
```

The onboarding is marked done unless `onboarding` is true. The locale and the
text scale are reset after the test; the app and the environment are torn
down by the helper. Related helpers in `lib/src/client_app/`:
`tapMainTab`, `tapVisible`, `signInThroughTheApp`, the session-end adapter
and the shell finders.

### `FakeCallControl`

```dart
final calls = FakeCallControl.instance;
calls.hold(op);                    // the next calls wait
calls.release(op);
calls.calls(op);                   // how many requests reached the fake
calls.totalCalls;                  // all operations together: "nothing was sent"
calls.failNext(op, statusCode: 409, errorCode: 'NAME_TAKEN', times: 1);
calls.failNextOffline(op);         // Dio connection error → NoConnectionFailure
calls.failNextTimeout(op);         // Dio receive timeout → TimeoutFailure
```

`failNext` also takes `type` (`FailureType`), `retryAt`, `blockedUntil`,
`attemptsLeft`, `statusReason`, `deletionDueOn`, `fieldErrors`:
the backend error envelope the real mapping (`ExceptionX.toFailure`) reads.
`fakeClientApiError(...)`, `fakeClientOfflineError()` and
`fakeClientTimeoutError()` build the `DioException` itself (use them inside a
fake that throws on its own rule).

### `expectActionLoadsOnItsButton`

```dart
await expectActionLoadsOnItsButton(
  tester,
  button: find.byKey(const Key('save')),   // exactly one loading-capable widget
  operation: SampleDataExportRemoteDataSource.requestOp,
  failWith: (statusCode: 409, errorCode: 'NAME_TAKEN'),  // omit for success
);
```

Pins the whole rule: one request, this button alone shows the loading state
(label hidden, spinner in its place, same size), a second tap sends nothing, no
other spinner, bar, skeleton or overlay appears, and the button is back to normal
afterwards. Call it once for success and once with `failWith` for every action.
`isLoadingAction` covers `DsButton`, `DsIconButton`, `DsSplitButton`,
`DsSettingsRow`, `DsAvatar`, `DsSearchBar` and
`DsPagination` (`DsFab` and `DsToggleIconButton` have no loading state).
Dialog and sheet actions
(`DsOverlayAction`), `DsBottomAction` and the action of `DsStateView`
render a `DsButton`. `findProgressWidgets()` also counts the
pull-to-refresh spinner (`RefreshProgressIndicator`), `DsProgress`, skeletons
and a loading `DsGallery`. `settleClient(tester)` is the timed pump (never
`pumpAndSettle`: snackbars and spinners never settle).

### `ShownWhen` and `expectShownWhen`

```dart
final matrix = <ShownWhen<ClientViewer>>[
  ShownWhen('Save button',
      when: {member}, finder: () => find.byKey(const Key('save'))),
];
expectShownWhen(matrix, viewer);   // present for `when`, absent from the tree otherwise
```

`T` is a `ClientViewer`, an object status (an enum of the module), or a record
of both.

### Layout matrix

```dart
testClientLayouts('data export page', (tester, layout) async {
  await layout.pump(tester, routes: clientProfilePublicRoutes, path: ClientProfilePaths.dataExport);
});
```

Registers one `testWidgets` per case of `clientLayouts`: the narrow phone
(320 x 640) at text 1.0 and the phone (360 x 800) at text 2.0, each in en, ru and
kk, named `<description> [<layout name>]`, failing with the case name on an
overflow or any other Flutter exception. Create the environment inside the body
(`ClientFakeEnvironment.create(...)`) and seed realistic long data before
`layout.pump`.

## A complete worked example

`modules/client_auth/test/features/sign_in_with_browser/presentation/browser_sign_in_screen_test.dart`
(the sign-in screen): the real screen on the fake environment. Copy it to
start. The package itself is checked by
`modules/client_notifications/test/support/client_test_support_environment_test.dart`
(viewers, shell double, offline data layer, catalog).

## How to write a fake

A fake replaces one `*RemoteDataSource` interface (the interface of the module's
`data/datasources`) and keeps the state a server would keep.

```dart
class FakeSomeRemoteDataSource implements SomeRemoteDataSource {
  FakeSomeRemoteDataSource(this._session);
  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'some_feature.list';
  static const createOp = 'some_feature.create';

  final List<...> _items = [];                 // the "server" state

  /// Seeding: a small method per object status the screens tell apart.
  void seedItem({String id = 'item-1', ItemStatus status = ItemStatus.open}) =>
      _items.add(...);

  @override
  Future<...> list() async {
    await FakeCallControl.instance.enter(listOp);   // FIRST, in every method
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(path: '/items', statusCode: 401, errorCode: 'UNAUTHORIZED');
    }
    return ...;
  }
}
```

- **Naming:** `Fake<Interface>` in `lib/src/<module>/…/fake_<interface>.dart`; one
  public class per file (a project lint); operation constants are
  `static const <method>Op = '<feature>.<method>'`.
- **`enter(op)` first thing in each method**, before any rule, so hold, count and
  failure injection work for every operation.
- **Play the server's rules** you want the screens to meet (statuses,
  error codes, who is let in), and throw `fakeClientApiError` for them: the
  real failure mapping and the screen branch on `errorCode`.
- **Seeding:** a method or constructor argument per state the UI tells apart
  (every object status), reachable from a test through
  `sl<FakeSomeRemoteDataSource>()` (register the fake under its own type too, see
  below).
- **Registration:** in your module's `registerClient<Module>Fakes(GetIt sl)`:
  ```dart
  final fake = FakeSomeRemoteDataSource(sl<ClientViewerSession>());
  sl.registerSingleton<FakeSomeRemoteDataSource>(fake);          // for seeding
  await registerFake<SomeRemoteDataSource>(sl, fake);            // the interface
  ```
  The registration functions run BEFORE the modules start; a module skips any
  type that is already registered (`FakeAwareGetItHelper`). This is needed
  because the modules register repositories as eager singletons that capture the
  data source at start. Do not resolve module classes in a fake's constructor;
  resolve lazily when it answers.
- **No timers in a fake** (`Future.delayed`): widget tests run on a fake clock.
  Use `FakeCallControl.hold` to look at a loading state.
- Fake the data source interface, not the Dio.

## Facts about the app that tests meet

- **Data sources without a fake or a sample answer offline at once** (a
  connection error: `NoConnectionFailure`), so a screen that reads one shows its
  offline state. `env.apiRequestsWithoutFake` lists them; expect it to be empty
  in a finished test.
- **Never `pumpAndSettle`:** snackbars, spinners and the retry loops never
  settle. Use timed pumps (`settleClient`).
- **Real Dio needs the real clock:** a test body that awaits a use case which
  touches an unfaked data source must run it in `tester.runAsync`. Calls that go
  through fakes complete on the fake clock.
- **Timers and streams:** the real blocs and the current-user timeout run for
  real; close what you create (`addTearDown`).
  `pumpClientRoutes` closes the blocs it creates.
- **Plugins** (`image_picker`, `geolocator`, `url_launcher`, `share_plus`,
  `add_2_calendar`, `mobile_scanner`, `screen_brightness`, `app_settings`,
  `image_cropper`)
  are not mocked here; a screen that calls one in a test needs a platform
  channel mock or a seam in the module (add one in the module).
- **Network images** load over the network; widget tests get HTTP 400 for
  them. Expect image error placeholders.
- **Routes needing app-level providers** the pump does not give:
  `NotificationBadgeScope` (read by the app shell and the Notifications tab),
  the app update and maintenance scopes. Pass what a screen needs with `wrap:`.
- `GetIt` is global: tests of one package run sequentially, so
  `ClientFakeEnvironment.create` per test is safe; never run two environments at
  once.
