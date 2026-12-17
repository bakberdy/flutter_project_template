import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Changes the avatar and the cover (BRQ-02 S9): the presigned media
/// upload (`media_create_upload`, the PUT, `media_complete_upload`) and
/// `users_set_avatar` / `users_set_cover`, and the removal and restore.
abstract interface class ProfilePhotosRepository {
  /// Uploads [file] and makes it the [kind] photo. [onProgress] gets the
  /// share (0..1) of the bytes sent. Nothing is attached unless every step
  /// succeeds, so the previous photo stays on a failure (A14, A19).
  FutureEither<Unit> upload({
    required PhotoKind kind,
    required AppPickedFile file,
    required void Function(double progress) onProgress,
  });

  /// Removes the [kind] photo without confirmation (S9 step 5).
  FutureEither<Unit> remove(PhotoKind kind);

  /// Puts the media object [mediaId] back as the [kind] photo ("Undo",
  /// A21).
  FutureEither<Unit> restore(PhotoKind kind, String mediaId);

  /// Sets the description of the photo [mediaId]; null or empty clears it
  /// (S9 step 4, R12).
  FutureEither<Unit> describe({
    required String mediaId,
    required String? description,
  });
}

/// Lets the user pick a photo from the device library and crop it with the
/// system editor (circle for the avatar, 3:1 for the cover, S9 step 2).
abstract interface class PhotoSelector {
  /// The cropped photo; null when the user cancelled. Fails with
  /// `PhotoAccessDeniedFailure` when library access is denied (A20).
  /// [editorTitle] is the title of the system crop editor.
  FutureEither<AppPickedFile?> select(
    PhotoKind kind, {
    required String editorTitle,
  });
}

/// Opens the system settings page of the app (BRQ-02 A20).
abstract interface class AppSettingsOpener {
  FutureEither<Unit> open();
}
