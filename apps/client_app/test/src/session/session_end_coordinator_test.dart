import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:client_app/app/localization/app_localization_config.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/session_end_coordinator.dart';
import 'package:client_app/src/shell/main_navigation_screen.dart';
// The blocs of the flow steps are internal to client_auth; `testing.dart`
// gives the test their types to mock, the way the app's DI provides them.
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/testing.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/src/core/sample/sample_api_error_interpreter.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/route_stack.dart';

/// Asks the test server, which refuses everything: the refresh fails and the
/// session ends.
class _MockSessionRefresher extends Mock implements SessionRefresher {}

/// A refresher that asks the test server, which refuses every request.
SessionRefresher _serverSessionRefresher() {
  final refresher = _MockSessionRefresher();
  when(
    () => refresher.refresh(
      dio: any(named: 'dio'),
      refreshToken: any(named: 'refreshToken'),
    ),
  ).thenAnswer((invocation) async {
    final dio = invocation.namedArguments[#dio] as Dio;
    await dio.post<void>('/session/refresh');
    throw StateError('The test server refuses every request');
  });
  return refresher;
}

class _MockWatchUser extends Mock implements WatchCurrentUserUseCase {}

class _MockRefreshUser extends Mock implements RefreshCurrentUserUseCase {}

class _MockLogOut extends Mock implements LogOutUseCase {}

class _MockUserReader extends Mock implements CurrentUserReader {}

/// A reader of the user in [state], whatever it is when asked.
CurrentUserReader _stateUserReader(CurrentUserState Function() state) {
  final reader = _MockUserReader();
  when(() => reader.userId).thenAnswer((_) => state().user?.id);
  when(() => reader.displayName).thenAnswer((_) => state().user?.displayName);
  return reader;
}

class _MockAppUpdateBloc extends Mock implements AppUpdateBloc {}

class _MockMaintenanceBloc extends Mock implements MaintenanceBloc {}

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockRestrictionHolder extends Mock implements AccountRestrictionHolder {}

class _MockSignInBloc extends Mock implements SignInBloc {}

class _MockRegistrationBloc extends Mock implements RegistrationBloc {}

CurrentUserState _signedInAs(String id) => CurrentUserState(
  user: User(
    id: id,
    email: 'user@example.com',
    status: UserStatus.active,
    isVerified: true,
    createdAt: DateTime.utc(2026),
  ),
  status: const StateStatus.success(),
);

final _signedIn = _signedInAs('user-1');
// What the current-user use cases hold when user-2 replaces user-1.
final _otherUser = _signedIn.loaded(_signedInAs('user-2').user);

void main() {
  setUpAll(() => registerFallbackValue(Dio()));

  usePackageAssets();

  late _MockWatchUser watchUser;
  late _MockRefreshUser refreshUser;
  late _MockLogOut logOut;
  late _MockAppUpdateBloc appUpdateBloc;
  late _MockMaintenanceBloc maintenanceBloc;
  late StreamController<CurrentUserState> userStates;
  late CurrentUserState userState;
  late ClientAppRouter router;
  late SessionEndCoordinator coordinator;
  late ApiClientFactory factory;
  late _MockTokenStorage tokenStorage;
  late _MockRestrictionHolder restrictionHolder;
  late int otherAccountSignIns;
  late int pagesClosed;

  setUp(() {
    watchUser = _MockWatchUser();
    refreshUser = _MockRefreshUser();
    when(() => refreshUser()).thenAnswer((_) async {});
    logOut = _MockLogOut();
    // The log-out never ends here: the coordinator does not wait for it.
    when(
      () => logOut(const NoParams()),
    ).thenAnswer((_) => Completer<Never>().future);
    // Nothing to say about the app version in these tests.
    maintenanceBloc = _MockMaintenanceBloc();
    when(() => maintenanceBloc.state).thenReturn(const MaintenanceState());
    when(() => maintenanceBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => maintenanceBloc.close()).thenAnswer((_) async {});
    appUpdateBloc = _MockAppUpdateBloc();
    when(() => appUpdateBloc.state).thenReturn(const AppUpdateState());
    when(() => appUpdateBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => appUpdateBloc.close()).thenAnswer((_) async {});
    tokenStorage = _MockTokenStorage();
    restrictionHolder = _MockRestrictionHolder();
    otherAccountSignIns = 0;
    pagesClosed = 0;
    when(tokenStorage.getAccessToken).thenAnswer((_) async => 'access');
    when(tokenStorage.getRefreshToken).thenAnswer((_) async => 'refresh');
    when(tokenStorage.containsRefreshToken).thenAnswer((_) async => true);
    when(tokenStorage.clearTokens).thenAnswer((_) async {});
    userStates = StreamController<CurrentUserState>.broadcast();
    userState = _signedIn;
    when(() => watchUser.current).thenAnswer((_) => userState);
    when(() => watchUser()).thenAnswer((_) => userStates.stream);
    // A refresh ends with the next state that is not loading; null once the
    // user's holder is gone.
    when(() => refreshUser.refreshed()).thenAnswer(
      (_) => userStates.stream.cast<CurrentUserState?>().firstWhere(
        (state) => state != null && !state.status.isLoading,
        orElse: () => null,
      ),
    );
    final signInBloc = _MockSignInBloc();
    when(() => signInBloc.state).thenReturn(const SignInState());
    when(() => signInBloc.stream).thenAnswer((_) => const Stream.empty());
    when(signInBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<SignInBloc>(signInBloc);
    // The registration after a number with no account: loaded, on its first
    // step.
    final registrationBloc = _MockRegistrationBloc();
    when(() => registrationBloc.state).thenReturn(
      const RegistrationState(
        loadStatus: StateStatus.success(),
        data: RegistrationData(
          consents: [
            ConsentDocument(
              id: 'terms',
              title: 'Terms',
              version: '1.0',
              isRequired: true,
            ),
          ],
        ),
      ),
    );
    when(() => registrationBloc.stream).thenAnswer((_) => const Stream.empty());
    when(registrationBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<RegistrationBloc>(registrationBloc);
  });

  tearDown(() async {
    coordinator.dispose();
    if (!userStates.isClosed) await userStates.close();
    await GetIt.instance.reset();
  });

  Future<void> pumpApp(WidgetTester tester, {CurrentUserState? state}) async {
    userState = state ?? _signedIn;
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The phone sign-in hero animation loops forever; reduced motion lets
    // `pumpAndSettle` finish (the same setting the client_auth harness uses).
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    router = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => userState.user != null,
        isPhoneVerified: () => false,
        saveIntent: (_) async {},
        sessionEnded: () => coordinator.sessionEnded,
      ),
    );
    addTearDown(router.dispose);
    final requestedTab = ValueNotifier<ClientMainTab?>(null);
    addTearDown(requestedTab.dispose);
    // The shell reads the tab the session start asks for from the container.
    sl.registerSingleton<ValueNotifier<ClientMainTab?>>(
      requestedTab,
      instanceName: requestedTabName,
    );
    addTearDown(
      () => sl.unregister<ValueNotifier<ClientMainTab?>>(
        instanceName: requestedTabName,
        disposingFunction: (_) {},
      ),
    );
    factory = ApiClientFactory(
      tokenStorage: tokenStorage,
      talker: Talker(),
      refresher: _serverSessionRefresher(),
      errors: const SampleApiErrorInterpreter(),
    );
    coordinator = SessionEndCoordinator(
      watchUser: watchUser,
      refreshUser: refreshUser,
      logOut: logOut,
      router: router,
      context: () => router.navigatorKey.currentContext,
      restrictionHolder: restrictionHolder,
      forgetIntent: () async => otherAccountSignIns++,
      closePages: () => pagesClosed++,
    )..bind(factory);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CurrentUserReader>.value(
            value: _stateUserReader(() => userState),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<CurrentUserBloc>(
              create: (_) =>
                  CurrentUserBloc(watchUser, refreshUser)
                    ..add(const CurrentUserEvent.started()),
            ),
            BlocProvider<AppUpdateBloc>.value(value: appUpdateBloc),
            BlocProvider<MaintenanceBloc>.value(value: maintenanceBloc),
          ],
          child: MaterialApp.router(
            routerConfig: router.config(),
            theme: DsTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates:
                AppLocalizationConfig.appLocalizationsDelegates,
            supportedLocales: AppLocalizationConfig.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A form pushed over the Home tab, the way a feature screen is.
  Future<void> openForm(WidgetTester tester) async {
    Navigator.of(tester.element(find.text('Your app starts here'))).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: TextField(key: Key('form'))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('form')), 'My draft');
  }

  testWidgets('a forced sign-out forgets a held restriction', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.revoked));
    await tester.pumpAndSettle();

    verify(restrictionHolder.clear).called(1);
  });

  testWidgets('an expired session asks to sign in over the same screen and '
      'keeps the form values', (tester) async {
    await pumpApp(tester);
    await openForm(tester);
    final shell = tester.state(
      find.byType(MainNavigationScreen, skipOffstage: false),
    );

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsOneWidget);
    expect(find.text('My draft'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expectRouteShown(router, AuthWrapperRoute.name);
    expect(find.widgetWithText(DsAppBar, 'Sign in'), findsOneWidget);

    // The user signs in again: the flow closes onto the same screen.
    expect(coordinator.completeReSignIn(), isTrue);
    await tester.pump();
    verify(() => refreshUser.refreshed()).called(1);
    userStates.add(_signedIn);
    await tester.pumpAndSettle();

    expectRouteGone(router, AuthWrapperRoute.name);
    expect(find.widgetWithText(DsAppBar, 'Sign in'), findsNothing);
    expect(find.text('My draft'), findsOneWidget);
    expect(
      tester.state(find.byType(MainNavigationScreen, skipOffstage: false)),
      same(shell),
    );
    expect(otherAccountSignIns, 0);
    expect(pagesClosed, 0, reason: 'the same account keeps its pages');
  });

  testWidgets('Not now ends in guest mode', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    verify(() => refreshUser()).called(1);
    expectRouteGone(router, AuthWrapperRoute.name);
  });

  testWidgets('closing the sign-in flow without signing in ends in guest '
      'mode', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expectRouteShown(router, AuthWrapperRoute.name);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expectRouteGone(router, AuthWrapperRoute.name);

    verify(() => refreshUser()).called(1);
    expect(pagesClosed, 1, reason: 'guest mode closes the pages above');
  });

  testWidgets('a revoked session shows one popup, then guest mode (A19)', (
    tester,
  ) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.revoked));
    unawaited(coordinator.handle(SessionEndReason.revoked));
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();

    expect(find.text('You were signed out'), findsOneWidget);
    verifyNever(() => refreshUser());

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('You were signed out'), findsNothing);
    verify(() => refreshUser()).called(1);
  });

  testWidgets('a guest sees no dialog, only a reload', (tester) async {
    await pumpApp(
      tester,
      state: const CurrentUserState(status: StateStatus.success()),
    );

    await coordinator.handle(SessionEndReason.expired);
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsNothing);
    verify(() => refreshUser()).called(1);
  });

  testWidgets('a second report after Not now opens no second dialog', (
    tester,
  ) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    // The stale screen's late 401, while the user is still the stale one.
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsNothing);

    // Another account signs in: a later end is reported again.
    userStates.add(_otherUser);
    await tester.pump();
    userState = _otherUser;
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsOneWidget);
  });

  testWidgets('another account signing in lands on Home, not on the '
      'previous form', (tester) async {
    await pumpApp(tester);
    await openForm(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    coordinator.completeReSignIn();
    await tester.pump();
    userState = _otherUser;
    userStates.add(_otherUser);
    await tester.pumpAndSettle();

    expect(find.text('My draft'), findsNothing);
    expect(find.text('Your app starts here'), findsOneWidget);
    // The pending intent of the previous account is forgotten and the pages
    // above the shell close.
    expect(otherAccountSignIns, 1);
    expect(pagesClosed, 1);
  });

  testWidgets('the authenticated event closes the flow and frees the '
      'coordinator, once', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(coordinator.completeReSignIn(), isTrue);
    expect(coordinator.completeReSignIn(), isTrue);
    await tester.pump();
    userStates.add(_signedIn);
    await tester.pumpAndSettle();

    verify(() => refreshUser.refreshed()).called(1);
    expectRouteGone(router, AuthWrapperRoute.name);

    // Not busy any more: a new session end shows the dialog again.
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    expect(find.text('Your session has expired'), findsOneWidget);
  });

  testWidgets('a failing user refresh still closes the flow', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    when(() => refreshUser.refreshed()).thenThrow(StateError('broke'));
    coordinator.completeReSignIn();
    await tester.pumpAndSettle();

    verify(() => refreshUser.refreshed()).called(1);
    verify(() => refreshUser()).called(1);
    expectRouteGone(router, AuthWrapperRoute.name);
  });

  testWidgets(
    'a number with no account swaps the sign-in for the registration: '
    'the flow stays open and the stale user stays until it closes',
    (tester) async {
      await pumpApp(tester);
      unawaited(coordinator.handle(SessionEndReason.expired));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expectRouteShown(router, AuthWrapperRoute.name);

      // The sign-in flow opens the registration, as `routeSignInOutcome` does.
      unawaited(router.pushPath(ClientAuthPaths.signUp));
      await tester.pumpAndSettle();

      expectRouteShown(router, RegistrationRoute.name);
      expectRouteGone(router, AuthWrapperRoute.name);
      verifyNever(() => refreshUser());
      expect(pagesClosed, 0, reason: 'not guest mode: the flow is still open');
      expect(coordinator.sessionEnded, isTrue, reason: 'the stale user stays');

      // Leaving the registration without completing it is guest mode.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expectRouteGone(router, RegistrationRoute.name);
      verify(() => refreshUser()).called(1);
      expect(pagesClosed, 1);
    },
  );

  testWidgets('the registration that follows the swap ends the re-sign-in: '
      'another account closes the pages', (tester) async {
    await pumpApp(tester);
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    unawaited(router.pushPath(ClientAuthPaths.signUp));
    await tester.pumpAndSettle();

    coordinator.completeReSignIn();
    await tester.pump();
    userState = _otherUser;
    userStates.add(_otherUser);
    await tester.pumpAndSettle();

    expectRouteGone(router, RegistrationRoute.name);
    expect(pagesClosed, 1);
    expect(otherAccountSignIns, 1);
    expect(coordinator.sessionEnded, isFalse);
  });

  testWidgets('a re-sign-in whose user loads as a guest closes the pages', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(coordinator.completeReSignIn(), isTrue);
    await tester.pump();
    userState = const CurrentUserState(status: StateStatus.success());
    userStates.add(userState);
    await tester.pumpAndSettle();

    expectRouteGone(router, AuthWrapperRoute.name);
    expect(pagesClosed, 1);
    expect(otherAccountSignIns, 0);
  });

  testWidgets('an app that goes away during a re-sign-in leaves its router '
      'alone', (tester) async {
    await pumpApp(tester);
    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(coordinator.completeReSignIn(), isTrue);
    coordinator.dispose();
    // Not awaited: the controller belongs to the zone outside the test.
    unawaited(userStates.close());
    await tester.pumpAndSettle();

    expectRouteShown(router, AuthWrapperRoute.name);
    expect(pagesClosed, 0);
    expect(tester.takeException(), isNull);
  });

  test('signing out forgets the intent first, then logs out', () async {
    final log = <String>[];
    when(() => logOut(const NoParams())).thenAnswer((_) {
      log.add('log out');
      return Completer<Never>().future;
    });
    final bareRouter = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => true,
        isPhoneVerified: () => false,
        saveIntent: (_) async {},
      ),
    );
    addTearDown(bareRouter.dispose);
    coordinator = SessionEndCoordinator(
      watchUser: watchUser,
      refreshUser: refreshUser,
      logOut: logOut,
      router: bareRouter,
      context: () => null,
      forgetIntent: () async => log.add('forget'),
    );

    await coordinator.signOut();

    expect(log, ['forget', 'log out']);
  });

  testWidgets('a popup that cannot be shown still reloads the user', (
    tester,
  ) async {
    late BuildContext bare;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          bare = context;
          return const SizedBox();
        },
      ),
    );
    final bareRouter = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => true,
        isPhoneVerified: () => false,
        saveIntent: (_) async {},
      ),
    );
    addTearDown(bareRouter.dispose);
    coordinator = SessionEndCoordinator(
      watchUser: watchUser,
      refreshUser: refreshUser,
      logOut: logOut,
      router: bareRouter,
      context: () => bare,
    );

    await coordinator.handle(SessionEndReason.revoked);

    verify(() => refreshUser()).called(1);
  });

  testWidgets('a session end through the API client factory shows the '
      'dialog of its reason', (tester) async {
    await pumpApp(tester);
    // The test binding blocks real network; this test talks to a local server.
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);
    late HttpServer server;
    await tester.runAsync(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      // ignore: cascade_invocations, a late assignment cannot be cascaded.
      server.listen((request) async {
        await request.drain<void>();
        request.response
          ..statusCode = 401
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'message': 'Unauthorized',
              'code': 401,
              'details': {'statusCode': 401, 'errorCode': 'SESSION_REVOKED'},
            }),
          );
        await request.response.close();
      });
      final client = factory.createProtected(
        config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
      );
      try {
        await client.get<void>('/profile');
      } on Object {
        // The failure itself is not under test.
      }
      await server.close(force: true);
    });
    await tester.pumpAndSettle();

    expect(find.text('You were signed out'), findsOneWidget);
    expect(find.text('Your session has expired'), findsNothing);
  });
}
