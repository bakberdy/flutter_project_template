import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:client_app/app/localization/app_localization_config.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/session_end_coordinator.dart';
import 'package:client_app/src/shell/main_navigation_screen.dart';
import 'package:client_app/src/shell/pending_tab_selection.dart';
// The blocs of the flow steps are internal to client_auth; `testing.dart`
// gives the test their types to mock, the way the app's DI provides them.
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/testing.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/route_stack.dart';

class _MockUserBloc extends Mock implements UserBloc {}

class _MockPendingWriter extends Mock implements PendingIntentWriter {}

class _MockAppUpdateBloc extends Mock implements AppUpdateBloc {}

class _MockMaintenanceBloc extends Mock implements MaintenanceBloc {}

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockRestrictionHolder extends Mock implements AccountRestrictionHolder {}

class _MockFeedBloc extends Mock implements FeedBloc {}

class _MockFeedModeBloc extends Mock implements FeedModeBloc {}

class _MockPopularPlacesBloc extends Mock implements PopularPlacesBloc {}

class _MockNearYouBloc extends Mock implements NearYouBloc {}

class _MockFeedFiltersBloc extends Mock implements FeedFiltersBloc {}

class _MockFeedSaveBloc extends Mock implements FeedSaveBloc {}

class _MockFilterOptionsBloc extends Mock implements FilterOptionsBloc {}

class _MockAuthPhoneBloc extends Mock implements AuthPhoneBloc {}

class _MockAuthProviderBloc extends Mock implements AuthProviderBloc {}

class _MockRegistrationBloc extends Mock implements RegistrationBloc {}

UserState _signedInAs(String id) => UserState(
  user: User(
    id: id,
    email: 'user@example.com',
    role: UserRole.user,
    status: UserStatus.active,
    isVerified: true,
    createdAt: DateTime.utc(2026),
  ),
  status: const StateStatus.success(),
);

final _signedIn = _signedInAs('user-1');
final _otherUser = _signedInAs('user-2');

