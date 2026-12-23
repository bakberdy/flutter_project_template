import 'package:core/core.dart';

/// Changes the picture of the own profile.
///
/// Both operations need a signed-in session and throw an `ApiException` when
/// the request fails. A real implementation either sends the bytes to the
/// service itself, or asks the service for a signed address, sends the bytes
/// there and tells the service it is done; the repository does not care which.
abstract interface class ProfilePhotosRemoteDataSource {
  /// Stores [file] as the picture of the profile, replacing the one it has,
  /// and calls [onProgress] with the share (0..1) of the bytes sent. Send its
  /// `bytes`: the file at its `sourcePath` is deleted once it was read. Nothing
  /// changes unless every step succeeds, so the previous picture stays on a
  /// failure. Throws a bad response with the error code `MEDIA_TOO_LARGE` for
  /// a file the service will not take, and `MEDIA_UNSUPPORTED_FORMAT` or
  /// `MEDIA_UNREADABLE` for one it cannot use.
  Future<void> uploadAvatar({
    required AppPickedFile file,
    required void Function(double progress) onProgress,
  });

  /// Removes the picture. Succeeds when there is none.
  Future<void> removeAvatar();
}
