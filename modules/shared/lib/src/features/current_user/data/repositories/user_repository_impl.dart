import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart';
import 'package:shared/src/features/current_user/data/datasources/user_remote_data_source.dart';
import 'package:shared/src/features/current_user/data/models/account_model/account_model.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';

/// How long the service may take to end the session before the device is
/// cleared without its answer. Requests may wait for the lock that long.
const logOutRequestTimeout = Duration(seconds: 30);

/// Loads the user from the service and saves it on the device.
@LazySingleton(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(
    this._remote,
    this._local,
    this._tokenStorage,
    this._sessionLock,
  );

  final UserRemoteDataSource _remote;
  final UserLocalDataSource _local;
  final TokenStorage _tokenStorage;

  /// A token renewal that still runs must not save its pair after a log-out,
  /// and the log-out needs the refresh token that renewal saves.
  final Lock _sessionLock;

  @override
  FutureEither<bool> hasSession() async {
    try {
      return Right(await _tokenStorage.containsRefreshToken());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.hasSession'));
    }
  }

  @override
  FutureEither<User?> savedUser() async {
    try {
      return Right(await _local.read());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.savedUser'));
    }
  }

  @override
  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken}) async {
    final AccountModel account;
    try {
      account = await _remote.getCurrentUser(cancelToken: cancelToken);
    } on Object catch (e) {
      return Left(await _failureOf(e, source: '$runtimeType.getCurrentUser'));
    }
    // Not waited for: a running token renewal can hold the lock for long.
    unawaited(_save(account));
    return Right(account);
  }

  @override
  FutureEither<void> logOut() async {
    try {
      // A running renewal replaces the refresh token: the lock waits for the
      // one it saves. The tokens go last, so a request sent meanwhile is not
      // one of a guest.
      await _sessionLock.synchronized(() async {
        try {
          final refreshToken = await _tokenStorage.getRefreshToken();
          if (refreshToken != null) {
            await _remote
                .logOut(refreshToken: refreshToken)
                .timeout(logOutRequestTimeout);
          }
        } finally {
          await forgetSavedUser();
          await _tokenStorage.clearTokens();
        }
      });
      return const Right(null);
    } on Object catch (e) {
      return Left(await _failureOf(e, source: '$runtimeType.logOut'));
    }
  }

  @override
  FutureEither<void> forgetSavedUser() async {
    try {
      await _local.delete();
      return const Right(null);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.forgetSavedUser'));
    }
  }

  /// An answer the data source could not read is an error, not an exception.
  Future<Failure> _failureOf(Object error, {required String source}) async {
    if (error is! Exception) return InvalidResponseFailure(source: source);
    if (error is ApiException && error.type == ApiExceptionType.cancel) {
      return Failure.requestCancelled(source);
    }
    return error.toFailure(source: source);
  }

  /// Saves only while a session is stored: an answer that arrives after a
  /// log-out must not bring the user back. A failed save only means the next
  /// start has no saved user.
  Future<void> _save(AccountModel account) async {
    try {
      await _sessionLock.synchronized(() async {
        if (!await _tokenStorage.containsRefreshToken()) return;
        await _local.write(AccountModel.fromEntity(account));
      });
    } on Object {
      return;
    }
  }
}
