import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../support/user_repository_fixture.dart';

/// One request for the user: its answer and the token that cancels it.
typedef _Load = ({Completer<AccountModel> answer, ApiCancelToken token});

void main() {
  late MockUserRemoteDataSource remote;
  late MockTokenStorage tokens;
  late List<_Load> loads;

  setUp(() {
    remote = MockUserRemoteDataSource();
    tokens = MockTokenStorage();
    loads = [];
    when(tokens.containsRefreshToken).thenAnswer((_) async => true);
    when(
      () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((call) {
      final load = (
        answer: Completer<AccountModel>(),
        token: call.namedArguments[#cancelToken] as ApiCancelToken,
      );
      loads.add(load);
      return load.answer.future;
    });
  });

  UserBloc newBloc({User? savedUser}) {
    final bloc = UserBloc(
      LoadCurrentUserUseCase(
        newUserRepository(remote: remote, tokenStorage: tokens),
      ),
      ReadAccountRestrictionUseCase(),
      savedUser,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> refresh(UserBloc bloc) {
    bloc.add(const UserEvent.refreshRequested());
    return pumpEventQueue();
  }

  /// Loads [account] in full.
  Future<void> load(UserBloc bloc, AccountModel account) async {
    await refresh(bloc);
    loads.last.answer.complete(account);
    await pumpEventQueue();
  }

  group('the first state', () {
    test('is the user saved on the device, unsettled', () {
      final bloc = newBloc(savedUser: _user);

      expect(bloc.state.user, _user);
      expect(bloc.state.isSettled, isFalse);
    });

    test('is unsettled without a saved user', () {
      expect(newBloc().state, const CurrentUserState());
    });
  });

  group('a load', () {
    test('shows loading, then the user', () async {
      final bloc = newBloc();
      final states = <CurrentUserState>[];
      bloc.stream.listen(states.add);

      await load(bloc, _user);

      expect(states.map((state) => state.status), [
        const StateStatus.loading(),
        const StateStatus.success(),
      ]);
      expect(bloc.state.user, _user);
    });

    test('that fails keeps the user and shows the failure', () async {
      final bloc = newBloc();
      await load(bloc, _user);

      await refresh(bloc);
      loads.last.answer.completeError(Exception('offline'));
      await pumpEventQueue();

      expect(bloc.state.user, _user);
      expect(bloc.state.status.isError, isTrue);
    });

    test('is cancelled and dropped when a newer one starts', () async {
      final bloc = newBloc();
      await refresh(bloc);
      await refresh(bloc);

      expect(loads.first.token.isCancelled, isTrue);
      expect(loads.last.token.isCancelled, isFalse);
      loads.first.answer.complete(_otherUser);
      await pumpEventQueue();
      expect(bloc.state.status.isLoading, isTrue, reason: 'still waiting');

      loads.last.answer.complete(_user);
      await pumpEventQueue();

      expect(bloc.state.user, _user);
      expect(bloc.state.accountChanges, 0);
    });

    test('is counted, so a caller can wait for the end of its own', () async {
      final bloc = newBloc();
      await load(bloc, _user);
      final started = bloc.state.loads;

      bloc.add(const UserEvent.refreshRequested());
      final ended = bloc.stream.firstWhere(
        (state) => state.isSettled && state.loads > started,
      );
      await pumpEventQueue();
      // A newer load takes over while the caller waits.
      await refresh(bloc);
      loads.last.answer.complete(_otherUser);

      expect((await ended).user, _otherUser);
    });

    testWidgets('that takes too long fails, and its late answer is dropped', (
      tester,
    ) async {
      final bloc = newBloc(savedUser: _user)
        ..add(const UserEvent.refreshRequested());
      await tester.pump();
      await tester.pump(currentUserRequestTimeout);

      expect(bloc.state.status.isError, isTrue);
      expect(loads.single.token.isCancelled, isTrue);

      loads.single.answer.complete(_otherUser);
      await tester.pump();

      expect(bloc.state.user, _user);
      expect(bloc.state.status.isError, isTrue);
    });
  });

  group('nobody signed in', () {
    test('is a guest, and nothing is asked', () async {
      when(tokens.containsRefreshToken).thenAnswer((_) async => false);
      final bloc = newBloc(savedUser: _user);

      await refresh(bloc);

      expect(bloc.state.user, isNull);
      expect(bloc.state.status.isSuccess, isTrue);
      expect(loads, isEmpty);
    });

    test('cannot be told when the storage fails', () async {
      when(tokens.containsRefreshToken).thenThrow(Exception('storage'));
      final bloc = newBloc(savedUser: _user);

      await refresh(bloc);

      expect(bloc.state.user, _user);
      expect(bloc.state.status.isError, isTrue);
    });
  });

  test('a sign-out cancels the running load and leaves a guest', () async {
    final bloc = newBloc(savedUser: _user);
    await refresh(bloc);

    bloc.add(const UserEvent.signedOut());
    await pumpEventQueue();
    expect(loads.single.token.isCancelled, isTrue);
    loads.single.answer.complete(_user);
    await pumpEventQueue();

    expect(
      bloc.state,
      const CurrentUserState(
        status: StateStatus.success(),
        lastSettledWasGuest: true,
        loads: 1,
      ),
    );
  });

  group('the restriction', () {
    test('that was reported is added to a suspended account', () async {
      final bloc = newBloc()..add(UserEvent.accountStateReported(_suspension));

      await load(bloc, _account(UserStatus.suspended));

      expect(
        bloc.state.user?.restriction,
        AccountRestriction(
          status: UserStatus.suspended,
          reason: 'Spam',
          blockedUntil: DateTime.utc(2026, 12, 12),
        ),
      );
    });

    test('that is reported while the user loads is added too', () async {
      final bloc = newBloc();
      await refresh(bloc);

      bloc.add(UserEvent.accountStateReported(_suspension));
      await pumpEventQueue();
      loads.single.answer.complete(_account(UserStatus.suspended));
      await pumpEventQueue();

      expect(bloc.state.user?.restriction?.reason, 'Spam');
    });

    test('of a banned account without details is its status', () async {
      final bloc = newBloc();

      await load(bloc, _account(UserStatus.banned));

      expect(
        bloc.state.user?.restriction,
        const AccountRestriction(status: UserStatus.banned),
      );
    });

    test('of another status is not used', () async {
      final bloc = newBloc()..add(UserEvent.accountStateReported(_suspension));

      await load(bloc, _account(UserStatus.banned));

      expect(
        bloc.state.user?.restriction,
        const AccountRestriction(status: UserStatus.banned),
      );
    });

    test('is kept while the account answer still says active', () async {
      final bloc = newBloc()..add(UserEvent.accountStateReported(_suspension));

      await load(bloc, _account(UserStatus.active));
      expect(bloc.state.user?.restriction, isNull);

      await load(bloc, _account(UserStatus.suspended));
      expect(bloc.state.user?.restriction?.reason, 'Spam');
    });

    test('is not added to a deleted account', () async {
      final bloc = newBloc()..add(UserEvent.accountStateReported(_suspension));

      await load(bloc, _account(UserStatus.deleted));

      expect(bloc.state.user?.restriction, isNull);
    });

    test('is kept when a load finds a guest', () async {
      when(tokens.containsRefreshToken).thenAnswer((_) async => false);
      final bloc = newBloc()..add(UserEvent.accountStateReported(_suspension));

      await refresh(bloc);

      expect(bloc.state.restriction?.reason, 'Spam');
    });

    for (final (name, event) in [
      ('a pending deletion', const UserEvent.accountStateReported(_deletion)),
      ('the end of the session', const UserEvent.restrictionEnded()),
      ('a sign-out', const UserEvent.signedOut()),
    ]) {
      test('is cleared by $name', () async {
        final bloc = newBloc()
          ..add(UserEvent.accountStateReported(_suspension));
        await pumpEventQueue();
        expect(bloc.state.restriction, isNotNull);

        bloc.add(event);
        await pumpEventQueue();

        expect(bloc.state.restriction, isNull);
      });
    }

    test('that ends right after its report stays ended', () async {
      final bloc = newBloc()
        ..add(UserEvent.accountStateReported(_suspension))
        ..add(const UserEvent.restrictionEnded());
      await pumpEventQueue();

      expect(bloc.state.restriction, isNull);
    });
  });
}

AccountModel _account(UserStatus status, {String id = 'user-1'}) =>
    AccountModel(
      id: id,
      email: 'user@example.com',
      status: status,
      isVerified: true,
      createdAt: DateTime.utc(2026),
    );

final _user = _account(UserStatus.active);
final _otherUser = _account(UserStatus.active, id: 'user-2');

final _suspension = AccountRestrictionReport(
  banned: false,
  statusReason: 'Spam',
  blockedUntil: DateTime.utc(2026, 12, 12),
);

const _deletion = AccountDeletionPendingReport();
