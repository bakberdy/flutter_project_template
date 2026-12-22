import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/src/common/navigation/route_entry_transitions.dart';

/// Absorbs pointers over [child] while [transitions] reports a route still
/// running its entry transition, so the second tap of a double tap never
/// reaches the page, sheet or dialog the first tap opened.
///
/// The app places it above its navigators (the `builder` of
/// `MaterialApp.router`) and gives every navigator a `RouteEntryObserver`
/// of [transitions]. It decides at hit testing, when a pointer goes down, so it
/// never rebuilds: a pointer that went down before the push finishes its
/// gesture, and semantics actions are not affected.
class RouteEntryInputBlocker extends SingleChildRenderObjectWidget {
  const RouteEntryInputBlocker({
    required this.transitions,
    required Widget super.child,
    super.key,
  });

  final RouteEntryTransitions transitions;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderRouteEntryInputBlocker(transitions);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRouteEntryInputBlocker renderObject,
  ) {
    renderObject.transitions = transitions;
  }
}

/// The render object of [RouteEntryInputBlocker].
class RenderRouteEntryInputBlocker extends RenderProxyBox {
  RenderRouteEntryInputBlocker(this.transitions);

  RouteEntryTransitions transitions;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (transitions.blocksInput) return size.contains(position);
    return super.hitTest(result, position: position);
  }
}
