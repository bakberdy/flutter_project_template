import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// Logs what one navigator shows: the name of each page, sheet and dialog, and
/// whether it opened or closed.
///
/// Never the arguments: a page of a flow carries its entities in them, and
/// personal data does not belong in a log.
class RouteLogObserver extends NavigatorObserver {
  RouteLogObserver(this._talker);

  final Talker _talker;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('Opened', route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) _log('Closed', oldRoute);
    if (newRoute != null) _log('Opened', newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('Closed', route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('Closed', route);

  /// Most sheets and dialogs have no name: their type stands in for it.
  void _log(String event, Route<dynamic> route) => _talker.logCustom(
    TalkerLog(
      '$event ${route.settings.name ?? route.runtimeType}',
      key: TalkerKey.route,
    ),
  );
}
