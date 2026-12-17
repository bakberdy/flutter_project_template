import 'package:client_auth/src/features/app_update/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/maintenance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Remembers that the user dismissed the banner of this window; it stays
/// hidden for that window (BRQ-01 S9 step 5, Story 101.9, D3).
@lazySingleton
class DismissMaintenanceBannerUseCase extends UseCase<Unit, MaintenanceWindow> {
  DismissMaintenanceBannerUseCase(this._store);

  final MaintenanceDismissalStore _store;

  @override
  FutureEither<Unit> call(MaintenanceWindow params) => _store.write(params.key);
}
