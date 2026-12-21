// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_notifications_router.dart';

/// generated route for
/// [NotificationSettingsScreen]
class NotificationSettingsRoute extends PageRouteInfo<void> {
  const NotificationSettingsRoute({List<PageRouteInfo>? children})
    : super(NotificationSettingsRoute.name, initialChildren: children);

  static const String name = 'NotificationSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const NotificationSettingsScreen());
    },
  );
}

/// generated route for
/// [NotificationsTabScreen]
class NotificationsTabRoute extends PageRouteInfo<void> {
  const NotificationsTabRoute({List<PageRouteInfo>? children})
    : super(NotificationsTabRoute.name, initialChildren: children);

  static const String name = 'NotificationsTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationsTabScreen();
    },
  );
}
