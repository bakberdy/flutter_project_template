import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';

/// Lets the user pick a photo from the device library or take one with the
/// camera, and crop it to a circle with the system editor.
abstract interface class PhotoSelectionRepository {
  /// The cropped photo; null when the user cancelled. Fails with
  /// `PhotoAccessDeniedFailure` when access to the library or the camera is
  /// denied. [editorTitle] is the title of the system crop editor.
  FutureEither<AppPickedFile?> select({
    required PhotoSource source,
    required String editorTitle,
  });
}
