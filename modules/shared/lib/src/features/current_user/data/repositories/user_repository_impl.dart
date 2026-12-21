import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/domain/entities/user.dart';
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart';
import 'package:shared/src/features/current_user/data/datasources/user_remote_data_source.dart';
import 'package:shared/src/features/current_user/data/models/account_model/account_model.dart';
import 'package:shared/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart';

/// Loads the user from the service, holds it in memory and saves it on the
/// device. The saved user is read once when the container builds it, before
/// the first route is decided; a storage failure counts as no saved user.
@Singleton(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(
    this._remote,
    this._local,
    this._tokenStorage, {
    User? savedUser,
  }) : _state = CurrentUserState(user: savedUser);

  @FactoryMethod(preResolve: true)
  static Future<UserRepositoryImpl> create(
    UserRemoteDataSource remote,
    UserLocalDataSource local,
    TokenStorage tokenStorage,
  ) async {
    User? saved;
    try {
      saved = await local.read();
    } on Object {
      saved = null;
    }
    return UserRepositoryImpl(remote, local, tokenStorage, savedUser: saved);
  }

  final UserRemoteDataSource _remote;
  final UserLocalDataSource _local;
  final TokenStorage _tokenStorage;
  final _changes = StreamController<CurrentUserState>.broadcast();
  CurrentUserState _state;
  ApiCancelToken? _loadToken;

  @override
  CurrentUserState get state => _state;

  @override
  Stream<CurrentUserState> get changes => _changes.stream;

  @override
  bool get isClosed => _changes.isClosed;

  @override
  void hold(CurrentUserState state) {
    if (isClosed || state == _state) return;
    _state = state;
    _changes.add(state);
  }

  @override
  ApiCancelToken? get loadToken => _loadToken;

  @override
  void startLoad(ApiCancelToken token) {
    _loadToken?.cancel();
    _loadToken = token;
  }

  @override
  void endLoad() => _loadToken = null;

  @override
  void cancelLoad() {
    _loadToken?.cancel();
    _loadToken = null;
  }

  @override
  @disposeMethod
  void dispose() => unawaited(_changes.close());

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
    final AccountModel account;
    try {
      account = await _remote.getCurrentUser(cancelToken: cancelToken);
    } on Exception catch (e) {
      if (e is ApiException && e.type == ApiExceptionType.cancel) {
        return Left(Failure.requestCancelled('$runtimeType.getCurrentUser'));
      }
      return Left(await e.toFailure(source: '$runtimeType.getCurrentUser'));
    }
    await _save(account);
    return Right(account);
  }

  @override
  FutureEither<void> logOut() async {
    try {
      await _remote.logOut();
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.logOut'));
    } finally {
      await _tokenStorage.clearTokens();
      await forgetSavedUser();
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

  /// A failed save only means the next start has no saved user.
  Future<void> _save(AccountModel account) async {
    try {
      await _local.write(AccountModel.fromEntity(account));
    } on Object {
      return;
    }
  }
}
