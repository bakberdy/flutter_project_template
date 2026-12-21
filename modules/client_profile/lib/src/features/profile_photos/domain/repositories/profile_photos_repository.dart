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
