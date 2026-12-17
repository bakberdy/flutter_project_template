import 'package:material_ui/material_ui.dart';

/// Ties an overlay panel to the route that shows it.
///
/// A `show…` helper puts an unclaimed scope with its route around the
/// panel. The panel claims it: it rebuilds the scope with `claimed` true and
/// keeps the route only when the scope above it was unclaimed. A panel
/// placed inline inside another overlay therefore owns no route, and its
/// buttons cannot close the overlay around it.
class DsOverlayScope extends InheritedWidget {
  const DsOverlayScope({
    required this.route,
    required this.claimed,
    required super.child,
    super.key,
  });

  final Route<Object?>? route;
  final bool claimed;

  static DsOverlayScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsOverlayScope>();

  /// The route a panel built at [context] owns, if any.
  static Route<Object?>? routeFor(BuildContext context) {
    final scope = maybeOf(context);
    return scope == null || scope.claimed ? null : scope.route;
  }

  @override
  bool updateShouldNotify(DsOverlayScope oldWidget) =>
      oldWidget.route != route || oldWidget.claimed != claimed;
}

/// The claim of a panel: its subtree sees the route the panel owns.
class DsOverlayClaim extends StatelessWidget {
  const DsOverlayClaim({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DsOverlayScope(
    route: DsOverlayScope.routeFor(context),
    claimed: true,
    child: child,
  );
}
