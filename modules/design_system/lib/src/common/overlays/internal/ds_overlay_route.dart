import 'package:design_system/src/common/overlays/internal/ds_overlay_scope.dart';
import 'package:material_ui/material_ui.dart';

/// Closing an overlay from inside its panel: removes the route that panel
/// owns (see `DsOverlayScope`) with `value` as its result — popped when
/// it is on top, removed in place when an action pushed another route over
/// it. Does nothing for a panel shown inline (no route), for a panel nested
/// inline in another overlay, or when the route is already closing.
abstract final class DsOverlayRoute {
  static void close<T>(BuildContext context, [T? value]) =>
      closeRoute<T>(DsOverlayScope.maybeOf(context)?.route, value);

  /// Closes [route] — the one a panel owns, read with
  /// `DsOverlayScope.routeFor` from the panel's own build context.
  static void closeRoute<T>(Route<Object?>? route, [T? value]) {
    final navigator = route?.navigator;
    if (route == null || navigator == null || !route.isActive) return;
    if (route.isCurrent) {
      navigator.pop<T>(value);
    } else {
      navigator.removeRoute<Object?>(route, value);
    }
  }
}
