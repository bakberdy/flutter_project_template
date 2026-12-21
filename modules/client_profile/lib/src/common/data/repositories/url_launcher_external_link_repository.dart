import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a link with the system, outside the app.
@Singleton(as: ExternalLinkRepository)
class UrlLauncherExternalLinkRepository implements ExternalLinkRepository {
  const UrlLauncherExternalLinkRepository();

  @override
  FutureEither<Unit> open(Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      return opened ? const Right(unit) : Left(_notOpened());
    } on Object {
      return Left(_notOpened());
    }
  }

  LinkNotOpenedFailure _notOpened() =>
      LinkNotOpenedFailure(source: '$runtimeType.open');
}
