import 'dart:async';

import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/features/app_update/domain/analytics/app_update_events.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update_check.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_repository.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// What is known before a check: the last one, and the version whose banner
/// the user dismissed in this run.
typedef LoadAppUpdateParams = ({
  AppUpdateCheck check,
  String? dismissedVersion,
});

/// The answer of a check: what is known after it, and what to show. `update`
/// is null when the server gave no answer: what is shown stays.
typedef AppUpdateAnswer = ({AppUpdateCheck check, AppUpdate? update});

/// Decides what to show about the app version.
///
/// The server's `update` is trusted. An answer is reused for [freshness]. An
/// optional update the user dismissed for this very `latest_version` reads as
/// [AppUpdate.none]; a newer version shows again. After a failure the
/// endpoint is not called again for [failureBackoff] (a missing module, no
/// connection or a rate limit is not retried on every resume), and the
/// failure is tracked once.
@lazySingleton
class LoadAppUpdateUseCase
    extends UseCase<AppUpdateAnswer, LoadAppUpdateParams> {
  const LoadAppUpdateUseCase(this._config, this._dismissal);

  /// How long an answer is reused.
  static const freshness = Duration(minutes: 5);

  /// How long a failure is answered without a new request.
  static const failureBackoff = Duration(minutes: 1);

  final AppConfigRepository _config;
  final AppUpdateDismissalRepository _dismissal;

  @override
  FutureEither<AppUpdateAnswer> call(LoadAppUpdateParams params) async {
    final (:check, :dismissedVersion) = params;
    if (_isWithin(freshness, check.fetchedAt)) {
      return Right((
        check: check,
        update: await _decide(check.gate, dismissedVersion),
      ));
    }
    if (_isWithin(failureBackoff, check.failedAt)) {
      return Right((check: check, update: null));
    }
    final result = await _config.versionGate();
    return result.fold<FutureEither<AppUpdateAnswer>>(
      (failure) async {
        unawaited(Analytics.track(LoadAppUpdateUseCaseEvent.failure(failure)));
        return Right((
          check: AppUpdateCheck(
            gate: check.gate,
            fetchedAt: check.fetchedAt,
            failedAt: clock.now(),
          ),
          update: null,
        ));
      },
      (gate) async => Right((
        check: AppUpdateCheck(gate: gate, fetchedAt: clock.now()),
        update: await _decide(gate, dismissedVersion),
      )),
    );
  }

  bool _isWithin(Duration limit, DateTime? time) {
    if (time == null) return false;
    final age = clock.now().difference(time);
    return !age.isNegative && age < limit;
  }

  Future<AppUpdate> _decide(AppVersionGate? gate, String? dismissed) async {
    if (gate == null) return const AppUpdate.none();
    switch (gate.kind) {
      case AppUpdateKind.none:
        return const AppUpdate.none();
      case AppUpdateKind.mandatory:
        return AppUpdate.mandatory(storeUrl: gate.storeUrl);
      case AppUpdateKind.optional:
        // An unreadable dismissal shows the banner again.
        final hidden =
            dismissed ?? (await _dismissal.read()).getOrElse(() => null);
        if (hidden == gate.latestVersion) return const AppUpdate.none();
        return AppUpdate.optional(
          latestVersion: gate.latestVersion,
          storeUrl: gate.storeUrl,
        );
    }
  }
}
