import 'package:core/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart';
import 'package:shared/src/features/current_user/data/repositories/user_repository_impl.dart';

class MockUserRemoteDataSource extends Mock implements UserRemoteDataSource {}

class MockUserLocalDataSource extends Mock implements UserLocalDataSource {}

class MockTokenStorage extends Mock implements TokenStorage {}

/// A user repository over mocked data sources; the local one saves and deletes
/// without error.
UserRepositoryImpl newUserRepository({
  UserRemoteDataSource? remote,
  UserLocalDataSource? local,
  TokenStorage? tokenStorage,
  Lock? sessionLock,
}) => UserRepositoryImpl(
  remote ?? MockUserRemoteDataSource(),
  local ?? newUserLocalDataSource(),
  tokenStorage ?? MockTokenStorage(),
  sessionLock ?? Lock(),
);

/// A local data source that saves and deletes without error.
MockUserLocalDataSource newUserLocalDataSource() {
  registerFallbackValue(
    AccountModel(
      id: '',
      status: UserStatus.active,
      isVerified: false,
      createdAt: DateTime.utc(2026),
    ),
  );
  final local = MockUserLocalDataSource();
  when(() => local.write(any())).thenAnswer((_) async {});
  when(local.delete).thenAnswer((_) async {});
  return local;
}
