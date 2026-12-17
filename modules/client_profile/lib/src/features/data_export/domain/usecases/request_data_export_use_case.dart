import 'dart:async';

import 'package:client_profile/src/features/data_export/domain/analytics/data_export_events.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Requests a copy of the personal data (BRQ-02 S6 step 1, R8, A10). Within
/// 24 h of the previous request the server answers with that export, which
/// is then shown instead of a new one. A failure is tracked once.
@lazySingleton
class RequestDataExportUseCase extends UseCase<DataExport, NoParams> {
  RequestDataExportUseCase(this._repository);

  final DataExportRepository _repository;

  @override
  FutureEither<DataExport> call(NoParams params) async {
    final result = await _repository.request();
    result.fold(
      (failure) => unawaited(
        Analytics.track(DataExportUseCaseEvent.failure('request', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
