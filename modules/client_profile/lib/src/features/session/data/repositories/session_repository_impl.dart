import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SessionRepository)
class SessionRepositoryImpl implements SessionRepository {
  const SessionRepositoryImpl(this._tokenStorage, this._sessionLock);

  final TokenStorage _tokenStorage;

  /// A token renewal that still runs must not save its pair afterwards.
  final Lock _sessionLock;

  @override
  FutureEither<void> clearTokens() async {
    try {
      await _sessionLock.synchronized(_tokenStorage.clearTokens);
      return const Right(null);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.clearTokens'));
    }
  }
}
