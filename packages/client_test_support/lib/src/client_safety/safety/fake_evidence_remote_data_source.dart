// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_safety/src/common/evidence/data/api/evidence_media_api.dart';
import 'package:client_safety/src/common/evidence/data/datasources/evidence_remote_data_source.dart';
import 'package:client_test_support/src/client_safety/safety/fake_safety_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The three steps of an evidence upload (BRQ-11 S1 step 2: media purpose
/// `report_evidence`, at most 5 MB each, JPEG, PNG or HEIC): reserve, the
/// presigned PUT of the bytes, complete. A file over 5 MB is refused at the
/// reservation (413 `MEDIA_TOO_LARGE`).
class FakeEvidenceRemoteDataSource implements EvidenceRemoteDataSource {
  FakeEvidenceRemoteDataSource(this._server, this._session);

  final FakeSafetyServer _server;
  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const createUploadOp = 'evidence.create_upload';
  static const putBytesOp = 'evidence.put_bytes';
  static const completeUploadOp = 'evidence.complete_upload';

  static const maxBytes = 5 * 1024 * 1024;

  int _counter = 0;

  @override
  Future<MediaUploadResponse> createUpload({
    required String contentType,
    required int sizeBytes,
  }) async {
    await FakeCallControl.instance.enter(createUploadOp);
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/media',
        method: 'POST',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (sizeBytes > maxBytes) {
      throw fakeClientApiError(
        path: '/v1/media',
        method: 'POST',
        statusCode: 413,
        errorCode: 'MEDIA_TOO_LARGE',
      );
    }
    final id = 'media-${++_counter}';
    _server.mediaIds.add(id);
    return MediaUploadResponse(
      mediaId: id,
      uploadUrl: 'https://storage.invalid/$id',
      uploadMethod: MediaUploadResponseUploadMethod.put,
      uploadHeaders: {'Content-Type': contentType},
      uploadExpiresAt: _server.now.add(const Duration(minutes: 15)),
    );
  }

  @override
  Future<void> putBytes({
    required String url,
    required Map<String, String> headers,
    required List<int> bytes,
  }) async {
    await FakeCallControl.instance.enter(putBytesOp);
  }

  @override
  Future<void> completeUpload(String mediaId) async {
    await FakeCallControl.instance.enter(completeUploadOp);
  }
}
