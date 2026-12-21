import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_status.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/load_maintenance_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Decides whether the service being unavailable is the announced
/// maintenance, and returns the [MaintenanceStatus] to show from the one
/// shown: blocking only while a known window is active. An outage without
/// a window is not called maintenance, and a state that already blocks stays.
@lazySingleton
class ResolveOutageUseCase
    extends UseCase<MaintenanceStatus, MaintenanceStatus> {
  ResolveOutageUseCase(this._load);

  final LoadMaintenanceUseCase _load;

  @override
  FutureEither<MaintenanceStatus> call(MaintenanceStatus params) async {
    final window = _load.window;
    if (params.blocking || !(window?.isActive(clock.now()) ?? false)) {
      return Right(params);
    }
    return Right(
      MaintenanceStatus(notice: params.notice, blocking: true, window: window),
    );
  }
}
