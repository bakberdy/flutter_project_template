// The module tests pump the view of the notifications tab through these
// test-only host routes, the way the tab does:
// the center for the signed-in user, with or without the push banner above
// the list (the tab passes `PushPromptBanner`).
import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_notifications/src/features/notification_center/presentation/notification_center_presentation.dart';
import 'package:client_notifications/src/features/push_permission/presentation/push_permission_presentation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The center alone.
const String notificationCenterHostPath = '/notifications-host';

/// The center with the push banner above its list.
const String notificationCenterWithPushHostPath = '/notifications-push-host';

/// The user id the host gives the center (the default signed-in viewer).
const String notificationCenterHostUserId = 'user-1';

/// The host routes (plus the settings route the center's header opens); pass
/// them as `routes:` of `pumpClientRoutes`.
final List<AutoRoute> notificationCenterHostRoutes = [
  AutoRoute(
    page: PageInfo(
      'NotificationCenterHost',
      builder: (_) => const _NotificationCenterHost(withPush: false),
    ),
    path: notificationCenterHostPath,
  ),
  AutoRoute(
    page: PageInfo(
      'NotificationCenterWithPushHost',
      builder: (_) => const _NotificationCenterHost(withPush: true),
    ),
    path: notificationCenterWithPushHostPath,
  ),
  ...clientNotificationsRoutes,
];

class _NotificationCenterHost extends StatelessWidget {
  const _NotificationCenterHost({required this.withPush});

  final bool withPush;

  @override
  Widget build(BuildContext context) => NotificationBadgeScope(
    child: Builder(
      builder: (context) => Scaffold(
        body: NotificationCenterView(
          onUnreadRead: (unread) =>
              NotificationBadgeScope.report(context, unread),
          userId: notificationCenterHostUserId,
          pathForTarget: (target) =>
              target.type == NotificationTarget.notificationSettings
              ? ClientNotificationsPaths.settings
              : null,
          banner: withPush ? const PushPromptBanner() : null,
        ),
      ),
    ),
  );
}
