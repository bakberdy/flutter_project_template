part of 'profile_photos_bloc.dart';

/// What a photo action ended with; the screen shows it once.
@freezed
sealed class PhotoOutcome with _$PhotoOutcome {
  /// A new photo is attached ("Photo updated").
  const factory PhotoOutcome.updated(PhotoKind kind) = PhotoUpdated;

  /// The photo was removed ("Photo removed", with "Undo" for [mediaId]).
  const factory PhotoOutcome.removed(PhotoKind kind, String? mediaId) =
      PhotoRemoved;

  /// The description was saved.
  const factory PhotoOutcome.described() = PhotoDescribed;

  /// Library access is denied (full-screen state with "Open settings").
  const factory PhotoOutcome.accessDenied() = PhotoAccessDenied;

  /// The action failed; the previous photo stays.
  const factory PhotoOutcome.failed(Failure failure) = PhotoFailed;
}

@freezed
sealed class ProfilePhotosState with _$ProfilePhotosState {
  const factory ProfilePhotosState({
    /// The photo being uploaded; its progress shows over it.
    PhotoKind? uploading,

    /// Share (0..1) of the bytes sent, null before the first byte.
    double? progress,

    /// The description is being saved: Save of the description sheet shows
    /// its loading state.
    @Default(false) bool describing,

    /// Photos removed, shown as missing at once (initials, mountain cover).
    @Default(<PhotoKind>{}) Set<PhotoKind> hidden,

    /// The last result; [outcomeSerial] tells a new one from the same.
    PhotoOutcome? outcome,
    @Default(0) int outcomeSerial,
  }) = _ProfilePhotosState;
}
