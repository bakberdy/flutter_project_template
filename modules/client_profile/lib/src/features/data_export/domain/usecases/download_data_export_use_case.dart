import 'dart:async';

import 'package:client_profile/src/common/domain/repositories/external_link_repository.dart';
import 'package:client_profile/src/features/data_export/domain/analytics/data_export_events.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export_download.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Download" on the [DataExport] shown. Only a ready export opens, with a
/// fresh link (short-lived, so the file is never reachable by a long-lived
/// one). The link comes from the server, so only `https` with a host is
/// opened; any other is an [InvalidResponseFailure]. When the link has expired
/// or the export is not ready after all, the export is read again, so the
/// screen shows where it is now; a read that fails keeps the one shown. A
/// failure is tracked once.
@lazySingleton
class DownloadDataExportUseCase
    extends UseCase<DataExportDownload, DataExport> {
  DownloadDataExportUseCase(this._repository, this._launcher);

  final DataExportRepository _repository;
  final ExternalLinkRepository _launcher;

  static const _staleCodes = {'DATA_EXPORT_EXPIRED', 'DATA_EXPORT_NOT_READY'};

  @override
  FutureEither<DataExportDownload> call(DataExport params) async {
    if (params.status != DataExportStatus.ready) {
      return Right(DataExportDownload(export: params));
    }
    final link = await _repository.downloadLink(params.id);
    final opened = await link.fold<FutureEither<Unit>>(
      (failure) => Future.value(Left(failure)),
      (url) async => _allowed(url)
          ? _launcher.open(url)
          : Left(InvalidResponseFailure(source: '$runtimeType')),
    );
    return opened.fold((failure) async {
      unawaited(
        Analytics.track(DataExportUseCaseEvent.failure('open', failure)),
      );
      if (!_staleCodes.contains(failure.details?.errorCode)) {
        return Right(DataExportDownload(export: params, failure: failure));
      }
      final reloaded = await _repository.current();
      reloaded.fold(
        (failure) => unawaited(
          Analytics.track(DataExportUseCaseEvent.failure('load', failure)),
        ),
        (_) {},
      );
      return Right(
        DataExportDownload(
          export: reloaded.toOption().toNullable() ?? params,
          failure: failure,
        ),
      );
    }, (_) => Future.value(Right(DataExportDownload(export: params))));
  }

  static bool _allowed(Uri url) => url.scheme == 'https' && url.host.isNotEmpty;
}
