import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/shape_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/spacing_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_page.dart';

/// Figma name -> dp, typed from `token-mapping.md`.
const _spacings = <String, double>{
  'spacing/0': 0,
  'spacing/2': 2,
  'spacing/4': 4,
  'spacing/8': 8,
  'spacing/12': 12,
  'spacing/16': 16,
  'spacing/20': 20,
  'spacing/24': 24,
  'spacing/32': 32,
  'spacing/40': 40,
  'spacing/48': 48,
  'spacing/64': 64,
};

/// Figma name -> corner radius in dp; `Full` is painted as a stadium.
const _corners = <String, double>{
  'Shape/Corner/None': 0,
  'Shape/Corner/Extra-small': 4,
  'Shape/Corner/Small': 8,
  'Shape/Corner/Medium': 12,
  'Shape/Corner/Large': 16,
  'Shape/Corner/Large-increased': 20,
  'Shape/Corner/Extra-large': 28,
  'Shape/Corner/Extra-large-increased': 32,
  'Shape/Corner/Extra-extra-large': 48,
  'Shape/Corner/Full': 1000,
};

void main() {
  List<String> namesOf(WidgetTester tester) => [
    for (final tile in tester.widgetList<TokenTile>(find.byType(TokenTile)))
      tile.figmaName,
  ];

  List<String> valuesOf(WidgetTester tester) => [
    for (final tile in tester.widgetList<TokenTile>(find.byType(TokenTile)))
      tile.value,
  ];

  testWidgets('spacing shows 12 steps and a bar as wide as each', (
    tester,
  ) async {
    await pumpPage(tester, const SpacingPage(), DsTheme.light());

    expect(_spacings, hasLength(12));
    expect(
      namesOf(tester),
      _spacings.keys.toList(),
    );
    for (final MapEntry(key: name, value: dp) in _spacings.entries) {
      expectToken(name, '${dp.round()} dp');

      final bar = find.descendant(
        of: tileOf(name),
        matching: find.byType(ColoredBox),
      );
      expect(tester.getSize(bar).width, dp, reason: name);
      expect(
        tester.widget<ColoredBox>(bar).color,
        const Color(0xFF5726D2),
        reason: name,
      );
    }
  });

  testWidgets('spacing lists exactly DsSpacing.values', (tester) async {
    await pumpPage(tester, const SpacingPage(), DsTheme.light());

    expect(valuesOf(tester), [
      for (final value in DsSpacing.values) '${value.round()} dp',
    ]);
  });

  testWidgets('shape shows 10 corners and paints each', (tester) async {
    await pumpPage(tester, const ShapePage(), DsTheme.light());

    expect(_corners, hasLength(10));
    expect(namesOf(tester), _corners.keys.toList());
    for (final MapEntry(key: name, value: dp) in _corners.entries) {
      expectToken(name, '${dp.round()} dp');

      final box = tester.widget<DecoratedBox>(
        find.descendant(of: tileOf(name), matching: find.byType(DecoratedBox)),
      );
      final decoration = box.decoration as ShapeDecoration;
      expect(
        decoration.shape,
        name == 'Shape/Corner/Full'
            ? const StadiumBorder()
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(dp)),
        reason: name,
      );
      expect(decoration.color, const Color(0xFFE6E6E6), reason: name);
    }
  });
}
