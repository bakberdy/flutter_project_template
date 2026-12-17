import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/analytics/sessions_events.dart';
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Revokes one session of the user (BRQ-01 A19): that device is signed out.
/// A session that is already gone counts as revoked. A failure is tracked
/// once.
@lazySingleton
class RevokeSessionUseCase extends UseCase<Unit, String> {
  RevokeSessionUseCase(this._repository);

  final SessionsRepository _repository;

  @override
  FutureEither<Unit> call(String params) async {
    final result = await _repository.revoke(params);
    return result.fold<Either<Failure, Unit>>(
      (failure) {
        // `SESSION_NOT_FOUND`: another device or the server ended it.
        if (failure.details?.errorCode == 'SESSION_NOT_FOUND') {
          return const Right(unit);
        }
        unawaited(
          Analytics.track(SessionsUseCaseEvent.failure('revoke', failure)),
        );
        return Left(failure);
      },
      Right.new,
    );
  }
}
