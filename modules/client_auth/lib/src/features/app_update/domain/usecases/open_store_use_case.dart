import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Opens the store page at the `store_url` [String?] of the version gate
/// (BRQ-01 S9.3). A missing or unusable URL, or a launch that fails, is an
/// [AppStoreUnavailableFailure] (A24). The URL comes from the server, so only
/// `https` with a host is launched, plus the store scheme of the platform:
/// `itms-apps` on iOS, `market` on Android.
@lazySingleton
class OpenStoreUseCase extends UseCase<Unit, String?> {
  OpenStoreUseCase(this._opener);

  final StoreOpener _opener;

  @override
  FutureEither<Unit> call(String? params) async {
    final failure = Left<Failure, Unit>(
      AppStoreUnavailableFailure(source: '$runtimeType'),
    );
    final url = params == null ? null : Uri.tryParse(params.trim());
    if (url == null || !_allowed(url)) return failure;
    return _opener.open(url);
  }

  static bool _allowed(Uri url) {
    if (url.host.isEmpty) return false;
    return switch (url.scheme.toLowerCase()) {
      'https' => true,
      'itms-apps' => defaultTargetPlatform == TargetPlatform.iOS,
      'market' => defaultTargetPlatform == TargetPlatform.android,
      _ => false,
    };
  }
}
