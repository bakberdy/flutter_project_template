import 'package:client_profile/src/common/domain/data_export_downloader.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the file of the data export of a request (BRQ-02 S8 step 4, S6 step
/// 3). Returns true when the request changed, so it is read again: an export
/// that is not ready or expired meanwhile comes back as the server's code. A
/// download that opened changes nothing (false); any other failure stays a
/// failure.
@lazySingleton
class DownloadRequestExportUseCase extends UseCase<bool, String> {
  DownloadRequestExportUseCase(this._downloader);

  final DataExportDownloader _downloader;

  static const _changedCodes = {'DATA_EXPORT_EXPIRED', 'DATA_EXPORT_NOT_READY'};

  @override
  FutureEither<bool> call(String params) async =>
      (await _downloader.download(params)).fold(
        (failure) => _changedCodes.contains(failure.details?.errorCode)
            ? const Right(true)
            : Left(failure),
        (_) => const Right(false),
      );
}
