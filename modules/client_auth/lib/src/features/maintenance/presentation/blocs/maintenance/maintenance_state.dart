part of 'maintenance_bloc.dart';

@freezed
sealed class MaintenanceState with _$MaintenanceState {
  const factory MaintenanceState({
    @Default(MaintenanceNotice.none()) MaintenanceNotice notice,

    /// The blocking "under maintenance" state shows; [window] gives the end.
    @Default(false) bool blocking,

    /// The window last known, for the text of the blocking state.
    MaintenanceWindow? window,

    /// The window whose banner was dismissed in this run.
    String? dismissedKey,

    /// "Try again" on the blocking state.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,
  }) = _MaintenanceState;
}
