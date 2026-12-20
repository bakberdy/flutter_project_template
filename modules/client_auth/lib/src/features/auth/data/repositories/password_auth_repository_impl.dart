import 'package:client_auth/src/features/auth/data/datasources/password_auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/mappers/password_auth_failure_mapper.dart';
import 'package:client_auth/src/features/auth/data/repositories/auth_session_support.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/repositories/password_auth_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: PasswordAuthRepository)
class PasswordAuthRepositoryImpl implements PasswordAuthRepository {
  PasswordAuthRepositoryImpl(
    this._remoteDataSource,
    TokenStorage tokenStorage,
    DeviceInfoService deviceInfoService,
  ) : _session = AuthSessionSupport(tokenStorage, deviceInfoService);

  final PasswordAuthRemoteDataSource _remoteDataSource;
  final AuthSessionSupport _session;

  @override
  FutureEither<SignInOutcome> signIn(PasswordCredentials credentials) async {
    try {
      final response = await _remoteDataSource.signIn(
        username: credentials.username,
        password: credentials.password,
      );
      return await _session.outcome(response);
    } on Object catch (error) {
      final failure = await AuthSessionSupport.failure(
        error,
        '$runtimeType.signIn',
      );
      return Left(failure.toPasswordAuthFailure());
    }
  }
}
