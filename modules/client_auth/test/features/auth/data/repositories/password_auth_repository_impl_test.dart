import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/features/auth/data/datasources/password_auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/models/sign_in_result.dart';
import 'package:client_auth/src/features/auth/data/repositories/password_auth_repository_impl.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements PasswordAuthRemoteDataSource {}

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockDeviceInfo extends Mock implements DeviceInfoService {}

DioException _dioError(int status, Map<String, dynamic> details) {
  final request = RequestOptions(path: '/auth/login');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: {'message': 'Localized', 'code': status, 'details': details},
    ),
  );
}

void main() {
  setUp(useSampleApiErrors);

  const credentials = PasswordCredentials(username: 'user', password: 'pass');
  const tokens = SessionTokens(accessToken: 'access', refreshToken: 'refresh');

  late _MockRemote remote;
  late _MockTokenStorage storage;
  late PasswordAuthRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    storage = _MockTokenStorage();
    repository = PasswordAuthRepositoryImpl(
      remote,
      storage,
      _MockDeviceInfo(),
    );
    when(() => storage.saveAccessToken(any())).thenAnswer((_) async {});
    when(() => storage.saveRefreshToken(any())).thenAnswer((_) async {});
    when(storage.clearTokens).thenAnswer((_) async {});
  });

  When<Future<SignedInResult>> whenSignIn() => when(
    () => remote.signIn(
      username: any(named: 'username'),
      password: any(named: 'password'),
    ),
  );

  test('a signed-in answer stores both tokens and returns the user', () async {
    whenSignIn().thenAnswer(
      (_) async => const SignedInResult(userId: 'user-1', tokens: tokens),
    );

    final result = await repository.signIn(credentials);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      const SignedIn(userId: 'user-1', consentRequired: false),
    );
    verify(() => storage.saveRefreshToken('refresh')).called(1);
    verify(() => storage.saveAccessToken('access')).called(1);
    verify(
      () => remote.signIn(username: 'user', password: 'pass'),
    ).called(1);
  });

  test(
    'a token write that fails is an unknown failure, nothing kept',
    () async {
      whenSignIn().thenAnswer(
        (_) async => const SignedInResult(userId: 'user-1', tokens: tokens),
      );
      when(() => storage.saveAccessToken(any())).thenThrow(Exception('disk'));

      final result = await repository.signIn(credentials);

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<UnknownFailure>(),
      );
      verify(storage.clearTokens).called(1);
    },
  );

  test('INVALID_CREDENTIALS becomes the typed failure', () async {
    whenSignIn().thenThrow(
      _dioError(400, {
        'type': 'snackbar',
        'statusCode': 400,
        'errorCode': 'INVALID_CREDENTIALS',
      }),
    );

    final result = await repository.signIn(credentials);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<InvalidCredentialsFailure>(),
    );
    verifyNever(() => storage.saveAccessToken(any()));
  });

  test('another backend code stays a backend failure', () async {
    whenSignIn().thenThrow(
      _dioError(500, {
        'type': 'snackbar',
        'statusCode': 500,
        'errorCode': 'SOMETHING_ELSE',
      }),
    );

    final result = await repository.signIn(credentials);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<BackendFailure>(),
    );
  });

  test('an answer that cannot be read is an invalid response', () async {
    whenSignIn().thenThrow(const FormatException('bad'));

    final result = await repository.signIn(credentials);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<InvalidResponseFailure>(),
    );
  });
}
