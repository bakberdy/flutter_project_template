part of 'notification_badge_bloc.dart';

@freezed
sealed class NotificationBadgeEvent with _$NotificationBadgeEvent {
  /// A user is signed in at start or signed in now, or the app came back to
  /// the foreground: read the count.
  const factory NotificationBadgeEvent.refreshRequested() = _RefreshRequested;

  /// The notification center or a push read a new count.
  const factory NotificationBadgeEvent.countRead(int unread) = _CountRead;

  /// The user signed out.
  const factory NotificationBadgeEvent.cleared() = _Cleared;
}
