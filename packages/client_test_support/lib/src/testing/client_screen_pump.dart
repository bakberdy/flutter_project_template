import 'package:auto_route/auto_route.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/src/testing/client_test_router.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/loading_button_expectations.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A 360 x 800 phone: the reference size of the screens.
const Size clientPhoneSize = Size(360, 800);

/// A 320 x 640 phone: the narrowest size the app supports.
const Size clientNarrowPhoneSize = Size(320, 640);

/// The interface languages of the app.
const List<Locale> clientTestLocales = [
  Locale('en'),
  Locale('ru'),
  Locale('kk'),
];

/// The localizations of every client module, the shared ones and the design
/// system's (what `AppLocalizationConfig` of `apps/client_app` lists, less
/// the app's own).
const List<LocalizationsDelegate<Object?>> clientTestLocalizationsDelegates = [
  ...GlobalMaterialLocalizations.delegates,
  ClientAttendanceLocalizations.delegate,
  ClientAuthLocalizations.delegate,
  ClientChatsLocalizations.delegate,
  ClientEventsLocalizations.delegate,
  ClientFeedLocalizations.delegate,
  ClientNotificationsLocalizations.delegate,
  ClientPlansLocalizations.delegate,
  ClientProfileLocalizations.delegate,
  ClientPreferencesLocalizations.delegate,
  ClientSafetyLocalizations.delegate,
  DesignSystemLocalizations.delegate,
  SharedLocalizations.delegate,
];

/// Pumps the real screen at [path] (an absolute path, `/event/e-1`) of
/// [routes] (the module's route list, for example `clientEventsPublicRoutes`)
/// in a `MaterialApp.router` with the real theme, every client localization
/// delegate and what `apps/client_app/lib/app/app.dart` provides above the
/// router:
///
/// - the `RouteEntryInputBlocker` with its gate on every navigator: a tap
///   while a route is entering is absorbed;
/// - the real `UserBloc` (loaded: the viewer of the `ClientFakeEnvironment`
///   as the app sees it), `LocaleBloc`, `ThemeBloc` and `CoreNavigationBloc`;
/// - `CurrentUserReader`, `PendingIntentWriter` (recording),
///   `AccountDeletionHandler` (recording), `PendingActionRegistry` (empty) and
///   `MainTabReselection`;
/// - the real `PhoneVerificationGate` and `BeforeFirstJoinGate` over the
///   fakes: they read the viewer's phone and risk acknowledgment, and ask
///   the shell (recorded) when a prompt is due; the answers are set on the
///   returned [ClientTestRouter].
///
/// The screen creates its real blocs from the container: start a
/// `ClientFakeEnvironment` first. The returned [ClientTestRouter] records
/// what the screen asks the shell to do.
///
/// [wrap] adds something above the app (a provider the screen needs on top
/// of these). [textScale] is the system text scale (2.0 is 200 %).
///
/// The real app router with its guard and shell is tested in
/// `apps/client_app`, not here.
Future<ClientTestRouter> pumpClientRoutes(
  WidgetTester tester, {
  required List<AutoRoute> routes,
  required String path,
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
  Widget Function(Widget app)? wrap,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final session = sl<ClientViewerSession>();
  final userBloc = sl<UserBloc>()..add(const UserEvent.refreshUser());
  final localeBloc = sl<LocaleBloc>();
  final themeBloc = sl<ThemeBloc>();
  final coreNavigation = CoreNavigationBloc();
  addTearDown(() async {
    // The container closes the `UserBloc`: it is a singleton.
    await localeBloc.close();
    await themeBloc.close();
    await coreNavigation.close();
  });

  final shell = ClientTestRouter(
    routes: routes,
    userBloc: userBloc,
    viewerSession: session,
    coreNavigation: coreNavigation,
  );
  addTearDown(shell.dispose);
  addTearDown(shell.tabReselection.dispose);
  _wireGates(shell);
  final routeEntryGate = RouteEntryInputGate();

  final app = MultiRepositoryProvider(
    providers: [
      RepositoryProvider<CurrentUserReader>.value(
        value: UserBlocCurrentUserReader(userBloc),
      ),
      RepositoryProvider<PendingIntentWriter>.value(
        value: shell.pendingIntentWriter,
      ),
      RepositoryProvider<AccountDeletionHandler>.value(
        value: shell.accountDeletion,
      ),
      RepositoryProvider.value(value: shell.pendingActions),
      RepositoryProvider<PhoneVerificationGate>.value(
        value: shell.phoneVerificationGate,
      ),
      RepositoryProvider<BeforeFirstJoinGate>.value(
        value: shell.beforeFirstJoinGate,
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: coreNavigation),
        BlocProvider.value(value: userBloc),
        BlocProvider.value(value: localeBloc),
        BlocProvider.value(value: themeBloc),
      ],
      child: MainTabReselectionScope(
        reselection: shell.tabReselection,
        child: MaterialApp.router(
          // As the app: input waits while a route enters.
          builder: (context, navigator) => RouteEntryInputBlocker(
            gate: routeEntryGate,
            child: navigator ?? const SizedBox.shrink(),
          ),
          debugShowCheckedModeBanner: false,
          theme: DsTheme.light(),
          locale: locale,
          localizationsDelegates: clientTestLocalizationsDelegates,
          supportedLocales: clientTestLocales,
          routerConfig: shell.root.config(
            includePrefixMatches: true,
            deepLinkBuilder: (_) => DeepLink.path(path),
            navigatorObservers: () => [RouteEntryObserver(routeEntryGate)],
          ),
        ),
      ),
    ),
  );
  await tester.pumpWidget(wrap == null ? app : wrap(app));
  await settleClient(tester);
  shell.recording = true;
  return shell;
}

void _wireGates(ClientTestRouter shell) {
  final session = shell.viewerSession;
  shell.phoneVerificationGate = ClientPhoneVerificationGate(
    currentUser: () => settledUser(shell.userBloc),
    openPath: (path) async {
      shell
        ..phoneVerificationPrompts += 1
        ..pushedPaths.add(path);
      final answer = shell.phoneVerificationAnswer;
      if (answer ?? false) {
        session.viewer = session.viewer.copyWith(phoneVerified: true);
        await settledUser(shell.userBloc, refresh: true);
      }
      return answer;
    },
  );
  shell.beforeFirstJoinGate = ClientBeforeFirstJoinGate(
    EnsureBeforeFirstJoinUseCase(
      phoneGate: shell.phoneVerificationGate,
      getState: sl<GetRiskAcknowledgmentUseCase>(),
      prompt: ClientRiskAcknowledgmentPrompt(
        openPath: (path) async {
          final kind = AcknowledgmentKind.values.firstWhere(
            (kind) => path.endsWith('/${kind.name}'),
            orElse: () => AcknowledgmentKind.participant,
          );
          shell.riskAcknowledgmentPrompts.add(kind);
          shell.pushedPaths.add(path);
          final answer = shell.riskAcknowledgmentAnswer;
          if (answer ?? false) {
            session.viewer = kind == AcknowledgmentKind.participant
                ? session.viewer.copyWith(participantRiskAcknowledged: true)
                : session.viewer.copyWith(organizerRiskAcknowledged: true);
          }
          return answer;
        },
      ),
    ),
  );
}
