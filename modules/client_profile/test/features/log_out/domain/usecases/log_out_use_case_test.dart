import 'dart:async';

import 'package:client_profile/src/common/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_profile/src/common/data/repositories/user_profile_repository_impl.dart';
import 'package:client_profile/src/common/domain/repositories/user_profile_repository.dart';
import 'package:client_profile/src/features/account_status/data/repositories/in_memory_account_restriction_repository.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/clear_current_user_use_case.dart';
import 'package:client_profile/src/features/log_out/domain/usecases/log_out_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

const _noHook = (beforeSignOut: null);

void main() {
  late _MockUserProfileRepository repository;
  late AccountRestrictionRepository restrictions;
  late LogOutUseCase useCase;
  late _MockClearCurrentUser clearCurrentUser;

  setUp(() {
    repository = _MockUserProfileRepository();
    restrictions = InMemoryAccountRestrictionRepository()
      ..hold(const AccountRestriction(status: UserStatus.banned));
    clearCurrentUser = _MockClearCurrentUser();
    useCase = LogOutUseCase(
      repository,
      restrictions,
      clearCurrentUser,
    );
  });

  test('signs out through the repository', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    final result = await useCase(_noHook);

    expect(result.isRight(), isTrue);
    verify(repository.logOut).called(1);
  });

  test('forgets the signed-in user', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    await useCase(_noHook);

    verify(() => clearCurrentUser()).called(1);
  });

  test('forgets the restriction of the signed-out account', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    await useCase(_noHook);

    expect(restrictions.current, isNull);
  });

  test('runs the callback of the caller before the request', () async {
    final steps = <String>[];
    when(repository.logOut).thenAnswer((_) async {
      steps.add('request');
      return const Right<Failure, void>(null);
    });

    await useCase((
      beforeSignOut: () async => steps.add('callback'),
    ));

    expect(steps, ['callback', 'request']);
  });

  testWidgets('a callback slower than the timeout does not block it', (
    tester,
  ) async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    var finished = false;
    unawaited(
      useCase((beforeSignOut: () => Completer<void>().future)).then((_) {
        finished = true;
      }),
    );

    await tester.pump(beforeSignOutTimeout + const Duration(seconds: 1));

    expect(finished, isTrue);
    verify(repository.logOut).called(1);
  });

  test('a remote failure still ends signed out', () async {
    when(repository.logOut).thenAnswer(
      (_) async => const Left<Failure, void>(UnknownFailure(source: 'test')),
    );

    final result = await useCase(_noHook);

    expect(result.isRight(), isTrue);
  });

  test(
    'offline: the remote call fails, tokens are cleared, result is guest',
    () async {
      final remote = _MockRemoteDataSource();
      final tokenStorage = _MockTokenStorage();
      when(remote.logOut).thenThrow(Exception('offline'));
      when(tokenStorage.clearTokens).thenAnswer((_) async {});
      final realUseCase = LogOutUseCase(
        UserProfileRepositoryImpl(remote, tokenStorage),
        restrictions,
        clearCurrentUser,
      );

      final result = await realUseCase(_noHook);

      expect(result.isRight(), isTrue);
      verify(tokenStorage.clearTokens).called(1);
    },
  );
}

class _MockRemoteDataSource extends Mock
    implements UserProfileRemoteDataSource {}

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockUserProfileRepository extends Mock
    implements UserProfileRepository {}

class _MockClearCurrentUser extends Mock implements ClearCurrentUserUseCase {}
