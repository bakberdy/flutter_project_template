import 'package:client_profile/src/common/data/models/account_record.dart';
import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: UserProfileRepository)
class UserProfileRepositoryImpl implements UserProfileRepository {
  UserProfileRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final UserProfileRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  FutureEither<bool> hasSession() async {
    try {
      return Right(await _tokenStorage.containsRefreshToken());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.hasSession'));
    }
  }

  @override
  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken}) async {
    try {
      return Right(
        (await _remoteDataSource.getCurrentUser(
          cancelToken: cancelToken,
        )).toUser(),
      );
    } on Exception catch (e) {
      if (e is ApiException && e.type == ApiExceptionType.cancel) {
        return Left(Failure.requestCancelled('$runtimeType.getCurrentUser'));
      }
      return Left(await e.toFailure(source: '$runtimeType.getCurrentUser'));
    }
  }

  @override
  FutureEither<void> logOut() async {
    try {
      await _remoteDataSource.logOut();
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.logOut'));
    } finally {
      await _tokenStorage.clearTokens();
    }
  }
}

extension on AccountRecord {
  /// The restriction details are not part of the record: the profile use case
  /// adds the held ones.
  User toUser() => User(
    id: userId,
    email: '',
    role: UserRole.user,
    status: status,
    isVerified: phoneVerified,
    createdAt: createdAt,
    displayName: displayName,
  );
}
