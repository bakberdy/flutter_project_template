// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/data_export/data/api/exports.dart';
import 'package:client_profile/src/features/data_export/data/datasources/data_export_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/account/fake_account_access.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `users_request_data_export`, `users_get_data_export` and
/// `users_get_data_export_download` (BRQ-02 S6, R8, A10, A12, Story 102.8).
///
/// Plays the server's rules: one request per 24 h (within it the request
/// answers with the existing export, A10); a download of an export that is
/// not ready is `DATA_EXPORT_NOT_READY` 409, of an expired one
/// `DATA_EXPORT_EXPIRED` 410; an unknown id is `DATA_EXPORT_NOT_FOUND` 404.
class FakeDataExportRemoteDataSource implements DataExportRemoteDataSource {
  FakeDataExportRemoteDataSource(this._session);

  final ClientViewerSession _session;

  static const requestOp = 'data_export.request';
  static const getOp = 'data_export.get';
  static const downloadOp = 'data_export.download';

  /// The id a new export gets.
  static const exportId = 'export-1';

  UserDataExportStatus? _status;
  DateTime _requestedAt = DateTime.utc(2026);
  DateTime? _readyAt;
  DateTime? _linkExpiresAt;
  DateTime? _nextRequestAt;

  /// The link a download answers with.
  String downloadUrl = 'https://files.example.com/export-1.json?sig=abc';

  /// Whether an export exists on the server.
  bool get hasExport => _status != null;

  /// Puts an export on the server in [status], requested [requestedAgo] ago.
  /// A ready export has a link valid for 7 days after [readyAgo]. The 24 h
  /// rule counts from the request; [nextRequestIn] overrides the moment a new
  /// request is possible again (an expired export can still be inside the
  /// window the server holds).
  void seed(
    UserDataExportStatus status, {
    Duration requestedAgo = const Duration(hours: 2),
    Duration readyAgo = const Duration(hours: 1),
    Duration? nextRequestIn,
  }) {
    final now = _session.now();
    _status = status;
    _requestedAt = now.subtract(requestedAgo);
    _readyAt = status == UserDataExportStatus.preparing
        ? null
        : now.subtract(readyAgo);
    _linkExpiresAt = _readyAt?.add(const Duration(days: 7));
    _nextRequestAt = nextRequestIn == null
        ? _requestedAt.add(const Duration(hours: 24))
        : now.add(nextRequestIn);
  }

  /// The link ran out on the server: the export is expired from now on (the
  /// screen may still show it as ready until it reloads).
  void expire() => _status = UserDataExportStatus.expired;

  /// Removes the export, as if none was ever requested.
  void clear() => _status = null;

  /// The export turns ready now (the server finished preparing it).
  void finish() {
    final now = _session.now();
    _status = UserDataExportStatus.ready;
    _readyAt = now;
    _linkExpiresAt = now.add(const Duration(days: 7));
  }

  UserDataExportResponse _body(UserDataExportStatus status) =>
      UserDataExportResponse(
        exportId: exportId,
        status: status,
        requestedAt: _requestedAt,
        dueOn: _requestedAt
            .add(const Duration(days: 21))
            .toIso8601String()
            .substring(0, 10),
        readyAt: _readyAt,
        linkExpiresAt: _linkExpiresAt,
        nextRequestAvailableAt:
            _nextRequestAt ?? _requestedAt.add(const Duration(hours: 24)),
      );

  @override
  Future<UserDataExportResponse> request() async {
    await FakeCallControl.instance.enter(requestOp);
    requireAccountSession(
      _session,
      path: '/v1/users/me/data-exports',
      method: 'POST',
    );
    final now = _session.now();
    final within24h =
        _status != null &&
        now.isBefore(
          _nextRequestAt ?? _requestedAt.add(const Duration(hours: 24)),
        );
    if (!within24h) {
      _status = UserDataExportStatus.preparing;
      _requestedAt = now;
      _readyAt = null;
      _linkExpiresAt = null;
      _nextRequestAt = now.add(const Duration(hours: 24));
    }
    return _body(_status ?? UserDataExportStatus.preparing);
  }

  @override
  Future<UserDataExportResponse> get(String exportId) async {
    await FakeCallControl.instance.enter(getOp);
    requireAccountSession(
      _session,
      path: '/v1/users/me/data-exports/$exportId',
    );
    if (_status == null ||
        exportId != FakeDataExportRemoteDataSource.exportId) {
      throw fakeClientApiError(
        path: '/v1/users/me/data-exports/$exportId',
        statusCode: 404,
        errorCode: 'DATA_EXPORT_NOT_FOUND',
      );
    }
    return _body(_status ?? UserDataExportStatus.preparing);
  }

  @override
  Future<UserDataExportDownloadResponse> download(String exportId) async {
    await FakeCallControl.instance.enter(downloadOp);
    final path = '/v1/users/me/data-exports/$exportId/download';
    requireAccountSession(_session, path: path);
    if (_status == null ||
        exportId != FakeDataExportRemoteDataSource.exportId) {
      throw fakeClientApiError(
        path: path,
        statusCode: 404,
        errorCode: 'DATA_EXPORT_NOT_FOUND',
      );
    }
    if (_status == UserDataExportStatus.preparing) {
      throw fakeClientApiError(
        path: path,
        statusCode: 409,
        errorCode: 'DATA_EXPORT_NOT_READY',
      );
    }
    if (_status == UserDataExportStatus.expired) {
      throw fakeClientApiError(
        path: path,
        statusCode: 410,
        errorCode: 'DATA_EXPORT_EXPIRED',
      );
    }
    return UserDataExportDownloadResponse(
      url: downloadUrl,
      urlExpiresAt: _session.now().add(const Duration(minutes: 5)),
      sizeBytes: 482113,
    );
  }
}
