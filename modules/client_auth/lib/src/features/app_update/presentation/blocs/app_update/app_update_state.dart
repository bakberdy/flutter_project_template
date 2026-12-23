part of 'app_update_bloc.dart';

@freezed
sealed class AppUpdateState with _$AppUpdateState {
  const factory AppUpdateState({
    @Default(AppUpdate.none()) AppUpdate update,

    /// What the checks have learned so far.
    @Default(AppUpdateCheck()) AppUpdateCheck check,

    /// The version whose banner was dismissed in this run.
    String? dismissedVersion,

    /// The store page could not be opened: the action reads "Try again"
    @Default(false) bool storeFailed,

    /// "Update" or "Try again"; loading while the store page opens.
    @Default(ButtonStatus.enabled) ButtonStatus updateButton,
  }) = _AppUpdateState;
}
