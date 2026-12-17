// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/data/api/event_media/event_media_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_photo_remote_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The presigned upload of an event photo (BRQ-04 R7, A17): reserve, PUT
/// the bytes, complete. The content check of the server accepts every file
/// unless [rejectNext] names a reason: then the next completed upload is
/// `rejected` with it (A17).
class FakeEventPhotoRemoteDataSource implements EventPhotoRemoteDataSource {
  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const createUploadOp = 'event_photo.create_upload';
  static const putBytesOp = 'event_photo.put_bytes';
  static const completeUploadOp = 'event_photo.complete_upload';

  /// The reason the next completed upload is rejected with, once.
  MediaObjectResponseRejectionReason? rejectNext;

  int _nextId = 1;

  /// How many files the server accepted as ready.
  int accepted = 0;

  @override
  Future<MediaUploadResponse> createUpload({
    required String contentType,
    required int sizeBytes,
  }) async {
    await FakeCallControl.instance.enter(createUploadOp);
    final id = 'media-${_nextId++}';
    return MediaUploadResponse(
      mediaId: id,
      uploadUrl: 'https://storage.invalid/$id',
      uploadMethod: MediaUploadResponseUploadMethod.put,
      uploadHeaders: {'Content-Type': contentType},
      uploadExpiresAt: DateTime.utc(2030),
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
  Future<MediaObjectResponse> completeUpload(String mediaId) async {
    await FakeCallControl.instance.enter(completeUploadOp);
    final rejection = rejectNext;
    rejectNext = null;
    if (rejection != null) {
      return MediaObjectResponse(
        mediaId: mediaId,
        purpose: MediaPurpose.eventPhoto,
        status: MediaStatus.rejected,
        rejectionReason: rejection,
        visibility: MediaVisibility.visible,
        image: null,
        createdAt: DateTime.utc(2026, 12, 10),
      );
    }
    accepted += 1;
    return MediaObjectResponse(
      mediaId: mediaId,
      purpose: MediaPurpose.eventPhoto,
      status: MediaStatus.ready,
      rejectionReason: null,
      visibility: MediaVisibility.visible,
      image: MediaImage(
        mediaId: mediaId,
        url: 'https://media.invalid/$mediaId.jpg',
        altText: null,
        width: 800,
        height: 600,
      ),
      createdAt: DateTime.utc(2026, 12, 10),
    );
  }
}
