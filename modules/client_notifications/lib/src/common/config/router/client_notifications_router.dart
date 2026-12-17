import 'package:auto_route/auto_route.dart';
import 'package:client_notifications/src/features/notification_settings/presentation/screens/notification_settings_screen.dart';
import 'package:shared/shared.dart';

part 'client_notifications_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientNotificationsRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => clientNotificationsRoutes;
}

/// Over the whole app, opened by path (`ClientNotificationsPaths`;
/// Story 110.4).
final List<AutoRoute> clientNotificationsRoutes = [
  AutoRoute(
    page: NotificationSettingsRoute.page,
    path: ClientNotificationsPaths.settings,
  ),
];
