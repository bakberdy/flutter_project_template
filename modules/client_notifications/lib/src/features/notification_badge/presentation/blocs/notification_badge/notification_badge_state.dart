part of 'notification_badge_bloc.dart';

@freezed
sealed class NotificationBadgeState with _$NotificationBadgeState {
  const factory NotificationBadgeState({
    /// The exact count; the badge widget shows "99+" above 99.
    @Default(0) int unread,
  }) = _NotificationBadgeState;
}
