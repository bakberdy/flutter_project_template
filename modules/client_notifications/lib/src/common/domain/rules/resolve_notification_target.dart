import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:shared/shared.dart';

/// The path a target opens (BRQ-10 R1 "Opens", S1 step 4, S3 step 2), or null
/// when the item has nowhere to go. The paths come from the shared path
/// classes.
///
/// - `event` and `event_requests` open the event page (the requests list of
///   the Organizer has no path yet, Story 110.1 D2);
/// - `chat` opens the chat of the event;
/// - `request` opens the request in My requests, or the list without an id;
/// - `decision` opens the moderation decision notice (Story 110.1 D4);
/// - `attendance_check_off` opens "Who was there" (N15);
/// - `notification_settings` opens the notification settings.
String? resolveNotificationTarget(NotificationTarget target) {
  final eventId = target.eventId;
  final requestId = target.requestId;
  final decisionId = target.decisionId;
  return switch (target.type) {
    NotificationTargetType.event || NotificationTargetType.eventRequests =>
      eventId == null ? null : ClientEventsPaths.eventPageOf(eventId),
    NotificationTargetType.chat =>
      eventId == null ? null : ClientChatsPaths.chatOf(eventId),
    NotificationTargetType.request =>
      requestId == null
          ? ClientProfilePaths.myRequests
          : ClientProfilePaths.requestDetailOf(requestId),
    NotificationTargetType.decision =>
      decisionId == null ? null : ClientSafetyPaths.decisionOf(decisionId),
    NotificationTargetType.attendanceCheckOff =>
      eventId == null ? null : ClientAttendancePaths.checkOffOf(eventId),
    NotificationTargetType.notificationSettings =>
      ClientNotificationsPaths.settings,
    NotificationTargetType.settings || NotificationTargetType.none => null,
  };
}
