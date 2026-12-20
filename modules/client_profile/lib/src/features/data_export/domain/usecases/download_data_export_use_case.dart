import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export_download.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Download" on the [DataExport] shown. Only a ready export opens. When the
/// link has expired or the export is not ready after all, the export is read
/// again, so the screen shows where it is now; a read that fails keeps the
/// one shown.
@lazySingleton
class DownloadDataExportUseCase
    extends UseCase<DataExportDownload, DataExport> {
  DownloadDataExportUseCase(this._open, this._load);

  final OpenDataExportUseCase _open;
  final LoadDataExportUseCase _load;

  static const _staleCodes = {'DATA_EXPORT_EXPIRED', 'DATA_EXPORT_NOT_READY'};

  @override
  FutureEither<DataExportDownload> call(DataExport params) async {
    if (params.status != DataExportStatus.ready) {
      return Right(DataExportDownload(export: params));
    }
    final opened = await _open(params.id);
    return opened.fold((failure) async {
      if (!_staleCodes.contains(failure.details?.errorCode)) {
        return Right(DataExportDownload(export: params, failure: failure));
      }
      final reloaded = await _load(const NoParams());
      return Right(
        DataExportDownload(
          export: reloaded.getOrElse(() => params),
          failure: failure,
        ),
      );
    }, (_) => Future.value(Right(DataExportDownload(export: params))));
  }
}
