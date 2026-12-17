import 'package:client_profile/src/features/profile_photos/data/api/profile_photos_api.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// The operations of the photo flow: the generated `/v1` client and the
/// presigned PUT of the file bytes.
abstract interface class ProfilePhotosRemoteDataSource {
  Future<MediaUploadResponse> createUpload({
    required PhotoKind kind,
    required String contentType,
    required int sizeBytes,
  });

  /// Sends [bytes] to the presigned [url] with exactly the [headers] the
  /// server named; no token goes to the storage host.
  Future<void> putBytes({
    required String url,
    required Map<String, String> headers,
    required List<int> bytes,
    required void Function(double progress) onProgress,
  });

  Future<MediaObjectResponse> completeUpload(String mediaId);

  Future<void> attach(PhotoKind kind, String mediaId);

  Future<void> detach(PhotoKind kind);

  Future<void> setAltText(String mediaId, String? altText);
}

@Singleton(as: ProfilePhotosRemoteDataSource)
class ProfilePhotosRemoteDataSourceImpl
    implements ProfilePhotosRemoteDataSource {
  ProfilePhotosRemoteDataSourceImpl(this._api);

  final ProfilePhotosApi _api;

  @override
  Future<MediaUploadResponse> createUpload({
    required PhotoKind kind,
    required String contentType,
    required int sizeBytes,
  }) => _api.media.mediaCreateUpload(
    body: MediaUploadRequest(
      purpose: switch (kind) {
        PhotoKind.avatar => MediaPurpose.avatar,
        PhotoKind.cover => MediaPurpose.cover,
      },
      contentType: MediaContentType.fromJson(contentType),
      sizeBytes: sizeBytes,
    ),
  );

  @override
  Future<void> putBytes({
    required String url,
    required Map<String, String> headers,
    required List<int> bytes,
    required void Function(double progress) onProgress,
  }) async {
    // A plain client: the presigned URL is bound to the headers it names.
    final dio = Dio();
    try {
      await dio.put<void>(
        url,
        data: Stream<List<int>>.value(bytes),
        options: Options(
          headers: {...headers, Headers.contentLengthHeader: bytes.length},
        ),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress(sent / total);
        },
      );
    } finally {
      dio.close();
    }
  }

  @override
  Future<MediaObjectResponse> completeUpload(String mediaId) =>
      _api.media.mediaCompleteUpload(mediaId: mediaId);

  @override
  Future<void> attach(PhotoKind kind, String mediaId) async {
    final body = UserPhotoRequest(mediaId: mediaId);
    switch (kind) {
      case PhotoKind.avatar:
        await _api.users.usersSetAvatar(body: body);
      case PhotoKind.cover:
        await _api.users.usersSetCover(body: body);
    }
  }

  @override
  Future<void> detach(PhotoKind kind) async {
    switch (kind) {
      case PhotoKind.avatar:
        await _api.users.usersRemoveAvatar();
      case PhotoKind.cover:
        await _api.users.usersRemoveCover();
    }
  }

  @override
  Future<void> setAltText(String mediaId, String? altText) async {
    await _api.media.mediaUpdateAltText(
      mediaId: mediaId,
      body: MediaAltTextRequest(altText: altText),
    );
  }
}
