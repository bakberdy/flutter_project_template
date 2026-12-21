import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../../support/user_repository_fixture.dart';

void main() {
  const guest = CurrentUserState(status: StateStatus.success());

  test('starts with the user read from the device, unsettled', () {
    final holder = newUserRepository(saved: _saved);
    addTearDown(holder.dispose);

    expect(holder.state.user, _saved);
    expect(holder.state.isSettled, isFalse);
  });

  test('starts unsettled, with no user', () {
    final holder = newUserRepository();
    addTearDown(holder.dispose);

    expect(holder.state, const CurrentUserState());
    expect(holder.state.isSettled, isFalse);
  });

  test('holds a state and reports it once', () async {
    final holder = newUserRepository();
    addTearDown(holder.dispose);
    final changes = <CurrentUserState>[];
    holder.changes.listen(changes.add);

    holder
      ..hold(guest)
      ..hold(guest);
    await pumpEventQueue();

    expect(holder.state, guest);
    expect(changes, [guest]);
  });

  test('a disposed holder ignores new states', () {
    final holder = newUserRepository()
      ..dispose()
      ..hold(guest);

    expect(holder.isClosed, isTrue);
    expect(holder.state, const CurrentUserState());
  });

  group('the running load', () {
    test('a newer load cancels the older one and takes its place', () {
      final holder = newUserRepository();
      addTearDown(holder.dispose);
      final older = ApiCancelToken();
      final newer = ApiCancelToken();

      holder
        ..startLoad(older)
        ..startLoad(newer);

      expect(older.isCancelled, isTrue);
      expect(newer.isCancelled, isFalse);
      expect(holder.loadToken, same(newer));
    });

    test('ending the load leaves none running', () {
      final holder = newUserRepository();
      addTearDown(holder.dispose);

      holder
        ..startLoad(ApiCancelToken())
        ..endLoad();

      expect(holder.loadToken, isNull);
    });

    test('cancelling stops the running load', () {
      final holder = newUserRepository();
      addTearDown(holder.dispose);
      final load = ApiCancelToken();

      holder
        ..startLoad(load)
        ..cancelLoad();

      expect(load.isCancelled, isTrue);
      expect(holder.loadToken, isNull);
    });
  });
}

final _saved = User(
  id: 'user-1',
  email: '',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);
