import 'dart:async';

import 'package:client_app/src/session/session_start_coordinator.dart';
import 'package:client_app/src/shell/pending_tab_selection.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRefreshUser extends Mock implements RefreshCurrentUserUseCase {}

User _user(String id) => User(
  id: id,
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

CurrentUserState _loaded(String id) =>
    CurrentUserState(user: _user(id), status: const StateStatus.success());

const _loading = CurrentUserState(status: StateStatus.loading());
const _guest = CurrentUserState(status: StateStatus.success());
const _failed = CurrentUserState(
  status: StateStatus.error(UnknownFailure(source: 'test')),
);

/// What the sequence after `authenticated` does: one refresh, the wait ends
/// when the user settles, the flow leaves before the intent resumes.
void main() {
  late _MockRefreshUser refreshUser;
  late StreamController<CurrentUserState> states;
  late PendingTabSelection tabs;
  late List<String> log;
  late bool reSigningIn;
  late bool registrationOpen;
  late Completer<void> flowLeft;
  late SessionStartCoordinator coordinator;
  late List<Object> errors;

  setUp(() {
    refreshUser = _MockRefreshUser();
    states = StreamController<CurrentUserState>.broadcast();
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
    // A refresh settles with the first state that is not loading.
    when(() => refreshUser.refreshed()).thenAnswer((_) {
      log.add('refresh');
      return states.stream.firstWhere((state) => !state.status.isLoading);
    });
    coordinator = SessionStartCoordinator(
      refreshUser: refreshUser,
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

  void emit(CurrentUserState state) {
    states.add(state);
  }

  /// What the current-user holder shows for one refresh: a loading state,
  /// then [result].
  Future<void> load(CurrentUserState result) async {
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

    test('a registration selects Home before the intent resumes, so a '
        'pending tab still wins', () async {
      registrationOpen = true;
      final done = coordinator.onAuthenticated();
      await pumpEventQueue();
      await load(_loaded('user-1'));
      flowLeft.complete();
      await done;

      expect(
        log.skipWhile((entry) => entry != 'closeFlows').toList(),
        ['closeFlows', 'tab:home', 'flowLeft', 'resume:user-1'],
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

  group('a failed session load', () {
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
        expect(tabs.requested.value, isNull, reason: 'no Home on a failure');
      });
    }

    test('a refresh that throws counts as a failed load', () async {
      when(() => refreshUser.refreshed()).thenThrow(StateError('broke'));

      await coordinator.onAuthenticated();

      expect(log, ['reSignIn', 'closeFlows', 'closePages']);
      expect(errors, hasLength(1));
    });

    test('a closed holder ends the sequence and touches nothing', () async {
      when(() => refreshUser.refreshed()).thenAnswer((_) async {
        log.add('refresh');
        return null;
      });

      await coordinator.onAuthenticated();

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
  });

  group('after an expired session', () {
    test('the session end closes the flow and nothing resumes', () async {
      reSigningIn = true;

      await coordinator.onAuthenticated();

      expect(log, ['reSignIn']);
    });
  });
}
