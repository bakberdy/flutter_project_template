import 'dart:async';

import 'package:client_profile/src/features/data_export/domain/analytics/data_export_events.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Requests a copy of the personal data and remembers it on the device. While
/// the previous request is cooling down the server answers with that export,
/// which is then shown instead of a new one. An export that arrives after its
/// user signed out is not remembered. A failure is tracked once.
@lazySingleton
class RequestDataExportUseCase extends UseCase<DataExport, NoParams> {
  RequestDataExportUseCase(this._repository, this._users);

  final DataExportRepository _repository;
  final UserRepository _users;

  @override
  FutureEither<DataExport> call(NoParams params) async {
    final userId = await _savedUserId();
    final requested = await _repository.request();
    final result = await requested.fold<FutureEither<DataExport>>(
      (failure) => Future.value(Left(failure)),
      (export) => _remember(export, userId),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(DataExportUseCaseEvent.failure('request', failure)),
      ),
      (_) {},
    );
    return result;
  }

  /// Remembers [export] while [userId], who asked for it, is signed in.
  FutureEither<DataExport> _remember(DataExport export, String? userId) async {
    if (userId == null || await _savedUserId() != userId) return Right(export);
    final remembered = await _repository.remember(export.id);
    return remembered.map((_) => export);
  }

  /// The user saved on the device; a log-out removes them.
  Future<String?> _savedUserId() async =>
      (await _users.savedUser()).getOrElse(() => null)?.id;
}
