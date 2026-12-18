import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Changes the avatar.
abstract interface class ProfilePhotosRepository {
  /// Uploads [file] and makes it the avatar. [onProgress] gets the share
  /// (0..1) of the bytes sent. The previous photo stays unless every step
  /// succeeds.
  FutureEither<Unit> upload({
    required AppPickedFile file,
    required void Function(double progress) onProgress,
  });

  /// Removes the avatar without confirmation.
  FutureEither<Unit> remove();
}

/// Where a photo comes from.
enum PhotoSource { library, camera }

/// Lets the user pick a photo from the device library or take one with the
/// camera, and crop it to a circle with the system editor.
abstract interface class PhotoSelector {
  /// The cropped photo; null when the user cancelled. Fails with
  /// `PhotoAccessDeniedFailure` when access to the library or the camera is
  /// denied. [editorTitle] is the title of the system crop editor.
  FutureEither<AppPickedFile?> select({
    required PhotoSource source,
    required String editorTitle,
  });
}

/// Opens the system settings page of the app.
abstract interface class AppSettingsOpener {
  FutureEither<Unit> open();
}
