import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../support/user_repository_fixture.dart';

void main() {
  late UserRepository holder;
  late _MockRefresh refresh;

  setUp(() {
    holder = newUserRepository();
    refresh = _MockRefresh();
    when(
      () => refresh(CurrentUserRefresh.load),
    ).thenAnswer((_) async => const Right(null));
  });

  tearDown(() => holder.dispose());

  test('starts with the held user and follows the holder', () async {
    holder.hold(CurrentUserState(user: _user));
    final bloc = UserBloc(WatchCurrentUserUseCase(holder), refresh)
      ..add(const UserEvent.started());
    addTearDown(bloc.close);

    expect(bloc.state.user, _user);

    holder.hold(const CurrentUserState(status: StateStatus.success()));
    await bloc.stream.firstWhere((state) => state.user == null);

    expect(bloc.state.status.isSuccess, isTrue);
  });

  test('a refresh request loads the user again', () async {
    final bloc = UserBloc(WatchCurrentUserUseCase(holder), refresh)
      ..add(const UserEvent.refreshRequested());
    addTearDown(bloc.close);
    await pumpEventQueue();

    verify(() => refresh(CurrentUserRefresh.load)).called(1);
  });
}

final _user = User(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _MockRefresh extends Mock implements RefreshCurrentUserUseCase {}
