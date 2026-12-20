import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/analytics/sessions_events.dart';
import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:client_profile/src/features/sessions/domain/entities/sessions_change.dart';
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class RevokeSessionParams extends Equatable {
  const RevokeSessionParams({required this.sessions, required this.sessionId});

  /// The sessions shown.
  final SessionList sessions;
  final String sessionId;

  @override
  List<Object?> get props => [sessions, sessionId];
}

/// Revokes one session of the user: that device is signed out. Returns the
/// sessions left and whether it was this device. A session that is already
/// gone counts as revoked. A failure is tracked once.
@lazySingleton
class RevokeSessionUseCase
    extends UseCase<SessionsChange, RevokeSessionParams> {
  RevokeSessionUseCase(this._repository);

  final SessionsRepository _repository;

  @override
  FutureEither<SessionsChange> call(RevokeSessionParams params) async {
    final result = await _repository.revoke(params.sessionId);
    final change = SessionsChange(
      sessions: params.sessions.without(params.sessionId),
      signedOutThisDevice: params.sessions.isCurrent(params.sessionId),
    );
    return result.fold<Either<Failure, SessionsChange>>(
      (failure) {
        // `SESSION_NOT_FOUND`: another device or the server ended it.
        if (failure.details?.errorCode == 'SESSION_NOT_FOUND') {
          return Right(change);
        }
        unawaited(
          Analytics.track(SessionsUseCaseEvent.failure('revoke', failure)),
        );
        return Left(failure);
      },
      (_) => Right(change),
    );
  }
}
