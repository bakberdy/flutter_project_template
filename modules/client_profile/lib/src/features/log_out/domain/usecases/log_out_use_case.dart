import 'dart:async';

import 'package:client_profile/src/common/domain/repositories/profile_photo_cache_repository.dart';
import 'package:client_profile/src/features/log_out/domain/analytics/log_out_events.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// How long `beforeSignOut` of [LogOutParams] may take before the sign-out
/// goes on.
const beforeSignOutTimeout = Duration(seconds: 5);

/// `beforeSignOut` is the work other modules run while the session is still
/// valid, just before this device signs out (for example removing the
/// device's push token). It is best effort: one slower than
/// [beforeSignOutTimeout] never blocks the sign-out.
typedef LogOutParams = ({Future<void> Function()? beforeSignOut});

/// Signs out on this device and forgets the signed-in user and the profile
/// photos it holds. The local tokens are cleared whatever the request answers,
/// so the outcome is always a signed-out guest; a remote failure is only
/// tracked, never returned. The `beforeSignOut` callback of the caller runs
/// first, while the session is still valid.
@lazySingleton
class LogOutUseCase extends UseCase<void, LogOutParams> {
  LogOutUseCase(this._repository, this._photos);
  final UserRepository _repository;
  final ProfilePhotoCacheRepository _photos;

  @override
  FutureEither<void> call(LogOutParams params) async {
    await params.beforeSignOut?.call().timeout(
      beforeSignOutTimeout,
      onTimeout: () {},
    );
    final result = await _repository.logOut();
    // Not waited for: the caller shows the guest once this returns, and photos
    // that cannot be deleted, or take long to, must not hold that up.
    unawaited(_photos.clear());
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
