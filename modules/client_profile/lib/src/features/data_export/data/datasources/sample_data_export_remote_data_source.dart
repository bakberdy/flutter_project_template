import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/common/data/sample/sample_errors.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_profile/src/features/data_export/data/models/data_export_record.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Plays an export whose state follows the time since the request:
/// preparing for [prepareFor], ready for [availableFor], then expired; a new
/// request is accepted [cooldown] after the last one. The durations are short
/// so the states can be seen; change them to see others.
@Singleton(as: DataExportRemoteDataSource)
class SampleDataExportRemoteDataSource
    implements DataExportRemoteDataSource, SampleDataSource {
  SampleDataExportRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleBehavior] name.
  static const requestOp = 'data_export.request';
  static const getOp = 'data_export.get';
  static const downloadOp = 'data_export.download';

  final SampleAccountState _account;
  final SampleBehavior _behavior;

  /// How long a request takes to become a file.
  Duration prepareFor = const Duration(seconds: 10);

  /// How long the file can be downloaded.
  Duration availableFor = const Duration(minutes: 10);

  /// How long after a request a new one is accepted.
  Duration cooldown = const Duration(minutes: 1);

  int _counter = 0;

  @override
  Future<DataExportRecord> request() async {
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
  Future<DataExportRecord> get(String exportId) async {
    await _behavior.enter(getOp);
    return _record(_known(exportId));
  }

  @override
  Future<Uri> downloadLink(String exportId) async {
    await _behavior.enter(downloadOp);
    final record = _record(_known(exportId));
    switch (record.status) {
      case DataExportStatus.preparing:
        throw sampleServerError(
          statusCode: 409,
          errorCode: 'DATA_EXPORT_NOT_READY',
        );
      case DataExportStatus.expired:
        throw sampleServerError(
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
      throw sampleServerError(
        statusCode: 404,
        errorCode: 'DATA_EXPORT_NOT_FOUND',
      );
    }
    return current;
  }

  DataExportRecord _record(SampleExportRequest request) {
    final now = clock.now();
    final readyAt = request.requestedAt.add(prepareFor);
    final expiresAt = readyAt.add(availableFor);
    final status = now.isBefore(readyAt)
        ? DataExportStatus.preparing
        : now.isBefore(expiresAt)
        ? DataExportStatus.ready
        : DataExportStatus.expired;
    return DataExportRecord(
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
