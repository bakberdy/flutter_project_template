part of 'notification_center_bloc.dart';

sealed class NotificationCenterEvent extends Equatable {
  const NotificationCenterEvent();

  @override
  List<Object?> get props => const [];
}

/// The center opened, or the user pulled to refresh or tapped "Try again".
class NotificationCenterStarted extends NotificationCenterEvent {
  const NotificationCenterStarted({this.silent = false});

  /// The person came back to a list already shown: a failure keeps it.
  final bool silent;

  @override
  List<Object?> get props => [silent];
}

class NotificationTapped extends NotificationCenterEvent {
  const NotificationTapped(this.notification);

  final AppNotification notification;

  @override
  List<Object?> get props => [notification];
}

class NotificationsMarkAllPressed extends NotificationCenterEvent {
  const NotificationsMarkAllPressed();
}

/// The screen opened the target the bloc named.
class NotificationOpenHandled extends NotificationCenterEvent {
  const NotificationOpenHandled();
}

/// The snackbar of a failed "Mark all as read" was shown.
class NotificationMarkAllNoticeShown extends NotificationCenterEvent {
  const NotificationMarkAllNoticeShown();
}
