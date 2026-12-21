import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_store_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the store page of the [AppUpdate] shown; with no update there is
/// nothing to open. A missing or unusable URL, or a launch that fails, is an
/// [AppStoreUnavailableFailure]. The URL comes from the server, so only
/// `https` with a host is launched, plus the store scheme of the platform:
/// `itms-apps` on iOS, `market` on Android.
@lazySingleton
class OpenStoreUseCase extends UseCase<Unit, AppUpdate> {
  OpenStoreUseCase(this._store);

  final AppStoreRepository _store;

  @override
  FutureEither<Unit> call(AppUpdate params) async {
    final storeUrl = switch (params) {
      AppUpdateNone() => null,
      AppUpdateOptional(:final storeUrl) => storeUrl,
      AppUpdateMandatory(:final storeUrl) => storeUrl,
    };
    if (params is AppUpdateNone) return const Right(unit);
    final failure = Left<Failure, Unit>(
      AppStoreUnavailableFailure(source: '$runtimeType'),
    );
    final url = storeUrl == null ? null : Uri.tryParse(storeUrl.trim());
    if (url == null || !_allowed(url)) return failure;
    return _store.open(url);
  }

  static bool _allowed(Uri url) {
    if (url.host.isEmpty) return false;
    return switch (url.scheme.toLowerCase()) {
      'https' => true,
      'itms-apps' => ClientPlatform.name == 'ios',
      'market' => ClientPlatform.name == 'android',
      _ => false,
    };
  }
}
