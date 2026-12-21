import 'package:client_auth/src/features/app_update/data/datasources/store_launcher_data_source.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_store_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the store page through the [StoreLauncherDataSource]; a URL nothing
/// could open and a platform error are the same failure.
@Singleton(as: AppStoreRepository)
class AppStoreRepositoryImpl implements AppStoreRepository {
  const AppStoreRepositoryImpl(this._launcher);

  final StoreLauncherDataSource _launcher;

  @override
  FutureEither<Unit> open(Uri url) async {
    try {
      final opened = await _launcher.launch(url);
      return opened ? const Right(unit) : Left(_unavailable());
    } on Object {
      return Left(_unavailable());
    }
  }

  AppStoreUnavailableFailure _unavailable() =>
      AppStoreUnavailableFailure(source: '$runtimeType.open');
}
