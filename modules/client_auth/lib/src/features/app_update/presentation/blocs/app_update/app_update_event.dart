part of 'app_update_bloc.dart';

/// The events that change the notice: they run one after another, so a check
/// that started before a dismissal cannot show the banner again.
abstract interface class AppUpdateNoticeEvent implements AppUpdateEvent {}

@freezed
sealed class AppUpdateEvent with _$AppUpdateEvent {
  /// The app started: read the version gate.
  @Implements<AppUpdateNoticeEvent>()
  const factory AppUpdateEvent.started() = _Started;

  /// The app came back to the foreground: read it again (reused within 5
  /// minutes of the last answer).
  @Implements<AppUpdateNoticeEvent>()
  const factory AppUpdateEvent.resumed() = _Resumed;

  /// The optional banner was dismissed.
  @Implements<AppUpdateNoticeEvent>()
  const factory AppUpdateEvent.dismissed() = _Dismissed;

  /// "Update" or "Try again" was tapped.
  const factory AppUpdateEvent.openStoreRequested() = _OpenStoreRequested;
}
