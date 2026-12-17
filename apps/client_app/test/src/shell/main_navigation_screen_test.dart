import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/app/localization/app_localization_config.dart';
import 'package:client_app/src/router/client_app_route_guard.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/account_state_coordinator.dart';
import 'package:client_app/src/session/app_account_deletion_handler.dart';
import 'package:client_app/src/session/auth_flow_routes.dart';
import 'package:client_app/src/session/session_start_coordinator.dart';
import 'package:client_app/src/shell/bottom_nav_visibility_observer.dart';
import 'package:client_app/src/shell/client_main_navigation_bar.dart';
import 'package:client_app/src/shell/pending_tab_selection.dart';
// The phone step's and the registration's blocs are internal to
// client_auth; the test provides mocks of them the way the app's DI does.
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/testing.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_feed/testing.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_plans/testing.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:clock/clock.dart';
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
import '../../support/path_navigation_harness.dart';
import '../../support/route_stack.dart';

class _MockRouteGuard extends Mock implements ClientAppRouteGuard {}

class _FakeNavigationResolver extends Fake implements NavigationResolver {}

class _MockUserBloc extends Mock implements UserBloc {}

class _MockRestrictionHolder extends Mock implements AccountRestrictionHolder {}

class _MockAppUpdateBloc extends Mock implements AppUpdateBloc {}

class _MockMaintenanceBloc extends Mock implements MaintenanceBloc {}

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

class _MockMyEventsListBloc extends Mock implements MyEventsListBloc {}

class _MockSavedEventsBloc extends Mock implements SavedEventsBloc {}

class _MockNotificationCenterBloc extends Mock
    implements NotificationCenterBloc {}

const _guest = UserState(status: StateStatus.success());

/// The moment the shell goldens are drawn at: the feed greeting follows the
/// hour (15:30 in Almaty is the afternoon) and the fake events start days
/// after it, so the images do not change with the day they are compared on.
final _goldenTime = DateTime.utc(2026, 12, 16, 10, 30);

final _signedIn = UserState(
  user: User(
    id: 'user-1',
    email: 'user@example.com',
    role: UserRole.user,
    status: UserStatus.active,
    isVerified: true,
    createdAt: DateTime.utc(2026),
  ),
  status: const StateStatus.success(),
);

