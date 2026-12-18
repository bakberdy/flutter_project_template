import 'package:auto_route/auto_route.dart';
import 'package:client_test_support/src/testing/client_screen_pump.dart';
import 'package:client_test_support/src/testing/client_test_router.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// One case of the layout matrix: a phone size, a system text scale and an
/// interface language.
class ClientLayout {
  const ClientLayout({
    required this.name,
    required this.size,
    required this.textScale,
    required this.locale,
  });

  /// For example `narrow phone 320x640, text 1.0, ru`.
  final String name;
  final Size size;
  final double textScale;
  final Locale locale;

  /// Pumps the screen at [path] of [routes] in this layout
  /// (`pumpClientRoutes` with this case's size, text scale and language).
  Future<ClientTestRouter> pump(
    WidgetTester tester, {
    required List<AutoRoute> routes,
    required String path,
    Widget Function(Widget app)? wrap,
  }) => pumpClientRoutes(
    tester,
    routes: routes,
    path: path,
    locale: locale,
    size: size,
    textScale: textScale,
    wrap: wrap,
  );

  @override
  String toString() => name;
}
