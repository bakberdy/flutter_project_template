import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/analytics/sessions_events.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Sign out all other devices" (BRQ-01 A19): revokes every session that is
/// not this device, one after another; the contract has no bulk operation.
/// The current session is never revoked here, so the user stays signed in.
/// The first failure stops the run and is returned; the sessions revoked
/// before it stay revoked, so the list is read again.
@lazySingleton
class RevokeOtherSessionsUseCase extends UseCase<Unit, List<DeviceSession>> {
  RevokeOtherSessionsUseCase(this._revoke);

  final RevokeSessionUseCase _revoke;

  @override
  FutureEither<Unit> call(List<DeviceSession> params) async {
    for (final session in params) {
      if (session.isCurrent) continue;
      final result = await _revoke(session.id);
      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      if (failure != null) {
        unawaited(
          Analytics.track(
            SessionsUseCaseEvent.failure('revoke_others', failure),
          ),
        );
        return Left(failure);
      }
    }
    return const Right(unit);
  }
}
