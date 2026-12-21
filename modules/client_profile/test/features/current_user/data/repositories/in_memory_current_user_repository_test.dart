import 'package:client_profile/src/features/current_user/data/repositories/in_memory_current_user_repository.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const guest = CurrentUserState(status: StateStatus.success());

  test('starts unsettled, with no user', () {
    final holder = InMemoryCurrentUserRepository();
    addTearDown(holder.dispose);

    expect(holder.state, const CurrentUserState());
    expect(holder.state.isSettled, isFalse);
  });

  test('holds a state and reports it once', () async {
    final holder = InMemoryCurrentUserRepository();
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

  test('a disposed holder ignores new states', () async {
    final holder = InMemoryCurrentUserRepository();
    holder.dispose();

    holder.hold(guest);

    expect(holder.isClosed, isTrue);
    expect(holder.state, const CurrentUserState());
  });
}
