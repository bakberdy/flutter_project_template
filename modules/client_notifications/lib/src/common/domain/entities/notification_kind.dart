import 'package:shared/shared.dart';

/// The contract's `NotificationKind` (BRQ-10 R1), read from a plain string so
/// an unknown value never fails the list.
enum NotificationKind {
  joinRequestReceived,
  joinRequestDecided,
  waitlistPromoted,
  eventChanged,
  eventCancelled,
  reminder24h,
  reminder2h,
  eventReviewStatus,
  chatMessage,
  caseUpdate,
  decisionApplied,
  eventInvitation,
  accountSecurity,
  dataExport,
  checkOffReminder,
  marketingRecommendation,
  marketingNews,
  incidentNotice,
  unknown;

  static NotificationKind fromKey(String? key) => switch (key) {
    'join_request_received' => joinRequestReceived,
    'join_request_decided' => joinRequestDecided,
    'waitlist_promoted' => waitlistPromoted,
    'event_changed' => eventChanged,
    'event_cancelled' => eventCancelled,
    'reminder_24h' => reminder24h,
    'reminder_2h' => reminder2h,
    'event_review_status' => eventReviewStatus,
    'chat_message' => chatMessage,
    'case_update' => caseUpdate,
    'decision_applied' => decisionApplied,
    'event_invitation' => eventInvitation,
    'account_security' => accountSecurity,
    'data_export' => dataExport,
    'check_off_reminder' => checkOffReminder,
    'marketing_recommendation' => marketingRecommendation,
    'marketing_news' => marketingNews,
    'incident_notice' => incidentNotice,
    _ => unknown,
  };

  /// The glyph group of the `NotificationItem` (contract description of
  /// `NotificationKind`).
  NotificationType get glyph => switch (this) {
    reminder24h || reminder2h || checkOffReminder => NotificationType.reminder,
    eventInvitation => NotificationType.invitation,
    joinRequestReceived ||
    joinRequestDecided ||
    caseUpdate ||
    decisionApplied ||
    dataExport => NotificationType.request,
    chatMessage => NotificationType.chat,
    accountSecurity || incidentNotice => NotificationType.account,
    _ => NotificationType.update,
  };
}
