import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Remembers that the user dismissed the banner of this window; it stays
/// hidden for that window.
@lazySingleton
class DismissMaintenanceBannerUseCase extends UseCase<Unit, MaintenanceWindow> {
  DismissMaintenanceBannerUseCase(this._store);

  final MaintenanceDismissalStore _store;

  @override
  FutureEither<Unit> call(MaintenanceWindow params) => _store.write(params.key);
}
