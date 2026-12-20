part of 'maintenance_bloc.dart';

@freezed
sealed class MaintenanceEvent with _$MaintenanceEvent {
  /// The app started: read the window.
  const factory MaintenanceEvent.started() = _Started;

  /// The app came back to the foreground.
  const factory MaintenanceEvent.resumed() = _Resumed;

  /// The banner was dismissed.
  const factory MaintenanceEvent.dismissed() = _Dismissed;

  /// The API layer reported the service unavailable.
  const factory MaintenanceEvent.serviceUnavailable() = _ServiceUnavailable;

  /// "Try again" on the blocking state.
  const factory MaintenanceEvent.retryRequested() = _RetryRequested;
}
