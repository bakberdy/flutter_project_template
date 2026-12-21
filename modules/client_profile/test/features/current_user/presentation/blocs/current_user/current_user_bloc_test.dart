import 'package:client_profile/src/features/current_user/data/repositories/in_memory_current_user_repository.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/watch_current_user_use_case.dart';
import 'package:client_profile/src/features/current_user/presentation/blocs/current_user/current_user_bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

void main() {
  late InMemoryCurrentUserRepository holder;
  late _MockRefresh refresh;

  setUp(() {
    holder = InMemoryCurrentUserRepository();
    refresh = _MockRefresh();
    when(() => refresh()).thenAnswer((_) async {});
  });

  tearDown(() => holder.dispose());

  test('starts with the held user and follows the holder', () async {
    holder.hold(CurrentUserState(user: _user));
    final bloc = CurrentUserBloc(WatchCurrentUserUseCase(holder), refresh)
      ..add(const CurrentUserEvent.started());
    addTearDown(bloc.close);

    expect(bloc.state.user, _user);

    holder.hold(const CurrentUserState(status: StateStatus.success()));
    await bloc.stream.firstWhere((state) => state.user == null);

    expect(bloc.state.status.isSuccess, isTrue);
  });

  test('a refresh request loads the user again', () async {
    final bloc = CurrentUserBloc(WatchCurrentUserUseCase(holder), refresh)
      ..add(const CurrentUserEvent.refreshRequested());
    addTearDown(bloc.close);
    await pumpEventQueue();

    verify(() => refresh()).called(1);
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
