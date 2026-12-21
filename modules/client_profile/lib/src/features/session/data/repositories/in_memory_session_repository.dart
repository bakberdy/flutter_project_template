import 'dart:async';

import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Holds the phase of the session in memory only: a restart begins active.
/// It lives as long as the container.
@LazySingleton(as: SessionRepository)
class InMemorySessionRepository implements SessionRepository {
  InMemorySessionRepository(this._tokenStorage);

  final TokenStorage _tokenStorage;
  final _changes = StreamController<SessionPhase>.broadcast();

  SessionPhase _phase = const SessionActive();

  @override
  SessionPhase get phase => _phase;

  @override
  Stream<SessionPhase> get changes => _changes.stream;

  @override
  Either<Failure, Unit> hold(SessionPhase phase) {
    if (phase != _phase) {
      _phase = phase;
      _changes.add(phase);
    }
    return const Right(unit);
  }

  @override
  FutureEither<void> clearTokens() async {
    try {
      await _tokenStorage.clearTokens();
      return const Right(null);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.clearTokens'));
    }
  }
}
