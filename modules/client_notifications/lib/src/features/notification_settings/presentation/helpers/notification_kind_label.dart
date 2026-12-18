import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';

/// The label of a kind of notification in the settings. A new kind needs a
/// case here; see [NotificationKind].
String notificationKindLabel(
  ClientNotificationsLocalizations l10n,
  NotificationKind kind,
) => switch (kind) {
  NotificationKind.system => l10n.notificationKindSystem,
  NotificationKind.security => l10n.notificationKindSecurity,
  NotificationKind.account => l10n.notificationKindAccount,
  NotificationKind.general => l10n.notificationKindGeneral,
};
