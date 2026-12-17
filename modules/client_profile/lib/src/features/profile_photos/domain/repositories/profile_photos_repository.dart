import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Changes the avatar: the presigned media upload (`media_create_upload`,
/// the PUT, `media_complete_upload`) and `users_set_avatar`, and the removal
/// and restore.
abstract interface class ProfilePhotosRepository {
  /// Uploads [file] and makes it the avatar. [onProgress] gets the share
  /// (0..1) of the bytes sent. Nothing is attached unless every step
  /// succeeds, so the previous photo stays on a failure.
  FutureEither<Unit> upload({
    required AppPickedFile file,
    required void Function(double progress) onProgress,
  });

  /// Removes the avatar without confirmation.
  FutureEither<Unit> remove();

  /// Puts the media object [mediaId] back as the avatar ("Undo").
  FutureEither<Unit> restore(String mediaId);

  /// Sets the description of the photo [mediaId]; null or empty clears it.
  FutureEither<Unit> describe({
    required String mediaId,
    required String? description,
  });
}

/// Lets the user pick a photo from the device library and crop it to a
/// circle with the system editor.
abstract interface class PhotoSelector {
  /// The cropped photo; null when the user cancelled. Fails with
  /// `PhotoAccessDeniedFailure` when library access is denied.
  /// [editorTitle] is the title of the system crop editor.
  FutureEither<AppPickedFile?> select({required String editorTitle});
}

/// Opens the system settings page of the app.
abstract interface class AppSettingsOpener {
  FutureEither<Unit> open();
}
