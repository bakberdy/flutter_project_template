import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart';
import 'package:shared/src/features/current_user/data/repositories/user_repository_impl.dart';

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late _MockTokenStorage tokenStorage;
  late UserRepository repository;

  setUpAll(() => registerFallbackValue(_account));

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    tokenStorage = _MockTokenStorage();
    when(() => remote.logOut()).thenAnswer((_) async {});
    when(() => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')))
        .thenAnswer((_) async => _account);
    when(() => tokenStorage.clearTokens()).thenAnswer((_) async {});
    when(() => local.write(any())).thenAnswer((_) async {});
    when(local.delete).thenAnswer((_) async {});
    repository = UserRepositoryImpl(remote, local, tokenStorage);
  });

  tearDown(() => repository.dispose());

  test('logout clears local tokens after a successful API request', () async {
    final result = await repository.logOut();

    expect(result.isRight(), isTrue);
    verify(() => remote.logOut()).called(1);
    verify(() => tokenStorage.clearTokens()).called(1);
  });

  test('logout clears local tokens when the API request fails', () async {
    when(() => remote.logOut()).thenThrow(Exception('offline'));

    final result = await repository.logOut();

    expect(result.isLeft(), isTrue);
    verify(() => remote.logOut()).called(1);
    verify(() => tokenStorage.clearTokens()).called(1);
  });

  test('logout empties the saved user', () async {
    await repository.logOut();

    verify(local.delete).called(1);
  });

  test('a loaded user is saved on the device', () async {
    final result = await repository.getCurrentUser();

    expect(result.isRight(), isTrue);
    verify(() => local.write(any())).called(1);
  });

  test('a user that cannot be saved is still returned', () async {
    when(() => local.write(any())).thenThrow(Exception('storage'));

    final result = await repository.getCurrentUser();

    expect(result.isRight(), isTrue);
  });

  test('a failed load saves nothing', () async {
    when(
      () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenThrow(Exception('offline'));

    final result = await repository.getCurrentUser();

    expect(result.isLeft(), isTrue);
    verifyNever(() => local.write(any()));
  });

  test(
    'the saved user can be emptied, and a storage error is a failure',
    () async {
      expect((await repository.forgetSavedUser()).isRight(), isTrue);

      when(local.delete).thenThrow(Exception('storage'));

      expect((await repository.forgetSavedUser()).isLeft(), isTrue);
    },
  );

  group('create', () {
    test('holds the user read from the device', () async {
      when(local.read).thenAnswer((_) async => _account);

      final created = await UserRepositoryImpl.create(
        remote,
        local,
        tokenStorage,
      );
      addTearDown(created.dispose);

      expect(created.state.user, _account);
      expect(created.state.status.isInitial, isTrue);
    });

    test('a storage failure counts as no saved user', () async {
      when(local.read).thenThrow(Exception('storage'));

      final created = await UserRepositoryImpl.create(
        remote,
        local,
        tokenStorage,
      );
      addTearDown(created.dispose);

      expect(created.state.user, isNull);
    });
  });
}

final _account = AccountModel(
  id: 'user-1',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _MockRemote extends Mock implements UserRemoteDataSource {}

class _MockLocal extends Mock implements UserLocalDataSource {}

class _MockTokenStorage extends Mock implements TokenStorage {}