void main() {
  setUpAll(() {
    registerFallbackValue(const PendingAction(type: 'fallback'));
    registerFallbackValue(_FakeNavigationResolver());
    registerFallbackValue(MockStackRouter());
    registerFallbackValue(const UserEvent.refreshUser());
    registerFallbackValue(const FeedEvent.started());
    registerFallbackValue(const PopularPlacesEvent.started());
    registerFallbackValue(const NearYouEvent.started());
    registerFallbackValue(const FeedSaveEvent.toggled('e', saved: true));
    registerFallbackValue(const NotificationCenterStarted());
    registerFallbackValue(const MyEventsListEvent.loaded());
    registerFallbackValue(const SavedEventsEvent.loaded());
    registerFallbackValue(const FeedModeEvent.started());
    registerFallbackValue(const FeedFiltersEvent.started());
    registerFallbackValue(const FilterOptionsEvent.started(languageCode: 'en'));
    // setUp stubs the maintenance bloc for every group, not only the
    // maintenance one, so a single group also runs on its own.
    registerFallbackValue(const MaintenanceEvent.started());
  });

  usePackageAssets();

  late _MockUserBloc userBloc;
  late _MockAppUpdateBloc appUpdateBloc;
  late _MockMaintenanceBloc maintenanceBloc;
  late StreamController<MaintenanceState> maintenanceStates;
  late MaintenanceState maintenanceState;
  late StreamController<AppUpdateState> appUpdateStates;
  late AppUpdateState appUpdateState;
  late StreamController<UserState> userStates;
  late UserState userState;
  late ClientAppRouter appRouter;
  late MockPendingIntentWriter pendingWriter;

  /// The intents the guest wrote before the sign-in opened.
  late List<PendingIntent> written;

  /// The routes a `capturePushes` app was asked to open over the shell; the
  /// guard stops them, so their screens (and DI) are never built.
  late List<RouteMatch<dynamic>> pushed;
  late PendingTabSelection pendingTabs;

  /// The app's sequence after `authenticated`, over the mocked user bloc.
  late SessionStartCoordinator sessionStart;

  /// What resuming the pending intent does after a sign-in.
  late Future<void> Function(User user) onResume;

  setUp(() {
    written = [];
    pushed = [];
    pendingWriter = MockPendingIntentWriter();
    when(() => pendingWriter.write(any())).thenAnswer((invocation) async {
      written.add(invocation.positionalArguments.single as PendingIntent);
    });
    userBloc = _MockUserBloc();
    appUpdateBloc = _MockAppUpdateBloc();
    maintenanceBloc = _MockMaintenanceBloc();
    maintenanceStates = StreamController<MaintenanceState>.broadcast();
    maintenanceState = const MaintenanceState();
    when(() => maintenanceBloc.state).thenAnswer((_) => maintenanceState);
    when(() => maintenanceBloc.stream)
        .thenAnswer((_) => maintenanceStates.stream);
    when(() => maintenanceBloc.close()).thenAnswer((_) async {});
    when(() => maintenanceBloc.add(any())).thenReturn(null);
    appUpdateStates = StreamController<AppUpdateState>.broadcast();
    appUpdateState = const AppUpdateState();
    when(() => appUpdateBloc.state).thenAnswer((_) => appUpdateState);
    when(() => appUpdateBloc.stream).thenAnswer((_) => appUpdateStates.stream);
    when(() => appUpdateBloc.close()).thenAnswer((_) async {});
    userStates = StreamController<UserState>.broadcast();
    userState = _guest;
    when(() => userBloc.state).thenAnswer((_) => userState);
    when(() => userBloc.stream).thenAnswer((_) => userStates.stream);
    when(() => userBloc.close()).thenAnswer((_) async {});
    when(() => userBloc.add(any())).thenReturn(null);
    onResume = (_) async {};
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
    when(
      () => popularPlacesBloc.state,
    ).thenReturn(const PopularPlacesState());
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
    // Loaded: the registration shows its consents step.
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
    // The My events tab of a signed-in user (Story 107.1) stays loading.
    final myEventsListBloc = _MockMyEventsListBloc();
    when(() => myEventsListBloc.state).thenReturn(const MyEventsListState());
    when(() => myEventsListBloc.stream).thenAnswer((_) => const Stream.empty());
    when(myEventsListBloc.close).thenAnswer((_) async {});
    when(() => myEventsListBloc.add(any())).thenReturn(null);
    GetIt.instance.registerFactoryParam<MyEventsListBloc, PlanSection, String>(
      (_, _) => myEventsListBloc,
    );
    final savedEventsBloc = _MockSavedEventsBloc();
    when(() => savedEventsBloc.state).thenReturn(const SavedEventsState());
    when(() => savedEventsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(savedEventsBloc.close).thenAnswer((_) async {});
    when(() => savedEventsBloc.add(any())).thenReturn(null);
    GetIt.instance.registerFactory<SavedEventsBloc>(() => savedEventsBloc);
    // The Notifications tab of a signed-in user (Story 110.1) stays loading.
    final notificationCenterBloc = _MockNotificationCenterBloc();
    when(() => notificationCenterBloc.state)
        .thenReturn(const NotificationCenterState());
    when(() => notificationCenterBloc.stream)
        .thenAnswer((_) => const Stream.empty());
    when(notificationCenterBloc.close).thenAnswer((_) async {});
    when(() => notificationCenterBloc.add(any())).thenReturn(null);
    GetIt.instance.registerFactoryParam<NotificationCenterBloc, String, void>(
      (_, _) => notificationCenterBloc,
    );
  });

  tearDown(() async {
    await userStates.close();
    await appUpdateStates.close();
    await maintenanceStates.close();
    await GetIt.instance.reset();
  });

  Future<void> emitAppUpdate(WidgetTester tester, AppUpdateState state) async {
    appUpdateState = state;
    appUpdateStates.add(state);
    await tester.pumpAndSettle();
  }

  Future<void> emitMaintenance(
    WidgetTester tester,
    MaintenanceState state,
  ) async {
    maintenanceState = state;
    maintenanceStates.add(state);
    await tester.pumpAndSettle();
  }

  Future<void> emitUser(WidgetTester tester, UserState state) async {
    userState = state;
    userStates.add(state);
    await tester.pumpAndSettle();
  }

  /// Pumps the app router with the app's own route guard, or, with
  /// [capturePushes], a guard that stops every route over the shell and
  /// records it in [pushed].
  Future<void> pumpApp(
    WidgetTester tester, {
    UserState? state,
    bool capturePushes = false,
    AppUpdateState appUpdate = const AppUpdateState(),
    bool dark = false,
  }) async {
    userState = state ?? _guest;
    appUpdateState = appUpdate;
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The phone sign-in hero animation loops forever; reduced motion lets
    // `pumpAndSettle` finish (the same setting the client_auth harness uses).
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    pendingTabs = PendingTabSelection();
    addTearDown(pendingTabs.dispose);
    final ClientAppRouteGuard routeGuard;
    if (capturePushes) {
      final guard = _MockRouteGuard();
      when(() => guard.onNavigation(any(), any())).thenAnswer((invocation) {
        final resolver =
            invocation.positionalArguments.first as NavigationResolver;
        final push = resolver.route.name != RootNavigationRoute.name;
        if (push) pushed.add(resolver.route);
        resolver.next(!push);
      });
      routeGuard = guard;
    } else {
      routeGuard = ClientAppRouteGuard(
        isSignedIn: () => userState.user != null,
        isPhoneVerified: () => false,
        pendingWriter: pendingWriter,
      );
    }
    appRouter = ClientAppRouter(routeGuard: routeGuard);
    addTearDown(appRouter.dispose);
    sessionStart = SessionStartCoordinator(
      userBloc: userBloc,
      completeReSignIn: () => false,
      closeFlows: () => AuthFlowRoutes.close(appRouter),
      closePages: appRouter.popUntilRoot,
      flowLeft: AuthFlowRoutes.untilLeft,
      tabSelection: pendingTabs,
      resumeIntent: (user) => onResume(user),
    );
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
            debugShowCheckedModeBanner: false,
            routerConfig: appRouter.config(),
            builder: (context, child) => MandatoryUpdateOverlay(
              child: MaintenanceOverlay(
                child: child ?? const SizedBox.shrink(),
              ),
            ),
            theme: dark ? DsTheme.dark() : DsTheme.light(),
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

  /// The person completes the flow: the app starts the session (the sequence
  /// after `authenticated`) and the user bloc loads, then ends with [result].
  Future<void> authenticate(WidgetTester tester, UserState result) async {
    unawaited(sessionStart.onAuthenticated());
    await tester.pump();
    await emitUser(tester, const UserState(status: StateStatus.loading()));
    await emitUser(tester, result);
  }

  Finder item(String label) => find.widgetWithText(DsNavigationItem, label);

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(item(label));
    await tester.pumpAndSettle();
  }

  group('maintenance (Story 101.9)', () {
    // 20:00-22:00 Asia/Almaty on 1 Dec = 15:00-17:00 UTC.
    final window = MaintenanceWindow(
      startsAt: DateTime.utc(2026, 12, 1, 15),
      endsAt: DateTime.utc(2026, 12, 1, 17),
    );
    final banner = MaintenanceState(
      notice: MaintenanceNotice.banner(window),
      window: window,
    );
    final blocking = MaintenanceState(blocking: true, window: window);

    setUpAll(() => registerFallbackValue(const MaintenanceEvent.started()));

    testWidgets('nothing is shown without a window', (tester) async {
      await pumpApp(tester);

      expect(find.byType(DsBanner), findsNothing);
      expect(find.textContaining('under maintenance'), findsNothing);
    });

    testWidgets('the banner shows the Almaty times and the feed stays '
        'usable (AC23)', (tester) async {
      await pumpApp(tester);
      await emitMaintenance(tester, banner);

      expect(
        find.text('Planned maintenance Dec 1 20:00–22:00'),
        findsOneWidget,
      );
      expect(item('Feed'), findsOneWidget);
    });

    testWidgets('the close button dismisses the banner', (tester) async {
      await pumpApp(tester);
      await emitMaintenance(tester, banner);

      // The banner's close button (the feed has its own filter button).
      await tester.tap(
        find.descendant(
          of: find.byType(DsBanner),
          matching: find.byType(DsIconButton),
        ),
      );

      verify(() => maintenanceBloc.add(const MaintenanceEvent.dismissed()))
          .called(1);
    });

    testWidgets('a window across midnight shows both dates', (tester) async {
      final longWindow = MaintenanceWindow(
        startsAt: DateTime.utc(2026, 12, 1, 18),
        endsAt: DateTime.utc(2026, 12, 2, 2),
      );
      await pumpApp(tester);
      await emitMaintenance(
        tester,
        MaintenanceState(
          notice: MaintenanceNotice.banner(longWindow),
          window: longWindow,
        ),
      );

      expect(
        find.text('Planned maintenance Dec 1 23:00 – Dec 2 07:00'),
        findsOneWidget,
      );
    });

    testWidgets('the blocking state names the end and Try again asks again', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitMaintenance(tester, blocking);

      expect(
        find.text('The app is under maintenance until Dec 1 22:00'),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      verify(() => maintenanceBloc.add(const MaintenanceEvent.retryRequested()))
          .called(1);
    });

    testWidgets('Try again shows its loading state while the check runs', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitMaintenance(tester, blocking);
      maintenanceState = blocking.copyWith(retrying: true);
      maintenanceStates.add(maintenanceState);
      await tester.pump();
      await tester.pump();

      expect(
        find.text('The app is under maintenance until Dec 1 22:00'),
        findsOneWidget,
      );
      final retry = find.ancestor(
        of: find.text('Try again'),
        matching: find.byType(DsButton),
      );
      expect(tester.widget<DsButton>(retry).loading, isTrue);
      await tester.tap(retry, warnIfMissed: false);
      verifyNever(
        () => maintenanceBloc.add(const MaintenanceEvent.retryRequested()),
      );
    });

    testWidgets('the screen beneath keeps its state and returns after the '
        'state goes (R13)', (tester) async {
      await pumpApp(tester);
      await tapTab(tester, 'My events');
      final before = tester.state<State>(find.byType(GuestWall).first);

      await emitMaintenance(tester, blocking);
      await emitMaintenance(tester, const MaintenanceState());

      expect(find.textContaining('under maintenance'), findsNothing);
      expect(
        tester.state<State>(find.byType(GuestWall).first),
        same(before),
      );
    });

    testWidgets('a mandatory update wins over maintenance', (tester) async {
      await pumpApp(
        tester,
        appUpdate: const AppUpdateState(
          update: AppUpdate.mandatory(storeUrl: 'https://store.example/app'),
        ),
      );
      await emitMaintenance(tester, blocking);

      expect(find.text('Update the app'), findsOneWidget);
    });
  });

  group('session load failure', () {
    const failure = TimeoutFailure(source: 'test');
    const failed = UserState(status: StateStatus.error(failure));
    const loading = UserState(status: StateStatus.loading());

    Finder retry() => find.ancestor(
      of: find.text('Try again'),
      matching: find.byType(DsButton),
    );

    Future<void> emit(WidgetTester tester, UserState state) async {
      userState = state;
      userStates.add(state);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('Try again keeps the error with its button loading', (
      tester,
    ) async {
      await pumpApp(tester);
      await emit(tester, failed);
      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(tester.widget<DsButton>(retry()).loading, isFalse);
      await tester.tap(retry());
      verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);

      await emit(tester, loading);
      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(tester.widget<DsButton>(retry()).loading, isTrue);

      await emit(tester, failed);
      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(tester.widget<DsButton>(retry()).loading, isFalse);

      await emit(tester, loading);
      await emit(tester, _signedIn);
      expect(find.text('Unable to load your session'), findsNothing);
    });

    DsAnswerPage page(WidgetTester tester) => tester.widget<DsAnswerPage>(
      find.ancestor(
        of: find.text('Unable to load your session'),
        matching: find.byType(DsAnswerPage),
      ),
    );

    testWidgets('a server failure shows the error page', (tester) async {
      await pumpApp(tester);
      await emit(tester, failed);

      expect(page(tester).status, DsAnswerPageStatus.error);
      expect(page(tester).primaryActionLabel, 'Try again');
    });

    testWidgets('no connection shows the offline page; Try again retries', (
      tester,
    ) async {
      await pumpApp(tester);
      await emit(
        tester,
        const UserState(
          status: StateStatus.error(NoConnectionFailure(source: 'test')),
        ),
      );

      expect(find.text('Unable to load your session'), findsOneWidget);
      expect(page(tester).status, DsAnswerPageStatus.offline);
      await tester.tap(retry());
      verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
    });

    testWidgets('a first load shows no failure page over the splash', (
      tester,
    ) async {
      await pumpApp(tester);
      await emit(tester, loading);

      expect(find.text('Unable to load your session'), findsNothing);
    });

    testWidgets('a guest whose session reloads keeps the shell and its tab', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');

      await emit(tester, loading);
      expect(find.byType(DsNavigationItem), findsWidgets);
      expectRouteGone(appRouter, SplashRoute.name);
      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );

      await emit(tester, _guest);
      expectRouteGone(appRouter, SplashRoute.name);
      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
    });

    testWidgets('a retry after an error shows the splash, not the shell', (
      tester,
    ) async {
      await pumpApp(tester);
      await emit(tester, failed);
      // The splash animates for ever, so the shell leaves by time.
      await tester.pump(const Duration(seconds: 1));
      expectRouteShown(appRouter, SplashRoute.name);
      expect(find.byType(DsNavigationItem), findsNothing);

      await emit(tester, loading);
      await tester.pump(const Duration(seconds: 1));
      expectRouteShown(appRouter, SplashRoute.name);
      expect(find.byType(DsNavigationItem), findsNothing);

      await emit(tester, _guest);
      expectRouteGone(appRouter, SplashRoute.name);
    });
  });

  group('app update (Story 101.8)', () {
    const optional = AppUpdateState(
      update: AppUpdate.optional(
        latestVersion: '1.4.0',
        storeUrl: 'https://store.example/app',
      ),
    );
    const mandatory = AppUpdateState(
      update: AppUpdate.mandatory(storeUrl: 'https://store.example/app'),
    );

    setUp(() {
      when(() => appUpdateBloc.add(any())).thenReturn(null);
    });

    setUpAll(() => registerFallbackValue(const AppUpdateEvent.started()));

    testWidgets('nothing is shown when the app is up to date', (tester) async {
      await pumpApp(tester);

      expect(find.byType(DsBanner), findsNothing);
      expect(find.text('Update the app'), findsNothing);
    });

    testWidgets('an optional update shows a banner above the feed (AC16)', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitAppUpdate(tester, optional);

      expect(find.byType(DsBanner), findsOneWidget);
      expect(find.text('A new version is available'), findsOneWidget);
      expect(item('Feed'), findsOneWidget);
      expect(find.text('Update the app'), findsNothing);
    });

    testWidgets('Update opens the store and the close button dismisses', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: optional);

      await tester.tap(find.widgetWithText(DsButton, 'Update'));
      verify(() => appUpdateBloc.add(const AppUpdateEvent.openStoreRequested()))
          .called(1);

      // The banner's close button (the feed has its own filter button).
      await tester.tap(
        find.descendant(
          of: find.byType(DsBanner),
          matching: find.byType(DsIconButton),
        ),
      );
      verify(() => appUpdateBloc.add(const AppUpdateEvent.dismissed()))
          .called(1);
    });

    testWidgets('the banner reads "Try again" after the store failed (A24)', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: optional.copyWith(storeFailed: true));

      expect(find.widgetWithText(DsButton, 'Try again'), findsOneWidget);
    });

    testWidgets('the tabs keep their state while the banner comes and goes', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      final before = tester.state<State>(find.byType(GuestWall).first);

      await emitAppUpdate(tester, optional);
      expect(find.byType(DsBanner), findsOneWidget);
      expect(
        tester.state<State>(find.byType(GuestWall).first),
        same(before),
      );

      await emitAppUpdate(tester, const AppUpdateState());
      expect(find.byType(DsBanner), findsNothing);
      expect(
        tester.state<State>(find.byType(GuestWall).first),
        same(before),
      );
    });

    testWidgets('the banner goes when the update is dismissed', (tester) async {
      await pumpApp(tester, appUpdate: optional);

      await emitAppUpdate(tester, const AppUpdateState());

      expect(find.byType(DsBanner), findsNothing);
    });

    testWidgets('a mandatory update blocks with only "Update" (AC17, R15)', (
      tester,
    ) async {
      await pumpApp(tester);
      await emitAppUpdate(tester, mandatory);

      expect(find.text('Update the app'), findsOneWidget);
      expect(find.widgetWithText(DsButton, 'Update'), findsOneWidget);
      expect(find.byType(DsBanner), findsNothing);

      await tester.tap(find.widgetWithText(DsButton, 'Update'));
      verify(() => appUpdateBloc.add(const AppUpdateEvent.openStoreRequested()))
          .called(1);
    });

    testWidgets('a mandatory update has no Back', (tester) async {
      await pumpApp(tester, appUpdate: mandatory);

      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      expect(find.text('Update the app'), findsOneWidget);
    });

    testWidgets('a route and a dialog opened while mandatory stay covered', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );

      showDialog<void>(
        context: navigator.context,
        builder: (_) => const AlertDialog(content: Text('Dialog body')),
      ).ignore();
      navigator
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Pushed page')),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();

      expect(find.text('Dialog body').hitTestable(), findsNothing);
      expect(find.text('Pushed page').hitTestable(), findsNothing);
      expect(find.text('Update the app').hitTestable(), findsOneWidget);
    });

    testWidgets('the content beneath is out of semantics and focus', (
      tester,
    ) async {
      ExcludeSemantics semantics() => tester.widget(
        find
            .descendant(
              of: find.byType(MandatoryUpdateOverlay),
              matching: find.byType(ExcludeSemantics),
            )
            .first,
      );
      ExcludeFocus focus() => tester.widget(
        find
            .descendant(
              of: find.byType(MandatoryUpdateOverlay),
              matching: find.byType(ExcludeFocus),
            )
            .first,
      );
      await pumpApp(tester);
      expect(semantics().excluding, isFalse);
      expect(focus().excluding, isFalse);

      await emitAppUpdate(tester, mandatory);

      expect(semantics().excluding, isTrue);
      expect(focus().excluding, isTrue);
    });

    testWidgets('Back does not pop what is beneath', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byType(DsCreateDestination));
      await tester.pumpAndSettle();
      expectRouteShown(appRouter, AuthWrapperRoute.name);

      await emitAppUpdate(tester, mandatory);
      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      expectRouteShown(appRouter, AuthWrapperRoute.name);
      expect(find.text('Update the app'), findsOneWidget);
    });

    testWidgets('a mandatory update covers the registration walls and nav', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory);

      // The overlay is the topmost layer of the root: a tap where the
      // bottom navigation sits reaches the page, not the bar.
      await tester.tapAt(tester.getCenter(item('Profile')));
      await tester.pumpAndSettle();

      expect(find.byType(RegistrationWall), findsNothing);
      expect(find.text('Update the app'), findsOneWidget);
    });

    testWidgets('"Try again" replaces "Update" after the store failed (A24)', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory.copyWith(storeFailed: true));

      expect(find.widgetWithText(DsButton, 'Try again'), findsOneWidget);
      expect(find.widgetWithText(DsButton, 'Update'), findsNothing);
      expect(find.textContaining("couldn't open the store"), findsOneWidget);
    });

    testWidgets('the blocking state clears once the app is up to date', (
      tester,
    ) async {
      await pumpApp(tester, appUpdate: mandatory);

      await emitAppUpdate(tester, const AppUpdateState());

      expect(find.text('Update the app'), findsNothing);
    });
  });

  group('guest', () {
    testWidgets('lands on the Feed with the five-item navigation', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(ClientMainNavigationBar), findsOneWidget);
      expect(find.byType(DsCreateDestination), findsOneWidget);
      final labels = ['Feed', 'My events', 'Notifications', 'Profile'];
      final xs = [for (final label in labels) tester.getCenter(item(label)).dx];
      final create = tester.getCenter(find.byType(DsCreateDestination)).dx;
      expect(xs[0] < xs[1] && xs[1] < create, isTrue);
      expect(create < xs[2] && xs[2] < xs[3], isTrue);
      expect(find.text('Loading events'), findsOneWidget);
      expect(find.byType(RegistrationWall), findsNothing);
      expectRouteGone(appRouter, AuthWrapperRoute.name);
    });

    testWidgets('the bar is hidden on a route without showBottomNav and '
        'returns on Back', (tester) async {
      await pumpApp(tester);
      expect(find.byType(ClientMainNavigationBar), findsOneWidget);
      final navigator = Navigator.of(
        tester.element(find.byType(ClientMainNavigationBar)),
      );

      // The tab's own stack: a route with no `showBottomNav` meta.
      final tabNavigator = tester
          .stateList<NavigatorState>(find.byType(Navigator))
          .firstWhere((state) => state != navigator);
      tabNavigator
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Pushed page')),
            ),
          )
          .ignore();
      await tester.pumpAndSettle();

      expect(find.text('Pushed page'), findsOneWidget);
      expect(find.byType(ClientMainNavigationBar), findsNothing);

      tabNavigator.pop();
      await tester.pumpAndSettle();

      expect(find.byType(ClientMainNavigationBar), findsOneWidget);
    });

    for (final (tab, title) in [
      ('My events', 'Your meetups will be here'),
      ('Notifications', 'Your notifications will be here'),
      ('Profile', 'Create your profile'),
    ]) {
      testWidgets('sees the registration wall on $tab', (tester) async {
        await pumpApp(tester);

        await tapTab(tester, tab);

        expect(find.text(title), findsOneWidget);
        expect(find.byType(RegistrationWall), findsOneWidget);
        expect(find.byType(ClientMainNavigationBar), findsOneWidget);
        // The profile shell (and its UserProfileBloc from DI) is never
        // built: building it without DI would throw.
        expect(tester.takeException(), isNull);
        expect(find.byType(ProfileScope), findsNothing);
      });
    }

    testWidgets('the wall scrolls behind the floating bar, not cut at it', (
      tester,
    ) async {
      await pumpApp(tester);

      await tapTab(tester, 'My events');

      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final viewport = tester.getRect(
        find
            .descendant(
              of: find.byType(GuestWall),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(viewport.bottom, screenHeight);
      expect(
        viewport.bottom,
        greaterThan(tester.getRect(find.byType(ClientMainNavigationBar)).top),
      );
    });

    testWidgets('⊕ asks for sign-in', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byType(DsCreateDestination));
      await tester.pump();
      await tester.pump();

      expectRouteShown(appRouter, AuthWrapperRoute.name);
    });

    testWidgets('the wall actions save the tab and ask for sign-in', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');

      await tester.ensureVisible(find.text('Register'));
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      expectRouteShown(appRouter, AuthWrapperRoute.name);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Already have an account? Sign in'));
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pumpAndSettle();

      expectRouteShown(appRouter, AuthWrapperRoute.name);
      expect(written, [
        const PendingDestination.tab(ClientMainTab.notifications),
        const PendingDestination.tab(ClientMainTab.notifications),
      ]);
    });

    testWidgets('each wall saves its own tab as the pending destination', (
      tester,
    ) async {
      await pumpApp(tester);
      for (final (label, tab) in [
        ('My events', ClientMainTab.myEvents),
        ('Profile', ClientMainTab.profile),
      ]) {
        await tapTab(tester, label);
        await tester.ensureVisible(find.text('Register'));
        await tester.tap(find.text('Register'));
        await tester.pumpAndSettle();
        expect(written.last, PendingDestination.tab(tab));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('the plus action saves the create_event action, then asks '
        'for sign-in', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byType(DsCreateDestination));
      await tester.pumpAndSettle();

      expect(written, [
        const PendingAction(type: PendingAction.createEventType),
      ]);
      expectRouteShown(appRouter, AuthWrapperRoute.name);
    });

    testWidgets('a pending tab is selected once the user signs in', (
      tester,
    ) async {
      await pumpApp(tester);
      unawaited(appRouter.pushPath(ClientAuthPaths.signInWith()));
      await tester.pumpAndSettle();

      await authenticate(tester, _signedIn);
      pendingTabs.request(ClientMainTab.notifications);
      await tester.pumpAndSettle();

      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
      expect(pendingTabs.requested.value, isNull);
    });

    testWidgets('a pending tab after a registration wins over the Feed', (
      tester,
    ) async {
      await pumpApp(tester);
      unawaited(appRouter.pushPath(ClientAuthPaths.signUp));
      await tester.pumpAndSettle();
      // The pending intent resumes after the user appeared, as the app does.
      onResume = (_) async => pendingTabs.request(ClientMainTab.myEvents);

      await authenticate(tester, _signedIn);

      expect(
        tester.widget<DsNavigationItem>(item('My events')).selected,
        isTrue,
      );
    });

    testWidgets('re-tap scrolls only the active tab to its top', (
      tester,
    ) async {
      await pumpApp(tester);
      ScrollPosition position(String wallTitle) => tester
          .state<ScrollableState>(
            find
                .ancestor(
                  of: find.text(wallTitle, skipOffstage: false),
                  matching: find.byType(Scrollable, skipOffstage: false),
                )
                .first,
          )
          .position;
      const myEvents = 'Your meetups will be here';
      const notifications = 'Your notifications will be here';

      await tapTab(tester, 'My events');
      position(myEvents).jumpTo(150);
      await tapTab(tester, 'Notifications');
      position(notifications).jumpTo(150);
      await tester.pump();

      await tapTab(tester, 'Notifications');

      expect(position(notifications).pixels, 0);
      expect(position(myEvents).pixels, 150);
    });
  });

  group('sign-in flow', () {
    final authScreen = find.widgetWithText(DsAppBar, 'Sign in');

    testWidgets('⊕ stacks sign-in over the shell; close returns to the tab', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');

      await tester.tap(find.byType(DsCreateDestination));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);

      await tester.tap(
        find.descendant(of: authScreen, matching: find.byType(DsIconButton)),
      );
      await tester.pumpAndSettle();

      expect(authScreen, findsNothing);
      expect(find.text('Your notifications will be here'), findsOneWidget);
      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );

      // The request was cleared, so asking again opens the flow again.
      await tester.tap(find.byType(DsCreateDestination));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);
    });

    testWidgets('system Back closes the flow', (tester) async {
      await pumpApp(tester);
      await tapTab(tester, 'My events');
      await tester.ensureVisible(find.text('Register'));
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(authScreen, findsNothing);
      expect(find.text('Your meetups will be here'), findsOneWidget);
    });

    testWidgets('the tab survives the session loading after sign-in', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      await tester.tap(find.byType(DsCreateDestination));
      await tester.pumpAndSettle();
      expect(authScreen, findsOneWidget);

      unawaited(sessionStart.onAuthenticated());
      await tester.pump();
      await emitUser(tester, const UserState(status: StateStatus.loading()));
      expect(authScreen, findsOneWidget);
      await emitUser(tester, _signedIn);

      expect(authScreen, findsNothing);
      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
      expectRouteGone(appRouter, AuthWrapperRoute.name);
    });

    testWidgets('a signed-in user replaces the flow with the shell', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byType(DsCreateDestination));
      await tester.pumpAndSettle();

      await authenticate(tester, _signedIn);
      expect(authScreen, findsNothing);
      expect(find.byType(ClientMainNavigationBar), findsOneWidget);

      // Signing out later lands on the guest Feed without the flow.
      await emitUser(tester, _guest);
      expect(authScreen, findsNothing);
      expect(find.text('Loading events'), findsOneWidget);
    });
  });

  group('another account (Story 1-2)', () {
    UserState other() => UserState(
      user: User(
        id: 'user-2',
        email: 'other@example.com',
        role: UserRole.user,
        status: UserStatus.active,
        isVerified: true,
        createdAt: DateTime.utc(2026),
      ),
      status: const StateStatus.success(),
    );

    testWidgets('a changed user id lands on the Feed', (tester) async {
      await pumpApp(tester, state: _signedIn);
      await tapTab(tester, 'Notifications');
      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );

      await emitUser(tester, other());

      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isFalse,
      );
      expect(find.text('Loading events'), findsOneWidget);
    });

    testWidgets('the same user id keeps the tab', (tester) async {
      await pumpApp(tester, state: _signedIn);
      await tapTab(tester, 'Notifications');

      await emitUser(tester, _signedIn);

      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
    });
  });

  group('registration (Story 101.3)', () {
    final registration = find.widgetWithText(DsAppBar, 'Registration');
    final back = find.descendant(
      of: find.byType(DsAppBar),
      matching: find.byType(DsIconButton),
    );

    testWidgets('replaces the flow; back returns to the same tab', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      await tester.tap(find.byType(DsCreateDestination));
      await tester.pumpAndSettle();

      unawaited(appRouter.pushPath(ClientAuthPaths.signUp));
      await tester.pumpAndSettle();

      expect(registration, findsOneWidget);
      expect(find.widgetWithText(DsAppBar, 'Sign in'), findsNothing);

      await tester.tap(back);
      await tester.pumpAndSettle();

      expect(registration, findsNothing);
      expectRouteGone(appRouter, RegistrationRoute.name);
      expect(find.text('Your notifications will be here'), findsOneWidget);
      expect(
        tester.widget<DsNavigationItem>(item('Notifications')).selected,
        isTrue,
      );
    });

    testWidgets('an expired token returns to the phone step (D6)', (
      tester,
    ) async {
      await pumpApp(tester);
      unawaited(appRouter.pushPath(ClientAuthPaths.signUp));
      await tester.pumpAndSettle();
      expect(registration, findsOneWidget);

      unawaited(appRouter.pushPath(ClientAuthPaths.signInWith()));
      await tester.pumpAndSettle();

      expect(registration, findsNothing);
      expectRouteGone(appRouter, RegistrationRoute.name);
      expect(find.widgetWithText(DsAppBar, 'Sign in'), findsOneWidget);
    });

    testWidgets('the registered user lands on the Feed (D6)', (tester) async {
      await pumpApp(tester);
      await tapTab(tester, 'Notifications');
      unawaited(appRouter.pushPath(ClientAuthPaths.signUp));
      await tester.pumpAndSettle();

      // The account is created: the session loads under the flow.
      unawaited(sessionStart.onAuthenticated());
      await tester.pump();
      await emitUser(tester, const UserState(status: StateStatus.loading()));
      expect(registration, findsOneWidget);

      await emitUser(tester, _signedIn);
      expectRouteGone(appRouter, RegistrationRoute.name);
      expect(registration, findsNothing);
      expect(tester.widget<DsNavigationItem>(item('Feed')).selected, isTrue);

      // Signing out later lands on the guest Feed without the flow.
      await emitUser(tester, _guest);
      expect(registration, findsNothing);
      expect(find.text('Loading events'), findsOneWidget);
    });
  });

  group('signed in', () {
    testWidgets('My events shows its list, Notifications the center', (
      tester,
    ) async {
      await pumpApp(tester, state: _signedIn);

      await tapTab(tester, 'My events');
      expect(find.byType(RegistrationWall), findsNothing);
      expect(find.byType(MyEventsView), findsOneWidget);

      await tapTab(tester, 'Notifications');
      expect(find.byType(RegistrationWall), findsNothing);
      expect(find.byType(NotificationCenterView), findsOneWidget);
    });

    testWidgets('⊕ opens the event form path (Story 105.1)', (tester) async {
      await pumpApp(tester, state: _signedIn, capturePushes: true);

      await tester.tap(find.byType(DsCreateDestination));
      await tester.pump();

      expect(pushed.map((route) => route.name), [EventEditorRoute.name]);
      expect(pushed.single.queryParams.optString('placeId'), isNull);
      expectRouteGone(appRouter, AuthWrapperRoute.name);
      expect(written, isEmpty);
    });

    testWidgets('signing out lands on the guest Feed', (tester) async {
      await pumpApp(tester, state: _signedIn);
      await tapTab(tester, 'Notifications');

      await emitUser(tester, _guest);

      expect(find.text('Loading events'), findsOneWidget);
      final feed = tester.widget<DsNavigationItem>(item('Feed'));
      expect(feed.selected, isTrue);
    });
  });

  group('ClientMainNavigationBar badges', () {
    Future<void> pumpBar(
      WidgetTester tester, {
      int? myEvents,
      int? notifications,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizationConfig.appLocalizationsDelegates,
        supportedLocales: AppLocalizationConfig.supportedLocales,
        home: Scaffold(
          bottomNavigationBar: ClientMainNavigationBar(
            selectedTab: ClientMainTab.feed,
            onTabSelected: (_) {},
            onCreate: () {},
            myEventsBadgeCount: myEvents,
            notificationsBadgeCount: notifications,
          ),
        ),
      ),
    );

    testWidgets('are hidden for null or zero', (tester) async {
      await pumpBar(tester, notifications: 0);
      await tester.pumpAndSettle();

      expect(find.byType(DsBadge), findsNothing);
    });

    testWidgets('show the count on My events and Notifications', (
      tester,
    ) async {
      await pumpBar(tester, myEvents: 3, notifications: 12);
      await tester.pumpAndSettle();

      final badges = tester
          .widgetList<DsBadge>(find.byType(DsBadge))
          .map((badge) => badge.count);
      expect(badges, [3, 12]);
      expect(
        find.descendant(
          of: item('My events'),
          matching: find.byType(DsBadge),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: item('Notifications'),
          matching: find.byType(DsBadge),
        ),
        findsOneWidget,
      );
    });
  });

  test('the shell tabs follow the ClientMainTab order', () {
    final harness = PathNavigationHarness();
    final root = harness.router.routes.firstWhere(
      (route) => route.name == RootNavigationRoute.name,
    );
    final shell = (root.children ?? const <AutoRoute>[]).firstWhere(
      (route) => route.name == MainNavigationRoute.name,
    );

    final tabs = shell.children ?? const <AutoRoute>[];
    expect(
      [for (final route in tabs) route.name],
      [
        FeedTabRoute.name,
        MyEventsTabRoute.name,
        NotificationsTabRoute.name,
        ProfileTabRoute.name,
      ],
    );
    expect(ClientMainTab.values.length, tabs.length);
  });

  group('account states (Story 101.6)', () {
    UserState userWith(UserStatus status, {AccountRestriction? restriction}) =>
        UserState(
          user: User(
            id: 'user-1',
            email: '',
            role: UserRole.user,
            status: status,
            isVerified: true,
            createdAt: DateTime.utc(2026),
            restriction: restriction,
          ),
          status: const StateStatus.success(),
        );

    testWidgets('a suspended user sees the restricted state, no shell '
        '(matrix: Suspended)', (tester) async {
      await pumpApp(
        tester,
        capturePushes: true,
        state: userWith(
          UserStatus.suspended,
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            reason: 'Repeated no-shows',
            blockedUntil: DateTime(2099, 12, 12, 12),
            appealCaseId: 'case-1',
          ),
        ),
      );

      expect(find.text('Your account is suspended'), findsOneWidget);
      expect(find.text('Repeated no-shows'), findsOneWidget);
      expect(find.text('Suspended until December 12, 2099'), findsOneWidget);
      expect(find.byType(DsNavigationItem), findsNothing);

      // Appeal opens the appeal path of the case (D5).
      await tester.tap(find.text('Appeal'));
      await tester.pumpAndSettle();
      expect(pushed.map((route) => route.name), [AppealFormRoute.name]);
      expect(pushed.single.params.getString('appealCaseId'), 'case-1');
    });

    testWidgets('a banned user without details sees the generic reason '
        '(matrix: Banned, restricted at start)', (tester) async {
      await pumpApp(tester, state: userWith(UserStatus.banned));

      expect(find.text('Your account is banned'), findsOneWidget);
      expect(find.text('A moderator restricted your account.'), findsOneWidget);
      expect(find.text('Appeal'), findsNothing);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('a deletion request and a deleted account see the deletion '
        'state (matrix: Deleted status)', (tester) async {
      await pumpApp(tester, state: userWith(UserStatus.deletionRequested));
      expect(find.text('Account deletion is pending'), findsOneWidget);

      await emitUser(tester, userWith(UserStatus.deleted));
      expect(find.text('Your account has been deleted'), findsOneWidget);
    });

    testWidgets('an active user sees the shell (matrix: Active user)', (
      tester,
    ) async {
      await pumpApp(tester, state: _signedIn);

      expect(find.byType(DsNavigationItem), findsWidgets);
      expect(find.text('Your account is suspended'), findsNothing);
    });

    testWidgets('a refused sign-in opens the deletion state over the guest '
        'Feed and Back returns to it (matrix: Deletion at sign-in)', (
      tester,
    ) async {
      await pumpApp(tester);
      unawaited(appRouter.pushPath(ClientAuthPaths.signInWith()));
      await tester.pumpAndSettle();

      unawaited(
        appRouter.pushPath(
          ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
        ),
      );
      await tester.pumpAndSettle();

      expectRouteGone(appRouter, AuthWrapperRoute.name);
      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(
        find.text('It will be deleted on December 27, 2026.'),
        findsOneWidget,
      );
      expect(find.text('Sign out'), findsNothing);

      await tester.tap(find.text('Back to the app'));
      await tester.pumpAndSettle();

      expectRouteGone(appRouter, DeletionNoticeRoute.name);
      expect(find.text('Account deletion is pending'), findsNothing);
      expect(find.byType(DsNavigationItem), findsWidgets);
    });

    testWidgets('a leftover deletion notice is cleared when a user signs in', (
      tester,
    ) async {
      await pumpApp(tester);
      unawaited(
        appRouter.pushPath(
          ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Account deletion is pending'), findsOneWidget);

      await emitUser(tester, _signedIn);

      expectRouteGone(appRouter, DeletionNoticeRoute.name);
      expect(find.text('Account deletion is pending'), findsNothing);
      expect(find.byType(DsNavigationItem), findsWidgets);
    });

    testWidgets('the notice opens above a page pushed over the shell, and '
        'Back returns to the page (D2)', (tester) async {
      await pumpApp(tester);
      unawaited(appRouter.pushPath(ClientProfilePaths.publicProfileOf('u-1')));
      await tester.pumpAndSettle();
      expectRouteShown(appRouter, ProfileWallRoute.name);

      unawaited(
        appRouter.pushPath(
          ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
        ),
      );
      await tester.pumpAndSettle();

      expect(appRouter.stack.last.routeData.name, DeletionNoticeRoute.name);
      expect(find.text('Account deletion is pending'), findsOneWidget);

      await tester.tap(find.text('Back to the app'));
      await tester.pumpAndSettle();

      expectRouteGone(appRouter, DeletionNoticeRoute.name);
      expectRouteShown(appRouter, ProfileWallRoute.name);
    });

    testWidgets('an unreadable or missing date shows no date', (tester) async {
      await pumpApp(tester);
      unawaited(
        appRouter.pushPath(
          ClientProfilePaths.deletionNoticeDue(dueOn: 'someday'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(find.textContaining('It will be deleted on'), findsNothing);
      expect(find.text('Back to the app'), findsOneWidget);
    });

    testWidgets('a signed-in user is refused the path and keeps the app', (
      tester,
    ) async {
      await pumpApp(tester, state: _signedIn);

      unawaited(
        appRouter.pushPath(
          ClientProfilePaths.deletionNoticeDue(dueOn: '2026-12-27'),
        ),
      );
      await tester.pumpAndSettle();

      expectRouteGone(appRouter, DeletionNoticeRoute.name);
      expect(find.byType(DsNavigationItem), findsWidgets);
    });

    group('reported by the server', () {
      late AccountStateCoordinator coordinator;

      /// The signed-in user with a load running, as the user bloc holds it.
      final reloading = UserState(
        user: _signedIn.user,
        status: const StateStatus.loading(),
      );

      Future<void> pumpSignedInWithCoordinator(WidgetTester tester) async {
        await pumpApp(tester, state: _signedIn);
        coordinator = AccountStateCoordinator(
          userBloc: userBloc,
          restrictionHolder: _MockRestrictionHolder(),
          closeFlows: () => AuthFlowRoutes.close(appRouter),
          openPath: (path) => unawaited(appRouter.pushPath(path)),
        );
        addTearDown(coordinator.dispose);
      }

      testWidgets('a pending deletion of a signed-in user shows the notice '
          'once the user is a guest, once', (tester) async {
        await pumpSignedInWithCoordinator(tester);

        coordinator.handle(
          AccountDeletionPendingReport(dueOn: DateTime(2026, 12, 27)),
        );
        await emitUser(tester, reloading);

        // The user is still signed in: the app shows no notice.
        expectRouteGone(appRouter, DeletionNoticeRoute.name);
        expect(find.byType(DsNavigationItem), findsWidgets);

        await emitUser(tester, _guest);

        expect(routeCountInApp(appRouter, DeletionNoticeRoute.name), 1);
        expect(find.text('Account deletion is pending'), findsOneWidget);
        expect(
          find.text('It will be deleted on December 27, 2026.'),
          findsOneWidget,
        );

        // A later guest state does not open it again.
        await emitUser(
          tester,
          const UserState(status: StateStatus.loading()),
        );
        await emitUser(tester, _guest);
        expect(routeCountInApp(appRouter, DeletionNoticeRoute.name), 1);
      });

      testWidgets('a deletion requested in the app ends on the notice with '
          'its date', (tester) async {
        await pumpSignedInWithCoordinator(tester);
        final handler = AppAccountDeletionHandler(
          clearTokens: () async {},
          closeFlow: () {},
          report: (dueOn) => coordinator.handle(
            AccountDeletionPendingReport(dueOn: dueOn),
          ),
        );

        await handler.onDeletionRequested(DateTime(2026, 12, 27));
        await emitUser(tester, reloading);
        await emitUser(tester, _guest);

        expect(routeCountInApp(appRouter, DeletionNoticeRoute.name), 1);
        expect(
          find.text('It will be deleted on December 27, 2026.'),
          findsOneWidget,
        );
        expect(find.text('Sign out'), findsNothing);

        await tester.tap(find.text('Back to the app'));
        await tester.pumpAndSettle();

        expectRouteGone(appRouter, DeletionNoticeRoute.name);
        expect(find.byType(DsNavigationItem), findsWidgets);
      });
    });
  });

  /// The client shells in light and dark (story 112.4, UX-DR11): the
  /// guest Feed and Profile wall, a user's My events and Notifications, and
  /// the session failure page. The images are generated and compared on
  /// Linux only (see `flutter_test_config.dart`).
  group('shell goldens', () {
    final shell = find.byType(MaterialApp);

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('guest Feed, $theme', (tester) async {
        await withClock(Clock.fixed(_goldenTime), () async {
          await pumpApp(tester, dark: dark);
          await expectLater(
            shell,
            matchesGoldenFile('goldens/shell_guest_feed_$theme.png'),
          );
        });
      });

      testWidgets('guest Profile wall, $theme', (tester) async {
        await withClock(Clock.fixed(_goldenTime), () async {
          await pumpApp(tester, dark: dark);
          await tapTab(tester, 'Profile');
          await expectLater(
            shell,
            matchesGoldenFile('goldens/shell_guest_profile_$theme.png'),
          );
        });
      });

      testWidgets('signed-in My events, $theme', (tester) async {
        await withClock(Clock.fixed(_goldenTime), () async {
          await pumpApp(tester, state: _signedIn, dark: dark);
          await tapTab(tester, 'My events');
          await expectLater(
            shell,
            matchesGoldenFile('goldens/shell_my_events_$theme.png'),
          );
        });
      });

      testWidgets('signed-in Notifications, $theme', (tester) async {
        await withClock(Clock.fixed(_goldenTime), () async {
          await pumpApp(tester, state: _signedIn, dark: dark);
          await tapTab(tester, 'Notifications');
          await expectLater(
            shell,
            matchesGoldenFile('goldens/shell_notifications_$theme.png'),
          );
        });
      });

      testWidgets('session failure offline, $theme', (tester) async {
        await withClock(Clock.fixed(_goldenTime), () async {
          await pumpApp(tester, dark: dark);
          userState = const UserState(
            status: StateStatus.error(NoConnectionFailure(source: 'test')),
          );
          userStates.add(userState);
          await tester.pump();
          await tester.pump();
          await expectLater(
            shell,
            matchesGoldenFile('goldens/shell_session_offline_$theme.png'),
          );
        });
      });
    }
  });

  test('a route without showBottomNav hides the bar', () {
    final visibility = <bool>[];
    BottomNavVisibilityObserver(onVisibilityChanged: visibility.add).didPush(
      MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
      null,
    );

    expect(visibility, [false]);
  });
}
