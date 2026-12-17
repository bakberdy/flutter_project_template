import 'dart:async';

import 'package:client_auth/src/features/app_update/domain/analytics/maintenance_events.dart';
import 'package:client_auth/src/features/app_update/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/app_update/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/maintenance_repository.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Parameters of [LoadMaintenanceUseCase]: [force] skips the 5 minute cache
/// ("Try again").
class LoadMaintenanceParams {
  const LoadMaintenanceParams({this.force = false});

  final bool force;
}

/// Decides what to show about planned maintenance (BRQ-01 S9 step 5, R19).
///
/// The window is the one last read; a failed read keeps it, so the banner
/// and the "until" time survive an outage. The banner is due from 24 h
/// before the window until it ends, and a window the user dismissed reads
/// as none. A failed read is a failure unless the known window has ended:
/// then the maintenance is over and the answer is none.
@lazySingleton
class LoadMaintenanceUseCase
    extends UseCase<MaintenanceNotice, LoadMaintenanceParams> {
  LoadMaintenanceUseCase(this._repository, this._dismissal);

  final MaintenanceRepository _repository;
  final MaintenanceDismissalStore _dismissal;

  /// The window last read; null when none is known.
  MaintenanceWindow? get window => _window;
  MaintenanceWindow? _window;

  @override
  FutureEither<MaintenanceNotice> call(LoadMaintenanceParams params) async {
    final result = await _repository.window(force: params.force);
    return result.fold<FutureEither<MaintenanceNotice>>(
      (failure) async {
        final known = _window;
        if (known != null && known.hasEnded(clock.now())) {
          _window = null;
          return const Right(MaintenanceNotice.none());
        }
        unawaited(
          Analytics.track(LoadMaintenanceUseCaseEvent.failure(failure)),
        );
        return Left(failure);
      },
      (window) async {
        _window = window;
        return Right(await _decide(window));
      },
    );
  }

  Future<MaintenanceNotice> _decide(MaintenanceWindow? window) async {
    if (window == null || !window.isNoticeDue(clock.now())) {
      return const MaintenanceNotice.none();
    }
    // An unreadable dismissal shows the banner again.
    final dismissed = (await _dismissal.read()).getOrElse(() => null);
    if (dismissed == window.key) return const MaintenanceNotice.none();
    return MaintenanceNotice.banner(window);
  }
}
