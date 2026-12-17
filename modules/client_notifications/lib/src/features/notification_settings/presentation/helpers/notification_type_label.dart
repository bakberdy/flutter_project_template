import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';

/// The settings label of a service notification type (BRQ-10 R1).
String notificationTypeLabel(
  ClientNotificationsLocalizations l10n,
  NotificationKind type,
) => switch (type) {
  NotificationKind.joinRequestReceived => l10n.notificationTypeJoinRequests,
  NotificationKind.joinRequestDecided => l10n.notificationTypeRequestAnswers,
  NotificationKind.waitlistPromoted => l10n.notificationTypeWaitlist,
  NotificationKind.eventChanged => l10n.notificationTypeEventChanged,
  NotificationKind.eventCancelled => l10n.notificationTypeEventCancelled,
  NotificationKind.reminder24h => l10n.notificationTypeReminder24h,
  NotificationKind.reminder2h => l10n.notificationTypeReminder2h,
  NotificationKind.eventReviewStatus => l10n.notificationTypeEventReview,
  NotificationKind.chatMessage => l10n.notificationTypeChat,
  NotificationKind.caseUpdate => l10n.notificationTypeCases,
  NotificationKind.decisionApplied => l10n.notificationTypeDecisions,
  NotificationKind.eventInvitation => l10n.notificationTypeInvitations,
  NotificationKind.accountSecurity => l10n.notificationTypeAccount,
  NotificationKind.dataExport => l10n.notificationTypeDataExport,
  NotificationKind.checkOffReminder => l10n.notificationTypeCheckOff,
  NotificationKind.marketingRecommendation ||
  NotificationKind.marketingNews ||
  NotificationKind.incidentNotice ||
  NotificationKind.unknown => l10n.notificationTypeOther,
};
