part of 'app_update_bloc.dart';

@freezed
sealed class AppUpdateState with _$AppUpdateState {
  const factory AppUpdateState({
    @Default(AppUpdate.none()) AppUpdate update,

    /// The store page could not be opened: the action reads "Try again"
    @Default(false) bool storeFailed,
  }) = _AppUpdateState;
}
