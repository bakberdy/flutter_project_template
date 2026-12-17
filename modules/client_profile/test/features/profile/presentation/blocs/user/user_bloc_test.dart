import 'dart:async';

import 'package:client_profile/src/features/account_status/data/storage/in_memory_account_restriction_holder.dart';
import 'package:client_profile/src/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:client_profile/src/features/profile/domain/usecases/get_current_user_use_case.dart';
import 'package:client_profile/src/features/profile/domain/usecases/log_out_use_case.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user/user_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

void main() {
  test('clears the current user when the session is missing', () async {
    final repository = _MockUserProfileRepository();
    var hasSession = true;
    when(repository.hasSession).thenAnswer((_) async => Right(hasSession));
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(_user));
    final bloc = UserBloc(
      GetCurrentUserUseCase(repository, InMemoryAccountRestrictionHolder()),
      LogOutUseCase(
        repository,
        InMemoryAccountRestrictionHolder(),
        SignOutHooks(),
      ),
    );
    addTearDown(bloc.close);

    bloc.add(const UserEvent.refreshUser());
    await bloc.stream.firstWhere(
      (state) => state.status.isSuccess && state.user == _user,
    );

    hasSession = false;
    bloc.add(const UserEvent.refreshUser());
    await bloc.stream.firstWhere(
      (state) => state.status.isSuccess && state.user == null,
    );

    verify(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).called(1);
  });

  test(
    'logout cannot be overwritten by a late current-user response',
    () async {
      final repository = _MockUserProfileRepository();
      final currentUser = Completer<Either<Failure, User>>();
      when(repository.hasSession).thenAnswer((_) async => const Right(true));
      when(
        () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) => currentUser.future);
      when(
        repository.logOut,
      ).thenAnswer((_) async => const Right<Failure, void>(null));
      final bloc = UserBloc(
        GetCurrentUserUseCase(repository, InMemoryAccountRestrictionHolder()),
        LogOutUseCase(
          repository,
          InMemoryAccountRestrictionHolder(),
          SignOutHooks(),
        ),
      );
      addTearDown(bloc.close);

      bloc.add(const UserEvent.refreshUser());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const UserEvent.logout());
      await bloc.stream.firstWhere(
        (state) => state.status.isSuccess && state.user == null,
      );

      currentUser.complete(Right(_user));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state.user, isNull);
      expect(bloc.state.status.isSuccess, isTrue);
    },
  );

  test('a failed sign-out request still ends as a signed-out guest', () async {
    final repository = _MockUserProfileRepository();
    when(repository.hasSession).thenAnswer((_) async => const Right(true));
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(_user));
    when(repository.logOut).thenAnswer(
      (_) async => const Left<Failure, void>(UnknownFailure(source: 'test')),
    );
    final bloc = UserBloc(
      GetCurrentUserUseCase(repository, InMemoryAccountRestrictionHolder()),
      LogOutUseCase(
        repository,
        InMemoryAccountRestrictionHolder(),
        SignOutHooks(),
      ),
    );
    addTearDown(bloc.close);

    bloc.add(const UserEvent.refreshUser());
    await bloc.stream.firstWhere((state) => state.user == _user);
    bloc.add(const UserEvent.logout());
    await bloc.stream.firstWhere(
      (state) => state.status.isSuccess && state.user == null,
    );

    expect(bloc.state.status.isError, isFalse);
  });
}

final _user = User(
  id: 'user-1',
  email: 'user@example.com',
  role: UserRole.user,
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _MockUserProfileRepository extends Mock
    implements UserProfileRepository {}