void main() {
  setUpAll(() {
    registerFallbackValue(const FeedEvent.started());
    registerFallbackValue(const PopularPlacesEvent.started());
    registerFallbackValue(const NearYouEvent.started());
    registerFallbackValue(const FeedSaveEvent.toggled('e', saved: true));
    registerFallbackValue(const FeedModeEvent.started());
    registerFallbackValue(const FeedFiltersEvent.started());
    registerFallbackValue(const FilterOptionsEvent.started(languageCode: 'en'));
  });

  usePackageAssets();

  late _MockUserBloc userBloc;
  late _MockAppUpdateBloc appUpdateBloc;
  late _MockMaintenanceBloc maintenanceBloc;
  late StreamController<UserState> userStates;
  late UserState userState;
  late ClientAppRouter router;
  late SessionEndCoordinator coordinator;
  late ApiClientFactory factory;
  late _MockTokenStorage tokenStorage;
  late _MockRestrictionHolder restrictionHolder;
  late int otherAccountSignIns;
  late int pagesClosed;

  setUpAll(() {
    registerFallbackValue(const UserEvent.refreshUser());
  });

  setUp(() {
    userBloc = _MockUserBloc();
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
    userStates = StreamController<UserState>.broadcast();
    userState = _signedIn;
    when(() => userBloc.state).thenAnswer((_) => userState);
    when(() => userBloc.stream).thenAnswer((_) => userStates.stream);
    when(() => userBloc.close()).thenAnswer((_) async {});
    // The Feed tab (Story 103.3) owns a bloc from DI; here it stays loading.
    final feedBloc = _MockFeedBloc();
    when(() => feedBloc.state).thenReturn(const FeedState());
    when(() => feedBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedBloc.close).thenAnswer((_) async {});
    when(() => feedBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedBloc>(feedBloc);
    final feedModeBloc = _MockFeedModeBloc();
    when(() => feedModeBloc.state).thenReturn(const FeedModeState());
    when(() => feedModeBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedModeBloc.close).thenAnswer((_) async {});
    when(() => feedModeBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedModeBloc>(feedModeBloc);
    final popularPlacesBloc = _MockPopularPlacesBloc();
    when(() => popularPlacesBloc.state).thenReturn(const PopularPlacesState());
    when(() => popularPlacesBloc.stream)
        .thenAnswer((_) => const Stream.empty());
    when(popularPlacesBloc.close).thenAnswer((_) async {});
    when(() => popularPlacesBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<PopularPlacesBloc>(popularPlacesBloc);
    final nearYouBloc = _MockNearYouBloc();
    when(() => nearYouBloc.state).thenReturn(const NearYouState());
    when(() => nearYouBloc.stream).thenAnswer((_) => const Stream.empty());
    when(nearYouBloc.close).thenAnswer((_) async {});
    when(() => nearYouBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<NearYouBloc>(nearYouBloc);
    final feedFiltersBloc = _MockFeedFiltersBloc();
    when(() => feedFiltersBloc.state).thenReturn(const FeedFiltersState());
    when(() => feedFiltersBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedFiltersBloc.close).thenAnswer((_) async {});
    when(() => feedFiltersBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedFiltersBloc>(feedFiltersBloc);
    // The feed cards' Save toggle (M-08) owns a bloc from DI; it stays idle.
    final feedSaveBloc = _MockFeedSaveBloc();
    when(() => feedSaveBloc.state).thenReturn(const FeedSaveState());
    when(() => feedSaveBloc.stream).thenAnswer((_) => const Stream.empty());
    when(feedSaveBloc.close).thenAnswer((_) async {});
    when(() => feedSaveBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FeedSaveBloc>(feedSaveBloc);
    final filterOptionsBloc = _MockFilterOptionsBloc();
    when(() => filterOptionsBloc.state).thenReturn(const FilterOptionsState());
    when(() => filterOptionsBloc.stream)
        .thenAnswer((_) => const Stream.empty());
    when(filterOptionsBloc.close).thenAnswer((_) async {});
    when(() => filterOptionsBloc.add(any())).thenReturn(null);
    GetIt.instance.registerSingleton<FilterOptionsBloc>(filterOptionsBloc);
    final authPhoneBloc = _MockAuthPhoneBloc();
    when(() => authPhoneBloc.state).thenReturn(const AuthPhoneState());
    when(() => authPhoneBloc.stream).thenAnswer((_) => const Stream.empty());
    when(authPhoneBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<AuthPhoneBloc>(authPhoneBloc);
    final authProviderBloc = _MockAuthProviderBloc();
    when(() => authProviderBloc.state).thenReturn(
      const AuthProviderState(appleAvailable: false, googleAvailable: false),
    );
    when(() => authProviderBloc.stream).thenAnswer((_) => const Stream.empty());
    when(authProviderBloc.close).thenAnswer((_) async {});
    GetIt.instance.registerSingleton<AuthProviderBloc>(authProviderBloc);
    // The registration after a number with no account: loaded, on its first
    // step.
    final registrationBloc = _MockRegistrationBloc();
    when(() => registrationBloc.state).thenReturn(
      RegistrationState(
        loadStatus: const StateStatus.success(),
        data: RegistrationData(
          documents: [
            for (final type in LegalDocumentType.values)
              LegalDocument(type: type, version: '1.0', title: type.name),
          ],
          cities: const [
            CatalogCity(
              id: '2a28dc09-fb56-53ec-ad97-5bca5d84256a',
              slug: 'almaty',
              name: 'Almaty',
              isDefault: true,
            ),
          ],
          categories: const [],
          defaultCityId: '2a28dc09-fb56-53ec-ad97-5bca5d84256a',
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

  Future<void> pumpApp(WidgetTester tester, {UserState? state}) async {
    userState = state ?? _signedIn;
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The phone sign-in hero animation loops forever; reduced motion lets
    // `pumpAndSettle` finish (the same setting the client_auth harness uses).
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final pendingWriter = _MockPendingWriter();
    router = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => userState.user != null,
        isPhoneVerified: () => false,
        pendingWriter: pendingWriter,
        sessionEnded: () => coordinator.sessionEnded,
      ),
    );
    addTearDown(router.dispose);
    final pendingTabs = PendingTabSelection();
    addTearDown(pendingTabs.dispose);
    factory = ApiClientFactory(tokenStorage: tokenStorage, talker: Talker());
    coordinator = SessionEndCoordinator(
      userBloc: userBloc,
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
            value: UserBlocCurrentUserReader(userBloc),
          ),
          RepositoryProvider<PendingIntentWriter>.value(value: pendingWriter),
          RepositoryProvider.value(value: pendingTabs),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<UserBloc>.value(value: userBloc),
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

  /// A form pushed over the Feed tab, the way a feature screen is.
  Future<void> openForm(WidgetTester tester) async {
    Navigator.of(tester.element(find.text('Loading events'))).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: TextField(key: Key('form'))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('form')), 'My meetup');
  }

  testWidgets('a forced sign-out forgets a held restriction', (tester) async {
    await pumpApp(tester);

    unawaited(coordinator.handle(SessionEndReason.revoked));
    await tester.pumpAndSettle();

    verify(restrictionHolder.clear).called(1);
  });

  testWidgets('an expired session asks to sign in over the same screen and '
      'keeps the form values (AC13)', (tester) async {
    await pumpApp(tester);
    await openForm(tester);
    final shell = tester.state(
      find.byType(MainNavigationScreen, skipOffstage: false),
    );

    unawaited(coordinator.handle(SessionEndReason.expired));
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsOneWidget);
    expect(find.text('My meetup'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expectRouteShown(router, AuthWrapperRoute.name);
    expect(find.widgetWithText(DsAppBar, 'Sign in'), findsOneWidget);

    // The user signs in again: the flow closes onto the same screen.
    expect(coordinator.completeReSignIn(), isTrue);
    await tester.pump();
    verify(() => userBloc.add(any())).called(1);
    userStates.add(_signedIn);
    await tester.pumpAndSettle();

    expectRouteGone(router, AuthWrapperRoute.name);
    expect(find.widgetWithText(DsAppBar, 'Sign in'), findsNothing);
    expect(find.text('My meetup'), findsOneWidget);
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

    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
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

    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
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
    verifyNever(() => userBloc.add(any()));

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('You were signed out'), findsNothing);
    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
  });

  testWidgets('a guest sees no dialog, only a reload', (tester) async {
    await pumpApp(
      tester,
      state: const UserState(status: StateStatus.success()),
    );

    await coordinator.handle(SessionEndReason.expired);
    await tester.pumpAndSettle();

    expect(find.text('Your session has expired'), findsNothing);
    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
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

  testWidgets('another account signing in lands on the Feed, not on the '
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

    expect(find.text('My meetup'), findsNothing);
    expect(find.text('Loading events'), findsOneWidget);
    // The pending intent of the previous account is forgotten (D6), and the
    // pages above the shell close (D4).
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

    verify(() => userBloc.add(any())).called(1);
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
    var streamReads = 0;
    when(() => userBloc.stream).thenAnswer((_) {
      streamReads++;
      throw StateError('bloc broke');
    });
    coordinator.completeReSignIn();
    await tester.pumpAndSettle();

    expect(streamReads, 1);
    expectRouteGone(router, AuthWrapperRoute.name);
  });

  testWidgets(
    'a number with no account swaps the sign-in for the registration: '
    'the flow stays open and the stale user stays until it closes (D7)',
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
      verifyNever(() => userBloc.add(any()));
      expect(pagesClosed, 0, reason: 'not guest mode: the flow is still open');
      expect(coordinator.sessionEnded, isTrue, reason: 'the stale user stays');

      // Leaving the registration without completing it is guest mode.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expectRouteGone(router, RegistrationRoute.name);
      verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
      expect(pagesClosed, 1);
    },
  );

  testWidgets('the registration that follows the swap ends the re-sign-in: '
      'another account closes the pages (D4, D7)', (tester) async {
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
    userState = const UserState(status: StateStatus.success());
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
    when(() => userBloc.add(any())).thenAnswer((invocation) {
      log.add('bloc:${invocation.positionalArguments.single}');
    });
    final bareRouter = ClientAppRouter(
      routeGuard: ClientAppRouteGuard(
        isSignedIn: () => true,
        isPhoneVerified: () => false,
        pendingWriter: _MockPendingWriter(),
      ),
    );
    addTearDown(bareRouter.dispose);
    coordinator = SessionEndCoordinator(
      userBloc: userBloc,
      router: bareRouter,
      context: () => null,
      forgetIntent: () async => log.add('forget'),
    );

    await coordinator.signOut();

    expect(log, ['forget', 'bloc:${const UserEvent.logout()}']);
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
        pendingWriter: _MockPendingWriter(),
      ),
    );
    addTearDown(bareRouter.dispose);
    coordinator = SessionEndCoordinator(
      userBloc: userBloc,
      router: bareRouter,
      context: () => bare,
    );

    await coordinator.handle(SessionEndReason.revoked);

    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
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
              'details': {'status_code': 401, 'error_code': 'SESSION_REVOKED'},
            }),
          );
        await request.response.close();
      });
      final client = factory.createProtected(
        config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
      );
      try {
        await client.get<void>('/v1/users/me');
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
