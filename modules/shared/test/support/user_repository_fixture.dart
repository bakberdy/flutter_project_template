import 'package:core/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart';
import 'package:shared/src/features/current_user/data/repositories/user_repository_impl.dart';

class MockUserRemoteDataSource extends Mock implements UserRemoteDataSource {}

class MockUserLocalDataSource extends Mock implements UserLocalDataSource {}

class MockTokenStorage extends Mock implements TokenStorage {}

/// A user repository over mocked data sources that save and delete without
/// error, holding [saved] as the user read from the device.
UserRepositoryImpl newUserRepository({
  User? saved,
  UserRemoteDataSource? remote,
  TokenStorage? tokenStorage,
}) {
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
  return UserRepositoryImpl(
    remote ?? MockUserRemoteDataSource(),
    local,
    tokenStorage ?? MockTokenStorage(),
    savedUser: saved,
  );
}
