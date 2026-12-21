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
}

final _saved = User(
  id: 'user-1',
  email: '',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);
