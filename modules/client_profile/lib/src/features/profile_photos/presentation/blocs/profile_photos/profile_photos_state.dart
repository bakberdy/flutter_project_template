part of 'profile_photos_bloc.dart';

@freezed
sealed class ProfilePhotosState with _$ProfilePhotosState {
  const factory ProfilePhotosState({
    /// "Change photo": loading while the photo is picked and uploaded.
    @Default(ButtonStatus.enabled) ButtonStatus changeButton,

    /// "Remove photo": loading while the removal runs.
    @Default(ButtonStatus.enabled) ButtonStatus removeButton,

    /// Share (0..1) of the bytes sent, null before the first byte.
    double? progress,

    /// The photo was removed, shown as missing at once (initials).
    @Default(false) bool hidden,

    /// The last result; [outcomeSerial] tells a new one from the same.
    PhotoOutcome? outcome,
    @Default(0) int outcomeSerial,
  }) = _ProfilePhotosState;
}
