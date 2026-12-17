import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps a foundation page under [theme], the way a Widgetbook use case
/// shows it.
Future<void> pumpPage(WidgetTester tester, Widget page, ThemeData theme) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Material(child: page),
      ),
    );

/// The tile of the token with this Figma name.
Finder tileOf(String figmaName) => find.widgetWithText(TokenTile, figmaName);

/// Expects the tile of [figmaName] to show [value].
void expectToken(String figmaName, String value) {
  expect(tileOf(figmaName), findsOneWidget, reason: figmaName);
  expect(
    find.descendant(of: tileOf(figmaName), matching: find.text(value)),
    findsOneWidget,
    reason: '$figmaName should show $value',
  );
}
