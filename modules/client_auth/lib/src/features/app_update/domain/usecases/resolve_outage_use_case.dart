import 'package:client_auth/src/features/app_update/domain/usecases/load_maintenance_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Decides whether the service being unavailable is the announced
/// maintenance (BRQ-01 S9 step 5, R19): true only while a known window is
/// active. An outage without a window is not called maintenance.
@lazySingleton
class ResolveOutageUseCase extends UseCase<bool, NoParams> {
  ResolveOutageUseCase(this._load);

  final LoadMaintenanceUseCase _load;

  @override
  FutureEither<bool> call(NoParams params) async =>
      Right(_load.window?.isActive(clock.now()) ?? false);
}
