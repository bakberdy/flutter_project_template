part of 'notification_center_bloc.dart';

sealed class NotificationCenterEvent extends Equatable {
  const NotificationCenterEvent();

  @override
  List<Object?> get props => const [];
}

/// The center opened. Reads the first page.
class NotificationCenterStarted extends NotificationCenterEvent {
  const NotificationCenterStarted({required this.languageCode});

  /// The language of the texts.
  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

/// Pull to refresh, a push, the interface language changed, or the person
/// came back to the center. Reads the first page again, keeping the list on
/// screen while it loads.
class NotificationCenterRefreshed extends NotificationCenterEvent {
  const NotificationCenterRefreshed({
    required this.languageCode,
    this.silent = false,
  });

  final String languageCode;

  /// The person came back to a list already shown: a failure keeps it.
  final bool silent;

  @override
  List<Object?> get props => [languageCode, silent];
}

/// "Try again" on the load error.
class NotificationCenterRetried extends NotificationCenterEvent {
  const NotificationCenterRetried({required this.languageCode});

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

/// The end of the list came into view: reads the next page.
class NotificationNextPageRequested extends NotificationCenterEvent {
  const NotificationNextPageRequested({required this.languageCode});

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

/// "Load more" after the next page failed.
class NotificationLoadMorePressed extends NotificationCenterEvent {
  const NotificationLoadMorePressed({required this.languageCode});

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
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

/// The snackbar of a failed "Read all" was shown.
class NotificationMarkAllNoticeShown extends NotificationCenterEvent {
  const NotificationMarkAllNoticeShown();
}
