import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';

/// How many routes named [name] the app holds, on the root stack or on any
/// stack inside it: a flow counts the same wherever the app stacks it.
int routeCountInApp(RoutingController router, String name) {
  var count = 0;
  if (router is StackRouter) {
    count += router.stack.where((page) => page.routeData.name == name).length;
  }
  for (final child in router.childControllers) {
    count += routeCountInApp(child, name);
  }
  return count;
}

/// Exactly one route named [name] is open, and it is on the active chain.
void expectRouteShown(RootStackRouter router, String name, {String? reason}) {
  expect(routeCountInApp(router, name), 1, reason: reason ?? 'one $name');
  expect(
    [for (final segment in router.currentSegments) segment.name],
    contains(name),
    reason: reason ?? '$name is on screen',
  );
}

/// No route named [name] is open, not even covered by another one.
void expectRouteGone(RootStackRouter router, String name, {String? reason}) =>
    expect(routeCountInApp(router, name), 0, reason: reason ?? 'no $name');
