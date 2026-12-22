import 'dart:async';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/usecases/acknowledge_session_notice_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/answer_session_prompt_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/change_session_user_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/close_session_flow_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/end_sign_in_push_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_account_state_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_session_ended_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/request_account_deletion_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/start_session_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/watch_session_phase_use_case.dart';
import 'package:client_profile/src/features/session/presentation/blocs/session/session_bloc.dart';
import 'package:client_profile/src/features/session/presentation/widgets/session_listener.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' hide id;
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/package_assets.dart';
import '../../support/session_harness.dart';

class _MockRefresh extends Mock implements RefreshCurrentUserUseCase {}

class _MockWatchUser extends Mock implements WatchCurrentUserUseCase {}

class _MockClearIntent extends Mock implements ClearPendingIntentUseCase {}

User _user(String id) => User(
  id: id,
  email: '',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

void main() {
  usePackageAssets();

  late SessionHarness harness;
  late SessionBloc bloc;
  late _MockRefresh refresh;
  late _MockWatchUser watchUser;
  late _MockClearIntent clearIntent;
  late GlobalKey<NavigatorState> navigatorKey;
  late List<String> calls;
  late List<String> openedPaths;
  late Completer<void> push;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    harness = SessionHarness();
    refresh = _MockRefresh();
    watchUser = _MockWatchUser();
    clearIntent = _MockClearIntent();
    when(
      () => refresh(CurrentUserRefresh.load),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => watchUser.current,
    ).thenReturn(CurrentUserState(user: _user('u1')));
    when(() => clearIntent(any())).thenAnswer((_) async => const Right(unit));
    GetIt.instance
      ..registerSingleton<RefreshCurrentUserUseCase>(refresh)
      ..registerSingleton<WatchCurrentUserUseCase>(watchUser)
      ..registerSingleton<ClearPendingIntentUseCase>(clearIntent);

    navigatorKey = GlobalKey<NavigatorState>();
    calls = [];
    openedPaths = [];
  });

  tearDown(() async {
    // Created on fake time: it cannot be awaited from here.
    unawaited(bloc.close());
    await GetIt.instance.reset();
  });

  Future<void> pump(WidgetTester tester, {bool registration = false}) async {
    // Created inside the test, so its streams run on fake time.
    push = Completer<void>();
    final repository = harness.repository;
    bloc = SessionBloc(
      WatchSessionPhaseUseCase(repository),
      ReportSessionEndedUseCase(repository, harness.restrictions),
      AnswerSessionPromptUseCase(repository),
      AcknowledgeSessionNoticeUseCase(repository),
      CloseSessionFlowUseCase(repository),
      EndSignInPushUseCase(repository),
      StartSessionUseCase(repository),
      ChangeSessionUserUseCase(repository),
      ReportAccountStateUseCase(repository, harness.restrictions),
      RequestAccountDeletionUseCase(repository, harness.users),
    )..add(const SessionEvent.started());
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientProfileLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientProfileLocalizations.supportedLocales,
        builder: (context, child) => BlocProvider<SessionBloc>.value(
          value: bloc,
          child: SessionListener(
            navigatorKey: navigatorKey,
            openPath: (path) {
              openedPaths.add(path);
              return push.future;
            },
            closeFlows: () {
              calls.add('closeFlows');
              return registration;
            },
            flowLeft: () async => calls.add('flowLeft'),
            closePages: () => calls.add('closePages'),
            resumeIntent: (user) async => calls.add('resume ${user.id}'),
            selectTab: (tab) => calls.add('selectTab $tab'),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
        home: const Scaffold(body: Text('screen')),
      ),
    );
    await tester.pump();
  }

  Future<void> reportEnded(
    WidgetTester tester,
    SessionEndReason reason,
  ) async {
    bloc.add(
      SessionEvent.ended(reason: reason, userId: 'u1', canShow: true),
    );
    await tester.pumpAndSettle();
  }

  group('an expired session', () {
    testWidgets('asks to sign in; "Sign in" opens /sign-in by path', (
      tester,
    ) async {
      await pump(tester);

      await reportEnded(tester, SessionEndReason.expired);
      expect(find.text('Your session has expired'), findsOneWidget);

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(openedPaths, [ClientAuthPaths.signIn]);
      expect(
        bloc.state.phase,
        const SessionReSigningIn(staleUserId: 'u1'),
      );
    });

    testWidgets('"Not now" ends in guest mode: pages close, user loads', (
      tester,
    ) async {
      await pump(tester);

      await reportEnded(tester, SessionEndReason.expired);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(bloc.state.phase, const SessionEndedSettling(staleUserId: 'u1'));
      expect(calls, ['closePages']);
      verify(() => refresh(CurrentUserRefresh.load)).called(1);
    });

    testWidgets('a push that ended is recorded in the phase', (tester) async {
      await pump(tester);
      await reportEnded(tester, SessionEndReason.expired);

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(
        bloc.state.phase,
        const SessionReSigningIn(staleUserId: 'u1'),
      );

      push.complete();
      await tester.pumpAndSettle();

      expect(
        bloc.state.phase,
        const SessionReSigningIn(staleUserId: 'u1', pushEnded: true),
      );
    });
  });

  testWidgets('a revoked session shows a popup, then guest mode', (
    tester,
  ) async {
    await pump(tester);

    await reportEnded(tester, SessionEndReason.revoked);
    expect(find.text('You were signed out'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(bloc.state.phase, const SessionEndedSettling(staleUserId: 'u1'));
    expect(calls, ['closePages']);
  });

  group('a sign-in after the session ended', () {
    setUp(
      () => when(() => refresh(CurrentUserRefresh.loadAndFollow)).thenAnswer(
        (_) async => Right(
          CurrentUserState(
            user: _user('u1'),
            status: const StateStatus.success(),
          ),
        ),
      ),
    );

    testWidgets('the same account closes the flow onto the same screen', (
      tester,
    ) async {
      await pump(tester);
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));
      await tester.pump();
      bloc.add(const SessionEvent.signedIn());
      await tester.pumpAndSettle();

      expect(calls, ['closeFlows']);
      expect(bloc.state.phase, const SessionActive());
      verifyNever(() => clearIntent(any()));
    });

    testWidgets('another account closes the pages and forgets the intent', (
      tester,
    ) async {
      when(() => refresh(CurrentUserRefresh.loadAndFollow)).thenAnswer(
        (_) async => Right(
          CurrentUserState(
            user: _user('u2'),
            status: const StateStatus.success(),
          ),
        ),
      );
      await pump(tester);
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));
      await tester.pump();
      bloc.add(const SessionEvent.signedIn());
      await tester.pumpAndSettle();

      expect(calls, ['closeFlows', 'closePages', 'selectTab null']);
      verify(() => clearIntent(any())).called(1);
      expect(bloc.state.phase, const SessionActive());
    });
  });

  group('a first sign-in', () {
    testWidgets('closes the flow, selects Home after a registration and '
        'resumes the intent', (tester) async {
      when(() => refresh(CurrentUserRefresh.loadAndFollow)).thenAnswer(
        (_) async => Right(
          CurrentUserState(
            user: _user('u1'),
            status: const StateStatus.success(),
          ),
        ),
      );
      await pump(tester, registration: true);

      bloc.add(const SessionEvent.signedIn());
      await tester.pumpAndSettle();

      expect(calls, [
        'closeFlows',
        'selectTab ${ClientMainTab.home}',
        'flowLeft',
        'resume u1',
      ]);
      expect(bloc.state.phase, const SessionActive());
    });

    testWidgets('a sign-in without a registration keeps the tab', (
      tester,
    ) async {
      when(() => refresh(CurrentUserRefresh.loadAndFollow)).thenAnswer(
        (_) async => Right(
          CurrentUserState(
            user: _user('u1'),
            status: const StateStatus.success(),
          ),
        ),
      );
      await pump(tester);

      bloc.add(const SessionEvent.signedIn());
      await tester.pumpAndSettle();

      expect(calls, ['closeFlows', 'flowLeft', 'resume u1']);
    });

    testWidgets('a load that fails closes the flow and the pages', (
      tester,
    ) async {
      when(() => refresh(CurrentUserRefresh.loadAndFollow)).thenAnswer(
        (_) async => const Right(
          CurrentUserState(
            status: StateStatus.error(NoConnectionFailure(source: 't')),
          ),
        ),
      );
      await pump(tester);

      bloc.add(const SessionEvent.signedIn());
      await tester.pumpAndSettle();

      expect(calls, ['closeFlows', 'closePages']);
      expect(bloc.state.phase, const SessionActive());
    });
  });

  group('a pending deletion', () {
    testWidgets('closes the flows and loads the user; the notice opens once '
        'the guest is known', (tester) async {
      final dueOn = DateTime.utc(2026, 12, 30);
      await pump(tester);

      bloc.add(SessionEvent.deletionRequested(dueOn: dueOn));
      await tester.pumpAndSettle();
      expect(calls, ['closeFlows']);
      verify(() => refresh(CurrentUserRefresh.load)).called(1);
      expect(openedPaths, isEmpty);

      bloc.add(
        const SessionEvent.userChanged(
          userId: null,
          load: SessionUserLoad.loaded,
        ),
      );
      await tester.pumpAndSettle();

      expect(openedPaths, [
        ClientProfilePaths.deletionNoticeDue(dueOn: dueOn.toIso8601String()),
      ]);
      expect(bloc.state.phase, const SessionActive());
    });

    testWidgets('a guest that does not settle in time gets no notice', (
      tester,
    ) async {
      await pump(tester);

      bloc.add(SessionEvent.deletionRequested(dueOn: DateTime.utc(2026, 12)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 16));

      expect(openedPaths, isEmpty);
      expect(bloc.state.phase, const SessionActive());
    });
  });

  testWidgets('a report that asks to load the user loads it once', (
    tester,
  ) async {
    await pump(tester);

    bloc.add(
      const SessionEvent.ended(
        reason: SessionEndReason.expired,
        userId: null,
        canShow: true,
      ),
    );
    await tester.pumpAndSettle();

    verify(() => refresh(CurrentUserRefresh.load)).called(1);
  });
}
