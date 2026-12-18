import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/palette_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/design_tokens.dart';
import '../../support/pump_page.dart';

/// The token names in the order of the page.
const _names = <String>[
  'Schemes/Primary',
  'Schemes/On Primary',
  'Schemes/Primary Container',
  'Schemes/On Primary Container',
  'Schemes/Secondary',
  'Schemes/On Secondary',
  'Schemes/Secondary Container',
  'Schemes/On Secondary Container',
  'Schemes/Tertiary',
  'Schemes/On Tertiary',
  'Schemes/Tertiary Container',
  'Schemes/On Tertiary Container',
  'Schemes/Error',
  'Schemes/On Error',
  'Schemes/Error Container',
  'Schemes/On Error Container',
  'Schemes/Background',
  'Schemes/On Background',
  'Schemes/Surface',
  'Schemes/On Surface',
  'Schemes/Surface Variant',
  'Schemes/On Surface Variant',
  'Schemes/Outline',
  'Schemes/Outline Variant',
  'Schemes/Inverse Surface',
  'Schemes/Inverse On Surface',
  'Schemes/Inverse Primary',
  'Schemes/Surface Tint',
  'Schemes/Shadow',
  'Schemes/Scrim',
  'Schemes/Surface Dim',
  'Schemes/Surface Bright',
  'Schemes/Surface Container Lowest',
  'Schemes/Surface Container Low',
  'Schemes/Surface Container',
  'Schemes/Surface Container High',
  'Schemes/Surface Container Highest',
  'Schemes/Primary Fixed',
  'Schemes/Primary Fixed Dim',
  'Schemes/On Primary Fixed',
  'Schemes/On Primary Fixed Variant',
  'Schemes/Secondary Fixed',
  'Schemes/Secondary Fixed Dim',
  'Schemes/On Secondary Fixed',
  'Schemes/On Secondary Fixed Variant',
  'Schemes/Tertiary Fixed',
  'Schemes/Tertiary Fixed Dim',
  'Schemes/On Tertiary Fixed',
  'Schemes/On Tertiary Fixed Variant',
  'Schemes/Brand',
  'Schemes/On Brand',
];

/// Token name -> (light hex, dark hex), read from the colour export.
final _expected = <String, (String, String)>{
  for (final name in _names)
    name: (schemeHex('Light', name), schemeHex('Dark', name)),
};

void main() {
  Color colorOf(String hex) =>
      Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

  Color? swatchOf(WidgetTester tester, String figmaName) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: tileOf(figmaName),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).color;
  }

  test('the expected table holds 49 Schemes roles and the brand pair', () {
    expect(_expected, hasLength(51));
    expect(_expected.keys.where((name) => name.contains('Brand')), [
      'Schemes/Brand',
      'Schemes/On Brand',
    ]);
  });

  testWidgets('lists the 51 names in order', (tester) async {
    await pumpPage(tester, const PalettePage(), DsTheme.light());

    final names = tester
        .widgetList<TokenTile>(find.byType(TokenTile))
        .map((tile) => tile.figmaName)
        .toList();
    expect(names, _expected.keys.toList());
  });

  testWidgets('every row shows and paints its light value', (tester) async {
    await pumpPage(tester, const PalettePage(), DsTheme.light());

    expect(find.byType(TokenTile), findsNWidgets(51));
    for (final MapEntry(key: name, value: (light, _)) in _expected.entries) {
      expectToken(name, light);
      expect(swatchOf(tester, name), colorOf(light), reason: name);
    }
  });

  testWidgets('every row shows and paints its dark value', (tester) async {
    await pumpPage(tester, const PalettePage(), DsTheme.dark());

    expect(find.byType(TokenTile), findsNWidgets(51));
    for (final MapEntry(key: name, value: (_, dark)) in _expected.entries) {
      expectToken(name, dark);
      expect(swatchOf(tester, name), colorOf(dark), reason: name);
    }
  });
}
