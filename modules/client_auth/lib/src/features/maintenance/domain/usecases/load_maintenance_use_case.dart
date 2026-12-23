import 'dart:async';

import 'package:client_auth/src/common/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/maintenance/domain/analytics/maintenance_events.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_status.dart';
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Parameters of [LoadMaintenanceUseCase]. The two closures are read after the
/// request: another check or a dismissal may end while it runs.
class LoadMaintenanceParams {
  const LoadMaintenanceParams({
    required this.knownWindow,
    required this.dismissedKey,
    this.force = false,
  });

  /// The window last read; null when none is known.
  final MaintenanceWindow? Function() knownWindow;

  /// The window dismissed in this run; null when none was.
  final String? Function() dismissedKey;

  /// Asks the server for a fresh answer ("Try again").
  final bool force;
}

/// Decides what to show about planned maintenance: the notice and the
/// window, never blocking, because a read that reached the server means it
/// is up again.
///
/// A failed read keeps the known window, so the banner and the "until" time
/// survive an outage. The banner is due from 24 h before the window until it
/// ends, and a window the user dismissed reads as none. A failed read is a
/// failure unless the known window has ended: then the maintenance is over
/// and the answer is none.
@lazySingleton
class LoadMaintenanceUseCase
    extends UseCase<MaintenanceStatus, LoadMaintenanceParams> {
  const LoadMaintenanceUseCase(this._repository, this._dismissal);

  final MaintenanceRepository _repository;
  final MaintenanceDismissalRepository _dismissal;

  @override
  FutureEither<MaintenanceStatus> call(LoadMaintenanceParams params) async {
    final result = await _repository.window(force: params.force);
    return result.fold<FutureEither<MaintenanceStatus>>(
      (failure) async {
        if (params.knownWindow()?.hasEnded(clock.now()) ?? false) {
          return const Right(MaintenanceStatus());
        }
        unawaited(
          Analytics.track(LoadMaintenanceUseCaseEvent.failure(failure)),
        );
        return Left(failure);
      },
      (window) async => Right(
        MaintenanceStatus(
          notice: await _decide(window, params.dismissedKey),
          window: window,
        ),
      ),
    );
  }

  Future<MaintenanceNotice> _decide(
    MaintenanceWindow? window,
    String? Function() dismissedKey,
  ) async {
    if (window == null || !window.isNoticeDue(clock.now())) {
      return const MaintenanceNotice.none();
    }
    // An unreadable dismissal shows the banner again.
    final dismissed =
        dismissedKey() ?? (await _dismissal.read()).getOrElse(() => null);
    if (dismissed == window.key) return const MaintenanceNotice.none();
    return MaintenanceNotice.banner(window);
  }
}
