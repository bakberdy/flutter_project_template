import 'package:equatable/equatable.dart';

/// The screen an item opens (contract `NotificationTargetType`).
enum NotificationTargetType {
  event,
  eventRequests,
  chat,
  request,
  decision,
  attendanceCheckOff,
  settings,
  notificationSettings,
  none;

  static NotificationTargetType fromKey(String? key) => switch (key) {
    'event' => event,
    'event_requests' => eventRequests,
    'chat' => chat,
    'request' => request,
    'decision' => decision,
    'attendance_check_off' => attendanceCheckOff,
    'settings' => settings,
    'notification_settings' => notificationSettings,
    _ => none,
  };
}

/// A deep-link target; only the ids its type needs are set.
class NotificationTarget extends Equatable {
  const NotificationTarget({
    required this.type,
    this.eventId,
    this.chatId,
    this.requestId,
    this.decisionId,
  });

  final NotificationTargetType type;
  final String? eventId;
  final String? chatId;
  final String? requestId;
  final String? decisionId;

  @override
  List<Object?> get props => [type, eventId, chatId, requestId, decisionId];
}
