import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/analytics/sessions_events.dart';
import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:client_profile/src/features/sessions/domain/entities/sessions_change.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/get_sessions_use_case.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Sign out all other devices": revokes every session that is
/// not this device, one after another; the contract has no bulk operation.
/// The current session is never revoked here, so the user stays signed in.
/// The first failure stops the run and comes back with the sessions; those
/// revoked before it stay revoked, so the list is read again (a read that
/// fails keeps the list shown).
@lazySingleton
class RevokeOtherSessionsUseCase extends UseCase<SessionsChange, SessionList> {
  RevokeOtherSessionsUseCase(this._revoke, this._get);

  final RevokeSessionUseCase _revoke;
  final GetSessionsUseCase _get;

  @override
  FutureEither<SessionsChange> call(SessionList params) async {
    for (final session in params.others) {
      final result = await _revoke(
        RevokeSessionParams(sessions: params, sessionId: session.id),
      );
      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      if (failure != null) {
        unawaited(
          Analytics.track(
            SessionsUseCaseEvent.failure('revoke_others', failure),
          ),
        );
        final again = await _get(const NoParams());
        return Right(
          SessionsChange(
            sessions: again.getOrElse(() => params),
            failure: failure,
          ),
        );
      }
    }
    return Right(SessionsChange(sessions: SessionList(params.current)));
  }
}
