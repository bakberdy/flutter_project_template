import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/user_repository_fixture.dart';

void main() {
  late MockUserRemoteDataSource remote;
  late MockTokenStorage tokens;
  late _HeldRestriction restrictions;
  late UserRepository holder;
  late RefreshCurrentUserUseCase refresh;
  late List<Completer<AccountModel>> loads;

  setUpAll(() => registerFallbackValue(ApiCancelToken()));

  setUp(() {
    remote = MockUserRemoteDataSource();
    tokens = MockTokenStorage();
    restrictions = _HeldRestriction();
    holder = newUserRepository(remote: remote, tokenStorage: tokens);
    refresh = RefreshCurrentUserUseCase(holder, restrictions);
    loads = [];
    when(tokens.containsRefreshToken).thenAnswer((_) async => true);
    when(
      () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) {
      final load = Completer<AccountModel>();
      loads.add(load);
      return load.future;
    });
  });

  tearDown(() => holder.dispose());

  test('a load shows loading, then the user', () async {
    final states = <CurrentUserState>[];
    holder.changes.listen(states.add);

    final done = refresh(CurrentUserRefresh.load);
    await pumpEventQueue();
    loads.single.complete(_user);
    await done;
    await pumpEventQueue();

    expect(states.map((state) => state.status), [
      const StateStatus.loading(),
      const StateStatus.success(),
    ]);
    expect(holder.state.user, _user);
  });

  test('a failed load keeps the user and shows the failure', () async {
    final first = refresh(CurrentUserRefresh.load);
    await pumpEventQueue();
    loads.single.complete(_user);
    await first;

    final second = refresh(CurrentUserRefresh.load);
    await pumpEventQueue();
    loads.last.completeError(Exception('offline'));
    await second;

    expect(holder.state.user, _user);
    expect(holder.state.status.isError, isTrue);
  });

  test('a load replaced by a newer one is dropped', () async {
    final older = refresh(CurrentUserRefresh.load);
    final newer = refresh(CurrentUserRefresh.load);

    await pumpEventQueue();

    loads.first.complete(_user);
    await older;
    expect(holder.state.status.isLoading, isTrue, reason: 'still waiting');

    await pumpEventQueue();

    loads.last.complete(_user);
    await newer;

    expect(holder.state.user, _user);
    expect(holder.state.status.isSuccess, isTrue);
  });

  test('refreshed returns the state of the last load', () async {
    final answer = refresh(CurrentUserRefresh.loadAndFollow);
    await pumpEventQueue();
    // A newer load starts while the first one runs.
    unawaited(refresh(CurrentUserRefresh.load));
    await pumpEventQueue();
    loads.first.complete(_user);
    await pumpEventQueue();
    await pumpEventQueue();
    loads.last.complete(_user);

    expect((await answer).toOption().toNullable()?.user, _user);
  });

  test('refreshed returns null once the holder is disposed', () async {
    final answer = refresh(CurrentUserRefresh.loadAndFollow);
    holder.dispose();
    await pumpEventQueue();
    loads.single.complete(_user);

    expect((await answer).toOption().toNullable(), isNull);
  });

  test('settled returns a settled user at once', () async {
    final done = refresh(CurrentUserRefresh.load);
    await pumpEventQueue();
    loads.single.complete(_user);
    await done;

    final settled = await refresh(CurrentUserRefresh.settle);
    expect(settled.toOption().toNullable()?.user, _user);
    verify(
      () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).called(1);
  });

  test('settled waits for the running load', () async {
    unawaited(refresh(CurrentUserRefresh.load));
    final answer = refresh(CurrentUserRefresh.settle);
    await pumpEventQueue();
    loads.single.complete(_user);

    expect((await answer).toOption().toNullable()?.user, _user);
  });

  testWidgets('settled gives the held user after the timeout', (tester) async {
    unawaited(refresh(CurrentUserRefresh.load));
    CurrentUserState? answer;
    unawaited(
      refresh(CurrentUserRefresh.settle).then(
        (result) => answer = result.toOption().toNullable(),
      ),
    );

    await tester.pump(settledUserTimeout + const Duration(seconds: 1));

    expect(answer, isNotNull);
    expect(answer?.user, isNull);
    expect(holder.state.status.isLoading, isTrue);

    // The load ends, so its own timeout does not outlive the test.
    loads.single.complete(_user);
    await tester.pump();
  });

  test('clearing drops the running load and holds a guest', () async {
    final done = refresh(CurrentUserRefresh.load);
    holder
      ..cancelLoad()
      ..hold(holder.state.signedOut());
    await pumpEventQueue();
    loads.single.complete(_user);
    await done;

    expect(
      holder.state,
      const CurrentUserState(
        status: StateStatus.success(),
        lastSettledWasGuest: true,
      ),
    );
  });

  group('the loaded user', () {
    AccountModel statusOf(UserStatus status) => AccountModel(
      id: 'user-id',
      status: status,
      isVerified: true,
      createdAt: DateTime.utc(2026),
    );

    Future<User?> load(UserStatus status) async {
      final done = refresh(CurrentUserRefresh.load);
      await pumpEventQueue();
      loads.single.complete(statusOf(status));
      await done;
      return holder.state.user;
    }

    test(
      'nobody signed in is a guest, and the saved user is forgotten',
      () async {
        when(tokens.containsRefreshToken).thenAnswer((_) async => false);

        await refresh(CurrentUserRefresh.load);

        expect(holder.state.user, isNull);
        expect(holder.state.status.isSuccess, isTrue);
        verifyNever(
          () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
        );
      },
    );

    test('an unreadable session is a failure', () async {
      when(tokens.containsRefreshToken).thenThrow(Exception('storage'));

      await refresh(CurrentUserRefresh.load);

      expect(holder.state.status.isError, isTrue);
      verifyNever(
        () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      );
    });

    test('adds the held details to a suspended account', () async {
      final restriction = AccountRestriction(
        status: UserStatus.suspended,
        reason: 'Spam',
        blockedUntil: DateTime.utc(2026, 12, 12),
      );
      restrictions.hold(restriction);

      final user = await load(UserStatus.suspended);

      expect(user?.restriction, restriction);
    });

    test('a banned account without held details gets its status', () async {
      final user = await load(UserStatus.banned);

      expect(
        user?.restriction,
        const AccountRestriction(status: UserStatus.banned),
      );
    });

    test('details of another status are not used', () async {
      restrictions.hold(
        const AccountRestriction(status: UserStatus.suspended, reason: 'old'),
      );

      final user = await load(UserStatus.banned);

      expect(
        user?.restriction,
        const AccountRestriction(status: UserStatus.banned),
      );
    });

    test('an active answer does not wipe freshly held details', () async {
      const held = AccountRestriction(status: UserStatus.suspended);
      restrictions.hold(held);

      final user = await load(UserStatus.active);

      expect(user?.restriction, isNull);
      expect(restrictions.current, held);
    });

    test('restricted, then deleted: no restriction on the user', () async {
      restrictions.hold(const AccountRestriction(status: UserStatus.suspended));

      final user = await load(UserStatus.deleted);

      expect(user?.restriction, isNull);
    });

    test('a guest leaves the holder alone', () async {
      const held = AccountRestriction(status: UserStatus.suspended);
      restrictions.hold(held);
      when(tokens.containsRefreshToken).thenAnswer((_) async => false);

      await refresh(CurrentUserRefresh.load);

      expect(restrictions.current, held);
    });
  });
}

final _user = AccountModel(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _HeldRestriction extends Fake implements AccountRestrictionRepository {
  @override
  AccountRestriction? current;

  @override
  void hold(AccountRestriction restriction) => current = restriction;

  @override
  void clear() => current = null;
}
