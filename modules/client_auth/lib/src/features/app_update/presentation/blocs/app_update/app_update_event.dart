part of 'app_update_bloc.dart';

@freezed
sealed class AppUpdateEvent with _$AppUpdateEvent {
  /// The app started: read the version gate.
  const factory AppUpdateEvent.started() = _Started;

  /// The app came back to the foreground: read it again (reused within 5
  /// minutes of the last answer).
  const factory AppUpdateEvent.resumed() = _Resumed;

  /// The optional banner was dismissed.
  const factory AppUpdateEvent.dismissed() = _Dismissed;

  /// "Update" or "Try again" was tapped.
  const factory AppUpdateEvent.openStoreRequested() = _OpenStoreRequested;
}
