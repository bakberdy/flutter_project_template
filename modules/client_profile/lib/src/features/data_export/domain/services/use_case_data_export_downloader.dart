import 'package:client_profile/src/common/domain/data_export_downloader.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the file of a ready export for the other features of this module:
/// the same download as the export screen, tracked the same way.
@LazySingleton(as: DataExportDownloader)
class UseCaseDataExportDownloader implements DataExportDownloader {
  UseCaseDataExportDownloader(this._open);

  final OpenDataExportUseCase _open;

  @override
  FutureEither<Unit> download(String exportId) => _open(exportId);
}
