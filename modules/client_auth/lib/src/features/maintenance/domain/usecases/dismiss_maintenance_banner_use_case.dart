import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Dismisses the [MaintenanceNotice] shown and returns the notice left.
/// Only a banner can be dismissed: its window is remembered, so it stays
/// hidden for that window, and it goes even when that cannot be stored.
@lazySingleton
class DismissMaintenanceBannerUseCase
    extends UseCase<MaintenanceNotice, MaintenanceNotice> {
  DismissMaintenanceBannerUseCase(this._store);

  final MaintenanceDismissalRepository _store;

  @override
  FutureEither<MaintenanceNotice> call(MaintenanceNotice params) async {
    if (params case MaintenanceNoticeBanner(:final window)) {
      await _store.write(window.key);
      return const Right(MaintenanceNotice.none());
    }
    return Right(params);
  }
}
