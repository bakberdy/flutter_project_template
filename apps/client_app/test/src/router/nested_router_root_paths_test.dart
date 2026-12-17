import 'package:auto_route/auto_route.dart';
import 'package:auto_route/src/matcher/route_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/path_navigation_harness.dart';

/// `pushPath` takes the first router, innermost first, whose routes match
/// the path. A nested router that matches a root path (an empty-path shell
/// did) opens its own page instead of the root route: the notification
/// settings reopened the profile.
void main() {
  test('no nested router claims a root path', () {
    final root = PathNavigationHarness().router.routeCollection;
    final rootPaths = [
      for (final route in root.routes)
        if (route.path.startsWith('/') &&
            route.path != '/' &&
            !route.path.contains(':') &&
            !route.path.contains('*'))
          route.path,
    ];
    expect(rootPaths, isNotEmpty);

    final claims = <String>[];
    void walk(RouteCollection collection, String where) {
      for (final route in collection.routes) {
        if (!route.hasSubTree) continue;
        final nested = collection.subCollectionOf(route.name);
        final here = '$where > ${route.name}';
        for (final path in rootPaths) {
          if (RouteMatcher(nested).match(path) != null) {
            claims.add('$here claims $path');
          }
        }
        walk(nested, here);
      }
    }

    walk(root, 'root');

    expect(claims, isEmpty);
  });
}
