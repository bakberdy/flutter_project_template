import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo_outcome.freezed.dart';

/// What a photo action ended with; the screen shows it once.
@freezed
sealed class PhotoOutcome with _$PhotoOutcome {
  /// A new photo is attached ("Photo updated").
  const factory PhotoOutcome.updated() = PhotoUpdated;

  /// The photo was removed ("Photo removed").
  const factory PhotoOutcome.removed() = PhotoRemoved;

  /// Access to the library or the camera is denied (full-screen state with
  /// "Open settings").
  const factory PhotoOutcome.accessDenied() = PhotoAccessDenied;

  /// The action failed; the previous photo stays.
  const factory PhotoOutcome.failed(Failure failure) = PhotoFailed;

  /// Nothing changed: the user cancelled the picker.
  const factory PhotoOutcome.unchanged() = PhotoUnchanged;

  const PhotoOutcome._();

  /// Whether the avatar is shown as missing after this outcome, given
  /// whether it was before the action.
  bool hidesPhoto({required bool before}) => switch (this) {
    PhotoUpdated() => false,
    PhotoRemoved() => true,
    PhotoAccessDenied() || PhotoFailed() || PhotoUnchanged() => before,
  };
}
