import 'dart:async';

import 'package:client_profile/src/features/current_user/data/repositories/in_memory_current_user_repository.dart';
import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/clear_current_user_use_case.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/get_current_user_use_case.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

void main() {
  late _MockGetCurrentUser getCurrentUser;
  late InMemoryCurrentUserRepository holder;
  late RefreshCurrentUserUseCase refresh;
  late List<Completer<Either<Failure, User?>>> loads;

  setUpAll(() => registerFallbackValue(_params));

  setUp(() {
    getCurrentUser = _MockGetCurrentUser();
    holder = InMemoryCurrentUserRepository();
    refresh = RefreshCurrentUserUseCase(getCurrentUser, holder);
    loads = [];
    when(() => getCurrentUser(any())).thenAnswer((_) {
      final load = Completer<Either<Failure, User?>>();
      loads.add(load);
      return load.future;
    });
  });

  tearDown(() => holder.dispose());

  test('a load shows loading, then the user', () async {
    final states = <CurrentUserState>[];
    holder.changes.listen(states.add);

    final done = refresh();
    loads.single.complete(Right(_user));
    await done;
    await pumpEventQueue();

    expect(states.map((state) => state.status), [
      const StateStatus.loading(),
      const StateStatus.success(),
    ]);
    expect(holder.state.user, _user);
  });

  test('a failed load keeps the user and shows the failure', () async {
    final first = refresh();
    loads.single.complete(Right(_user));
    await first;

    final second = refresh();
    loads.last.complete(const Left(UnknownFailure(source: 'test')));
    await second;

    expect(holder.state.user, _user);
    expect(holder.state.status.isError, isTrue);
  });

  test('a load replaced by a newer one is dropped', () async {
    final older = refresh();
    final newer = refresh();

    loads.first.complete(const Right(null));
    await older;
    expect(holder.state.status.isLoading, isTrue, reason: 'still waiting');

    loads.last.complete(Right(_user));
    await newer;

    expect(holder.state.user, _user);
    expect(holder.state.status.isSuccess, isTrue);
  });

  test('refreshed returns the state of the last load', () async {
    final answer = refresh.refreshed();
    await pumpEventQueue();
    // A newer load starts while the first one runs.
    unawaited(refresh());
    loads.first.complete(const Right(null));
    await pumpEventQueue();
    loads.last.complete(Right(_user));

    expect((await answer)?.user, _user);
  });

  test('refreshed returns null once the holder is disposed', () async {
    final answer = refresh.refreshed();
    holder.dispose();
    loads.single.complete(Right(_user));

    expect(await answer, isNull);
  });

  test('settled returns a settled user at once', () async {
    final done = refresh();
    loads.single.complete(Right(_user));
    await done;

    expect(await refresh.settled(), _user);
    verify(() => getCurrentUser(any())).called(1);
  });

  test('settled waits for the running load', () async {
    unawaited(refresh());
    final answer = refresh.settled();
    loads.single.complete(Right(_user));

    expect(await answer, _user);
  });

  test('settled with refresh waits for a new load', () async {
    final first = refresh();
    loads.single.complete(const Right(null));
    await first;

    final answer = refresh.settled(refresh: true);
    await pumpEventQueue();
    loads.last.complete(Right(_user));

    expect(await answer, _user);
  });

  test('settled gives the held user after the timeout', () async {
    unawaited(refresh());

    final answer = await refresh.settled(
      timeout: const Duration(milliseconds: 10),
    );

    expect(answer, isNull);
    expect(holder.state.status.isLoading, isTrue);
  });

  test('clearing drops the running load and holds a guest', () async {
    final done = refresh();
    ClearCurrentUserUseCase(refresh, holder)();
    loads.single.complete(Right(_user));
    await done;

    expect(
      holder.state,
      const CurrentUserState(
        status: StateStatus.success(),
        lastSettledWasGuest: true,
      ),
    );
  });
}

const GetCurrentUserParams _params = (cancelToken: null, timeout: null);

final _user = User(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _MockGetCurrentUser extends Mock implements GetCurrentUserUseCase {}
