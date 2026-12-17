import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Remembers that the user dismissed the update banner of the `latest_version`
/// [String]; it shows again only for a different version (BRQ-01 A23).
@lazySingleton
class DismissAppUpdateUseCase extends UseCase<Unit, String> {
  DismissAppUpdateUseCase(this._store);

  final AppUpdateDismissalStore _store;

  @override
  FutureEither<Unit> call(String params) => _store.write(params);
}
