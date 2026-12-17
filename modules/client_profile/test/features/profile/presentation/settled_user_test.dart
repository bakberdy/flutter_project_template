import 'dart:async';

import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockUserBloc extends Mock implements UserBloc {}

final _user = User(
  id: 'user-1',
  email: '',
  role: UserRole.user,
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

void main() {
  late _MockUserBloc bloc;
  late StreamController<UserState> states;
  late UserState current;

  setUpAll(() => registerFallbackValue(const UserEvent.refreshUser()));

  setUp(() {
    bloc = _MockUserBloc();
    states = StreamController<UserState>.broadcast();
    addTearDown(states.close);
    current = const UserState(status: StateStatus.loading());
    when(() => bloc.state).thenAnswer((_) => current);
    when(() => bloc.stream).thenAnswer((_) => states.stream);
  });

  test('a loaded user is returned at once', () async {
    current = UserState(user: _user, status: const StateStatus.success());

    expect(await settledUser(bloc), _user);
  });

  test('waits for a running refresh instead of seeing a guest', () async {
    final result = settledUser(bloc);
    states.add(UserState(user: _user, status: const StateStatus.success()));

    expect(await result, _user);
  });

  test('uses the current value after the timeout', () async {
    final result = await settledUser(
      bloc,
      timeout: const Duration(milliseconds: 10),
    );

    expect(result, isNull);
  });

  test('refresh requests a reload and returns the refreshed user', () async {
    current = const UserState(status: StateStatus.success());
    final result = settledUser(bloc, refresh: true);
    verify(() => bloc.add(any())).called(1);
    states
      ..add(const UserState(status: StateStatus.loading()))
      ..add(UserState(user: _user, status: const StateStatus.success()));

    expect((await result)?.isVerified, isTrue);
  });
}
