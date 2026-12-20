import 'package:client_profile/src/common/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_profile/src/common/data/repositories/user_profile_repository_impl.dart';
import 'package:client_profile/src/common/domain/repositories/user_profile_repository.dart';
import 'package:client_profile/src/features/account_status/data/storage/in_memory_account_restriction_holder.dart';
import 'package:client_profile/src/features/current_user/domain/usecases/clear_current_user_use_case.dart';
import 'package:client_profile/src/features/log_out/domain/usecases/log_out_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

void main() {
  late _MockUserProfileRepository repository;
  late AccountRestrictionHolder holder;
  late LogOutUseCase useCase;
  late _MockClearCurrentUser clearCurrentUser;

  setUp(() {
    repository = _MockUserProfileRepository();
    holder = InMemoryAccountRestrictionHolder()
      ..hold(const AccountRestriction(status: UserStatus.banned));
    clearCurrentUser = _MockClearCurrentUser();
    useCase = LogOutUseCase(
      repository,
      holder,
      SignOutHooks(),
      clearCurrentUser,
    );
  });

  test('signs out through the repository', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    final result = await useCase(const NoParams());

    expect(result.isRight(), isTrue);
    verify(repository.logOut).called(1);
  });

  test('forgets the signed-in user', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    await useCase(const NoParams());

    verify(() => clearCurrentUser()).called(1);
  });

  test('forgets the restriction of the signed-out account', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    await useCase(const NoParams());

    expect(holder.current, isNull);
  });

  test('a remote failure still ends signed out', () async {
    when(repository.logOut).thenAnswer(
      (_) async => const Left<Failure, void>(UnknownFailure(source: 'test')),
    );

    final result = await useCase(const NoParams());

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
        holder,
        SignOutHooks(),
        clearCurrentUser,
      );

      final result = await realUseCase(const NoParams());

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
