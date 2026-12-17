import 'dart:async';

import 'package:client_profile/src/features/data_export/domain/analytics/data_export_events.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Downloads a ready export (BRQ-02 S6 step 3, A12): asks for a fresh signed
/// link (valid 5 minutes, so the file is never reachable by a long-lived
/// link) and opens it. A failure is tracked once; an export that is not
/// ready or expired comes back as the server's error code.
@lazySingleton
class OpenDataExportUseCase extends UseCase<Unit, String> {
  OpenDataExportUseCase(this._repository, this._launcher);

  final DataExportRepository _repository;
  final DataExportLauncher _launcher;

  @override
  FutureEither<Unit> call(String params) async {
    final link = await _repository.downloadLink(params);
    final opened = await link.fold<FutureEither<Unit>>(
      (failure) => Future.value(Left(failure)),
      _launcher.open,
    );
    return opened.fold(_failed, Right.new);
  }

  Either<Failure, Unit> _failed(Failure failure) {
    unawaited(Analytics.track(DataExportUseCaseEvent.failure('open', failure)));
    return Left(failure);
  }
}
