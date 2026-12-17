import 'dart:async';

import 'package:client_app/src/session/session_start_coordinator.dart';
import 'package:client_app/src/shell/pending_tab_selection.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockUserBloc extends Mock implements UserBloc {}

User _user(String id) => User(
  id: id,
  email: 'user@example.com',
  role: UserRole.user,
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

UserState _loaded(String id) =>
    UserState(user: _user(id), status: const StateStatus.success());

const _loading = UserState(status: StateStatus.loading());
const _guest = UserState(status: StateStatus.success());
const _failed = UserState(
  status: StateStatus.error(UnknownFailure(source: 'test')),
);

/// What the sequence after `authenticated` does (BRQ-01 S2, S5.5, S11, R4, A18;
/// `auth-routes.md`): one refresh, the wait ends when the user settles, the
/// flow leaves before the intent resumes.
void main() {
  late _MockUserBloc userBloc;
  late StreamController<UserState> states;
  late UserState current;
  late PendingTabSelection tabs;
  late List<String> log;
  late bool reSigningIn;
  late bool registrationOpen;
  late Completer<void> flowLeft;
  late SessionStartCoordinator coordinator;
  late List<Object> errors;

  setUpAll(() => registerFallbackValue(const UserEvent.refreshUser()));

  setUp(() {
    userBloc = _MockUserBloc();
    states = StreamController<UserState>.broadcast();
    current = _guest;
    log = [];
    errors = [];
    reSigningIn = false;
    registrationOpen = false;
    flowLeft = Completer<void>();
    tabs = PendingTabSelection();
    tabs.requested.addListener(() {
      final tab = tabs.requested.value;
      if (tab != null) log.add('tab:${tab.name}');
    });
    when(() => userBloc.state).thenAnswer((_) => current);
    when(() => userBloc.stream).thenAnswer((_) => states.stream);
    when(() => userBloc.add(any())).thenAnswer((_) => log.add('refresh'));
    coordinator = SessionStartCoordinator(
      userBloc: userBloc,
      completeReSignIn: () {
        log.add('reSignIn');
        return reSigningIn;
      },
      closeFlows: () {
        log.add('closeFlows');
        return registrationOpen;
      },
      closePages: () => log.add('closePages'),
      flowLeft: () {
        log.add('flowLeft');
        return flowLeft.future;
      },
      tabSelection: tabs,
      resumeIntent: (user) async => log.add('resume:${user.id}'),
      onError: (error, _) => errors.add(error),
    );
  });

  tearDown(() async {
    tabs.dispose();
    await states.close();
  });

  void emit(UserState state) {
    current = state;
    states.add(state);
  }

  /// What the real bloc does for one refresh: a loading state, then [result].
  Future<void> load(UserState result) async {
    emit(_loading);
    await pumpEventQueue();
    emit(result);
    await pumpEventQueue();
  }

  group('a new sign-in', () {
    test('removes the flow, waits for it to leave, then resumes the '
        'intent', () async {
      final done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_loaded('user-1'));

      expect(log, ['reSignIn', 'refresh', 'closeFlows', 'flowLeft']);

      flowLeft.complete();
      await done;

      expect(log.last, 'resume:user-1');
      expect(log, isNot(contains('closePages')));
    });

    test('a sign-in selects no tab', () async {
      final done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_loaded('user-1'));
      flowLeft.complete();
      await done;

      expect(tabs.requested.value, isNull);
      expect(log.where((entry) => entry.startsWith('tab:')), isEmpty);
    });

    test('a registration selects the Feed before the intent resumes, so a '
        'pending tab still wins', () async {
      registrationOpen = true;
      final done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_loaded('user-1'));
      flowLeft.complete();
      await done;

      expect(
        log.skipWhile((entry) => entry != 'closeFlows').toList(),
        ['closeFlows', 'tab:feed', 'flowLeft', 'resume:user-1'],
      );
    });

    test('a second authenticated while one runs is ignored', () async {
      final first = coordinator.onAuthenticated();
      await pumpEventQueue();
      final second = coordinator.onAuthenticated();
      await load(_loaded('user-1'));
      flowLeft.complete();
      await Future.wait([first, second]);

      expect(log.where((entry) => entry == 'refresh'), hasLength(1));
      expect(log.where((entry) => entry.startsWith('resume')), hasLength(1));
    });

    test('a new sequence can start after the last one ended', () async {
      flowLeft.complete();
      var done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_loaded('user-1'));
      await done;

      done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_loaded('user-1'));
      await done;

      expect(log.where((entry) => entry.startsWith('resume')), hasLength(2));
    });
  });

  group('a failed session load (D3)', () {
    for (final (name, result) in [
      ('an error', _failed),
      ('a settled guest', _guest),
    ]) {
      test('$name removes the flow and closes the pages above the shell; '
          'nothing resumes and the intent stays', () async {
        registrationOpen = true;
        final done = coordinator.onAuthenticated();
        await pumpEventQueue();
        await load(result);
        await done;

        expect(log, ['reSignIn', 'refresh', 'closeFlows', 'closePages']);
        expect(tabs.requested.value, isNull, reason: 'no Feed on a failure');
      });
    }

    test('a bloc that throws counts as a failed load', () async {
      when(() => userBloc.stream).thenThrow(StateError('broke'));

      await coordinator.onAuthenticated();

      expect(log, ['reSignIn', 'closeFlows', 'closePages']);
      expect(errors, hasLength(1));
    });

    test('a closed bloc ends the sequence and touches nothing', () async {
      final done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await states.close();
      await done;

      expect(log, ['reSignIn', 'refresh']);
    });

    test('a retry after a failure can start again', () async {
      var done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_failed);
      await done;

      flowLeft.complete();
      done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_loaded('user-1'));
      await done;

      expect(log.last, 'resume:user-1');
    });
  });

  group('the wait for the user', () {
    testWidgets('ends when the load settles, not after five seconds', (
      tester,
    ) async {
      // Made in the test's own zone, so a pump runs what waits for it.
      flowLeft = Completer<void>()..complete();
      unawaited(coordinator.onAuthenticated());
      await tester.pump();
      emit(_loading);
      await tester.pump(const Duration(seconds: 30));

      expect(log, ['reSignIn', 'refresh'], reason: 'still waiting');

      emit(_loaded('user-1'));
      await tester.pump();

      expect(log.last, 'resume:user-1');
    });

    test('an older load that ends first is not the result of the new '
        'refresh', () async {
      // A load of the cold start is still running when the person signs in.
      current = _loading;
      final done = coordinator.onAuthenticated();
      // The older load ends with a guest before the bloc handles the refresh.
      emit(_guest);
      await pumpEventQueue();

      expect(log, ['reSignIn', 'refresh'], reason: 'the guest is not ours');

      // The bloc handles the refresh: its own load starts and ends.
      flowLeft.complete();
      await load(_loaded('user-1'));
      await done;

      expect(log.last, 'resume:user-1');
      expect(log, isNot(contains('closePages')));
    });

    test('a load that was running and goes on is the one waited for', () async {
      // The refresh replaces the running load: the state stays loading.
      current = _loading;
      flowLeft.complete();
      final done = coordinator.onAuthenticated();
      await pumpEventQueue();
      emit(_loaded('user-1'));
      await done;

      expect(log.last, 'resume:user-1');
    });
  });

  group('after an expired session', () {
    test('the session end closes the flow and nothing resumes', () async {
      reSigningIn = true;

      await coordinator.onAuthenticated();

      expect(log, ['reSignIn']);
    });
  });
}
