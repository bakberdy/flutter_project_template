// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/data/models/data_export_model/data_export_model.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:clock/clock.dart';

/// Plays an export whose state follows the time since the request:
/// preparing for [prepareFor], ready for [availableFor], then expired; a new
/// request is accepted [cooldown] after the last one. The durations are short
/// so the states can be seen; change them to see others.
class SampleDataExportRemoteDataSource implements DataExportRemoteDataSource {
  SampleDataExportRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleCalls] name.
  static const requestOp = 'data_export.request';
  static const getOp = 'data_export.get';
  static const downloadOp = 'data_export.download';

  final SampleAccountState _account;
  final SampleCalls _behavior;

  /// How long a request takes to become a file.
  Duration prepareFor = const Duration(seconds: 10);

  /// How long the file can be downloaded.
  Duration availableFor = const Duration(minutes: 10);

  /// How long after a request a new one is accepted.
  Duration cooldown = const Duration(minutes: 1);

  int _counter = 0;

  @override
  Future<DataExportModel> request() async {
    await _behavior.enter(requestOp);
    final current = _account.exportRequest;
    if (current != null) {
      final record = _record(current);
      if (record.status != DataExportStatus.expired ||
          clock.now().isBefore(record.nextRequestAvailableAt)) {
        return record;
      }
    }
    final created = SampleExportRequest(
      id: 'export-${++_counter}',
      requestedAt: clock.now(),
    );
    _account.exportRequest = created;
    return _record(created);
  }

  @override
  Future<DataExportModel> get(String exportId) async {
    await _behavior.enter(getOp);
    return _record(_known(exportId));
  }

  @override
  Future<Uri> downloadLink(String exportId) async {
    await _behavior.enter(downloadOp);
    final record = _record(_known(exportId));
    switch (record.status) {
      case DataExportStatus.preparing:
        throw SampleCalls.backendError(
          statusCode: 409,
          errorCode: 'DATA_EXPORT_NOT_READY',
        );
      case DataExportStatus.expired:
        throw SampleCalls.backendError(
          statusCode: 410,
          errorCode: 'DATA_EXPORT_EXPIRED',
        );
      case DataExportStatus.ready:
        return Uri.parse('https://example.com/data-exports/$exportId.zip');
    }
  }

  SampleExportRequest _known(String exportId) {
    final current = _account.exportRequest;
    if (current == null || current.id != exportId) {
      throw SampleCalls.backendError(
        statusCode: 404,
        errorCode: 'DATA_EXPORT_NOT_FOUND',
      );
    }
    return current;
  }

  DataExportModel _record(SampleExportRequest request) {
    final now = clock.now();
    final readyAt = request.requestedAt.add(prepareFor);
    final expiresAt = readyAt.add(availableFor);
    final status = now.isBefore(readyAt)
        ? DataExportStatus.preparing
        : now.isBefore(expiresAt)
        ? DataExportStatus.ready
        : DataExportStatus.expired;
    return DataExportModel(
      id: request.id,
      status: status,
      requestedAt: request.requestedAt,
      dueOn: readyAt,
      nextRequestAvailableAt: request.requestedAt.add(cooldown),
      readyAt: status == DataExportStatus.preparing ? null : readyAt,
      linkExpiresAt: status == DataExportStatus.preparing ? null : expiresAt,
    );
  }
}
