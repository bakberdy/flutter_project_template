import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

User _user(String id) => User(
  id: id,
  email: '$id@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

void main() {
  const failure = NoConnectionFailure(source: 't');

  test('a guest load is remembered through the next loading', () {
    final state = const CurrentUserState().loaded(null).loading();

    expect(state.status.isLoading, isTrue);
    expect(state.lastSettledWasGuest, isTrue);
  });

  test('a failure forgets the guest and stays while a retry runs', () {
    final state = const CurrentUserState()
        .loaded(null)
        .failed(failure)
        .loading();

    expect(state.lastSettledWasGuest, isFalse);
    expect(state.lastFailure, failure);

    final loaded = state.loaded(_user('a'));
    expect(loaded.lastFailure, isNull);
    expect(loaded.lastSettledWasGuest, isFalse);
  });

  test('only a direct switch between two users counts', () {
    var state = const CurrentUserState().loaded(_user('a'));
    expect(state.accountChanges, 0);

    state = state.loaded(_user('a'));
    expect(state.accountChanges, 0);

    state = state.loaded(_user('b'));
    expect(state.accountChanges, 1);

    state = state.signedOut().loaded(_user('c'));
    expect(state.accountChanges, 1);
    expect(state.user?.id, 'c');
  });

  test('a failure keeps the last known user', () {
    final state = const CurrentUserState().loaded(_user('a')).failed(failure);

    expect(state.user?.id, 'a');
    expect(state.status, const StateStatus.error(failure));
  });
}
