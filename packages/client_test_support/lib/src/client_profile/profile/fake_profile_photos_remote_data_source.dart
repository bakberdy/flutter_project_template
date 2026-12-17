// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/profile_photos/data/api/profile_photos_api.dart';
import 'package:client_profile/src/features/profile_photos/data/datasources/profile_photos_remote_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The photo flow of the own profile (BRQ-02 S9): reserve a media object,
/// send the bytes to the presigned URL, complete it, attach it as avatar or
/// cover; remove (detach), restore (attach again) and set the alt text.
/// Nothing is attached unless every step succeeds, as on the server.
class FakeProfilePhotosRemoteDataSource
    implements ProfilePhotosRemoteDataSource {
  FakeProfilePhotosRemoteDataSource(this._server, this._session);

  final FakeProfileServer _server;
  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const createUploadOp = 'profile_photos.create_upload';
  static const putBytesOp = 'profile_photos.put_bytes';
  static const completeUploadOp = 'profile_photos.complete_upload';
  static const attachOp = 'profile_photos.attach';
  static const detachOp = 'profile_photos.detach';
  static const setAltTextOp = 'profile_photos.set_alt_text';

  /// The kind each reserved media object was reserved for.
  final Map<String, PhotoKind> _reserved = {};

  /// The bytes of every file the server received, by media id.
  final Map<String, List<int>> received = {};

  void _requireUser(String path) {
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: path,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
  }

  @override
  Future<MediaUploadResponse> createUpload({
    required PhotoKind kind,
    required String contentType,
    required int sizeBytes,
  }) async {
    await FakeCallControl.instance.enter(createUploadOp);
    _requireUser('/v1/media/uploads');
    final media = _server.newMedia();
    _reserved[media.id] = kind;
    return MediaUploadResponse.fromJson({
      'media_id': media.id,
      'upload_url': 'https://storage.fake.test/upload/${media.id}',
      'upload_method': 'PUT',
      'upload_headers': {'Content-Type': contentType},
      'upload_expires_at': DateTime.utc(2030).toIso8601String(),
    });
  }

  @override
  Future<void> putBytes({
    required String url,
    required Map<String, String> headers,
    required List<int> bytes,
    required void Function(double progress) onProgress,
  }) async {
    await FakeCallControl.instance.enter(putBytesOp);
    onProgress(0.5);
    onProgress(1);
    received[url.split('/').last] = bytes;
  }

  @override
  Future<MediaObjectResponse> completeUpload(String mediaId) async {
    await FakeCallControl.instance.enter(completeUploadOp);
    _requireUser('/v1/media/$mediaId/complete');
    final media = _server.media[mediaId];
    if (media == null) {
      throw fakeClientApiError(
        path: '/v1/media/$mediaId/complete',
        statusCode: 404,
        errorCode: 'MEDIA_NOT_FOUND',
      );
    }
    return MediaObjectResponse.fromJson({
      'media_id': mediaId,
      'purpose': _reserved[mediaId]?.name ?? 'avatar',
      'status': 'ready',
      'rejection_reason': null,
      'visibility': 'visible',
      'image': media.toJson(),
      'created_at': DateTime.utc(2026, 12).toIso8601String(),
    });
  }

  @override
  Future<void> attach(PhotoKind kind, String mediaId) async {
    await FakeCallControl.instance.enter(attachOp);
    _requireUser('/v1/users/me/${kind.name}');
    final media = _server.media[mediaId];
    if (media == null) {
      throw fakeClientApiError(
        method: 'PUT',
        path: '/v1/users/me/${kind.name}',
        statusCode: 404,
        errorCode: 'MEDIA_NOT_FOUND',
      );
    }
    switch (kind) {
      case PhotoKind.avatar:
        _server.own.avatar = media;
      case PhotoKind.cover:
        _server.own.cover = media;
    }
  }

  @override
  Future<void> detach(PhotoKind kind) async {
    await FakeCallControl.instance.enter(detachOp);
    _requireUser('/v1/users/me/${kind.name}');
    switch (kind) {
      case PhotoKind.avatar:
        _server.own.avatar = null;
      case PhotoKind.cover:
        _server.own.cover = null;
    }
  }

  @override
  Future<void> setAltText(String mediaId, String? altText) async {
    await FakeCallControl.instance.enter(setAltTextOp);
    _requireUser('/v1/media/$mediaId');
    final media = _server.media[mediaId];
    if (media == null) {
      throw fakeClientApiError(
        method: 'PATCH',
        path: '/v1/media/$mediaId',
        statusCode: 404,
        errorCode: 'MEDIA_NOT_FOUND',
      );
    }
    media.alt = altText;
  }
}
