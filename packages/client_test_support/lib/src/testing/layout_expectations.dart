import 'package:client_test_support/src/testing/client_layout.dart';
import 'package:client_test_support/src/testing/client_screen_pump.dart';
import 'package:flutter_test/flutter_test.dart';

/// The layout matrix of the mobile UI tests: the narrowest phone
/// ([clientNarrowPhoneSize]) at text scale 1.0 and the reference phone
/// ([clientPhoneSize]) at text scale 2.0 (200 %), each in en, ru and kk.
final List<ClientLayout> clientLayouts = [
  for (final (label, size, scale) in [
    ('narrow phone 320x640, text 1.0', clientNarrowPhoneSize, 1.0),
    ('phone 360x800, text 2.0', clientPhoneSize, 2.0),
  ])
    for (final locale in clientTestLocales)
      ClientLayout(
        name: '$label, ${locale.languageCode}',
        size: size,
        textScale: scale,
        locale: locale,
      ),
];

/// Registers one `testWidgets` per case of [clientLayouts], named
/// `<description> [<layout name>]`. [body] pumps the screen in the layout
/// (`layout.pump(tester, ...)`) and, when needed, drives it into the state
/// to check (a long seeded name, an error). A Flutter exception (an
/// overflow, a failed assertion) fails the case with the layout name.
///
/// ```dart
/// testClientLayouts('settings screen', (tester, layout) async {
///   await layout.pump(tester, routes: clientNotificationsRoutes, path: ...);
/// });
/// ```
void testClientLayouts(
  String description,
  Future<void> Function(WidgetTester tester, ClientLayout layout) body, {
  bool skip = false,
}) {
  for (final layout in clientLayouts) {
    testWidgets('$description [${layout.name}]', (tester) async {
      await body(tester, layout);
      final exception = tester.takeException();
      if (exception != null) {
        fail('$description: ${layout.name} raised $exception');
      }
    }, skip: skip);
  }
}
