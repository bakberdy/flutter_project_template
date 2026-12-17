import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the store page in the store app or the browser (Story 101.8, D5).
/// `launchUrl` alone answers whether anything could open the URL, so no
/// separate `canLaunchUrl` query (which needs per-platform declarations)
/// is made.
@Singleton(as: StoreOpener)
class UrlLauncherStoreOpener implements StoreOpener {
  @override
  FutureEither<Unit> open(Uri url) async {
    try {
      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      return opened ? const Right(unit) : Left(_unavailable());
    } on Object {
      return Left(_unavailable());
    }
  }

  AppStoreUnavailableFailure _unavailable() =>
      AppStoreUnavailableFailure(source: '$runtimeType.open');
}
