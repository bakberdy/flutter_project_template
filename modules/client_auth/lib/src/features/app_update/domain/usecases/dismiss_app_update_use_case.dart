import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The notice left after a dismissal, and the version to hide for the rest of
/// this run (null when nothing was dismissed).
typedef DismissedAppUpdate = ({AppUpdate update, String? version});

/// Dismisses the [AppUpdate] shown and returns the notice left. Only the
/// optional banner can be dismissed: its version is remembered, so it shows
/// again only for a different one, and it goes even when that cannot be
/// stored (it then shows again next time). Any other notice stays.
@lazySingleton
class DismissAppUpdateUseCase extends UseCase<DismissedAppUpdate, AppUpdate> {
  const DismissAppUpdateUseCase(this._store);

  final AppUpdateDismissalRepository _store;

  @override
  FutureEither<DismissedAppUpdate> call(AppUpdate params) async {
    if (params case AppUpdateOptional(:final latestVersion)) {
      await _store.write(latestVersion);
      return Right((update: const AppUpdate.none(), version: latestVersion));
    }
    return Right((update: params, version: null));
  }
}
