// The notification types with what each one shows and opens, shared by the
// center and the push tests.
import 'package:shared/shared.dart';

/// One row of the type table: the type code, the contract's type key, the
/// glyph group of the center item, the target the server sends and the path
/// a tap opens (null: nothing opens).
typedef NotificationTypeCase = ({
  String code,
  String key,
  NotificationType glyph,
  String targetType,
  String? opens,
});

/// Every notification type with its glyph group, the target the server sends
/// and the screen a tap opens.
final List<NotificationTypeCase> notificationTypeCases = [
  (
    code: 'N1',
    key: 'join_request_received',
    glyph: NotificationType.request,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N2',
    key: 'join_request_decided',
    glyph: NotificationType.request,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N3',
    key: 'waitlist_promoted',
    glyph: NotificationType.update,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N4',
    key: 'event_changed',
    glyph: NotificationType.update,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N5',
    key: 'event_cancelled',
    glyph: NotificationType.update,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N6',
    key: 'reminder_24h',
    glyph: NotificationType.reminder,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N7',
    key: 'reminder_2h',
    glyph: NotificationType.reminder,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N8',
    key: 'event_review_status',
    glyph: NotificationType.update,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N9',
    key: 'chat_message',
    glyph: NotificationType.chat,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N10',
    key: 'case_update',
    glyph: NotificationType.request,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N11',
    key: 'decision_applied',
    glyph: NotificationType.request,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N12',
    key: 'event_invitation',
    glyph: NotificationType.invitation,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N13',
    key: 'account_security',
    glyph: NotificationType.account,
    targetType: 'settings',
    opens: null,
  ),
  (
    code: 'N14',
    key: 'data_export',
    glyph: NotificationType.request,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'N15',
    key: 'check_off_reminder',
    glyph: NotificationType.reminder,
    targetType: 'none',
    opens: null,
  ),
  (
    code: 'marketing',
    key: 'marketing_recommendation',
    glyph: NotificationType.update,
    targetType: 'notification_settings',
    opens: ClientNotificationsPaths.settings,
  ),
];
