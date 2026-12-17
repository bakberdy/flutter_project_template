import 'dart:async';

import 'package:client_profile/src/features/data_export/domain/analytics/data_export_events.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the last data export of this device (BRQ-02 S6 step 2); null when
/// none was requested. A failure is tracked once.
@lazySingleton
class LoadDataExportUseCase extends UseCase<DataExport?, NoParams> {
  LoadDataExportUseCase(this._repository);

  final DataExportRepository _repository;

  @override
  FutureEither<DataExport?> call(NoParams params) async {
    final result = await _repository.current();
    result.fold(
      (failure) => unawaited(
        Analytics.track(DataExportUseCaseEvent.failure('load', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
