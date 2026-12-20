import 'dart:async';

import 'package:client_profile/src/common/domain/repositories/user_profile_repository.dart';
import 'package:client_profile/src/features/current_user/domain/current_user_domain.dart';
import 'package:client_profile/src/features/log_out/domain/analytics/log_out_events.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Signs out on this device and forgets the signed-in user. The
/// local tokens are cleared whatever the request answers, so the outcome is
/// always a signed-out guest; a remote failure is only tracked, never
/// returned. The [SignOutHooks] of other modules run first,
/// while the session is still valid.
@lazySingleton
class LogOutUseCase extends UseCase<void, NoParams> {
  LogOutUseCase(
    this._repository,
    this._restrictionHolder,
    this._hooks,
    this._clearCurrentUser,
  );
  final UserProfileRepository _repository;
  final AccountRestrictionHolder _restrictionHolder;
  final SignOutHooks _hooks;
  final ClearCurrentUserUseCase _clearCurrentUser;

  @override
  FutureEither<void> call(NoParams params) async {
    await _hooks.run();
    final result = await _repository.logOut();
    _restrictionHolder.clear();
    _clearCurrentUser();
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            LogOutUseCaseEvent.failure(
              properties: {
                if (failure case BackendFailure(:final message))
                  AnalyticsPropertyKeys.failureMessage: message,
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return const Right(null);
      },
      (_) {
        unawaited(Analytics.track(LogOutUseCaseEvent.success()));
        return result;
      },
    );
  }
}
