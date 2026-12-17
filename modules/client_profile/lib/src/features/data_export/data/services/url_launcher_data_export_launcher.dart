import 'package:client_profile/src/features/data_export/domain/failures/export_link_not_opened_failure.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the signed download link in the system browser.
@Singleton(as: DataExportLauncher)
class UrlLauncherDataExportLauncher implements DataExportLauncher {
  const UrlLauncherDataExportLauncher();

  @override
  FutureEither<Unit> open(Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      return opened ? const Right(unit) : Left(_notOpened());
    } on Object {
      return Left(_notOpened());
    }
  }

  ExportLinkNotOpenedFailure _notOpened() =>
      ExportLinkNotOpenedFailure(source: '$runtimeType.open');
}
