import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/src/common/config/constants/client_notifications_navigation_paths.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/screens/notification_settings_screen.dart';
import 'package:client_notifications/src/features/notifications_tab/presentation/screens/notifications_tab_screen.dart';
import 'package:shared/shared.dart';

part 'client_notifications_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientNotificationsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientNotificationsRoutes,
    // The tab of the app shell; the app router places it.
    AutoRoute(
      page: NotificationsTabRoute.page,
      path: ClientNotificationsNavigationPaths.notificationsTab,
    ),
  ];
}

/// Over the whole app, opened by path (`ClientNotificationsPaths`).
final List<AutoRoute> clientNotificationsRoutes = [
  AutoRoute(
    page: NotificationSettingsRoute.page,
    path: ClientNotificationsPaths.settings,
  ),
];
