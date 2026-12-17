import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/palette_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_page.dart';

/// Figma name -> (light hex, dark hex), typed from `token-mapping.md`.
const _expected = <String, (String, String)>{
  'Schemes/Primary': ('#181818', '#F5F5F5'),
  'Schemes/On Primary': ('#FFFFFF', '#181818'),
  'Schemes/Primary Container': ('#E6E6E6', '#333333'),
  'Schemes/On Primary Container': ('#181818', '#F5F5F5'),
  'Schemes/Secondary': ('#525252', '#C2C2C2'),
  'Schemes/On Secondary': ('#FFFFFF', '#181818'),
  'Schemes/Secondary Container': ('#EEEEEE', '#2F2F2F'),
  'Schemes/On Secondary Container': ('#232323', '#EEEEEE'),
  'Schemes/Tertiary': ('#825500', '#C5C5C5'),
  'Schemes/On Tertiary': ('#FFFFFF', '#303030'),
  'Schemes/Tertiary Container': ('#FFB84D', '#444444'),
  'Schemes/On Tertiary Container': ('#525252', '#E2E2E2'),
  'Schemes/Error': ('#BA1A1A', '#F2B8B5'),
  'Schemes/On Error': ('#FFFFFF', '#601410'),
  'Schemes/Error Container': ('#FFDAD6', '#8C1D18'),
  'Schemes/On Error Container': ('#93000A', '#F9DEDC'),
  'Schemes/Background': ('#FAFAFA', '#121212'),
  'Schemes/On Background': ('#1D1D1D', '#E6E6E6'),
  'Schemes/Surface': ('#FAFAFA', '#121212'),
  'Schemes/On Surface': ('#1D1D1D', '#E6E6E6'),
  'Schemes/Surface Variant': ('#E6E6E6', '#494949'),
  'Schemes/On Surface Variant': ('#4A4A4A', '#C7C7C7'),
  'Schemes/Outline': ('#7B7B7B', '#929292'),
  'Schemes/Outline Variant': ('#C8C8C8', '#494949'),
  'Schemes/Inverse Surface': ('#303030', '#E6E6E6'),
  'Schemes/Inverse On Surface': ('#F4F4F4', '#303030'),
  'Schemes/Inverse Primary': ('#E5E5E5', '#232323'),
  'Schemes/Surface Tint': ('#181818', '#F5F5F5'),
  'Schemes/Shadow': ('#000000', '#000000'),
  'Schemes/Scrim': ('#000000', '#000000'),
  'Schemes/Surface Dim': ('#DADADA', '#121212'),
  'Schemes/Surface Bright': ('#FAFAFA', '#3A3A3A'),
  'Schemes/Surface Container Lowest': ('#FFFFFF', '#0D0D0D'),
  'Schemes/Surface Container Low': ('#F7F7F7', '#1A1A1A'),
  'Schemes/Surface Container': ('#F2F2F2', '#202020'),
  'Schemes/Surface Container High': ('#ECECEC', '#2A2A2A'),
  'Schemes/Surface Container Highest': ('#E6E6E6', '#353535'),
  'Schemes/Primary Fixed': ('#E6E6E6', '#E6E6E6'),
  'Schemes/Primary Fixed Dim': ('#C8C8C8', '#C8C8C8'),
  'Schemes/On Primary Fixed': ('#1C1C1C', '#1B1B1B'),
  'Schemes/On Primary Fixed Variant': ('#474747', '#474747'),
  'Schemes/Secondary Fixed': ('#E6E6E6', '#E6E6E6'),
  'Schemes/Secondary Fixed Dim': ('#C8C8C8', '#C8C8C8'),
  'Schemes/On Secondary Fixed': ('#1C1C1C', '#1C1C1C'),
  'Schemes/On Secondary Fixed Variant': ('#474747', '#474747'),
  'Schemes/Tertiary Fixed': ('#FFDDB3', '#E1E1E1'),
  'Schemes/Tertiary Fixed Dim': ('#FFB951', '#C5C5C5'),
  'Schemes/On Tertiary Fixed': ('#1B1B1B', '#1C1C1C'),
  'Schemes/On Tertiary Fixed Variant': ('#464646', '#474747'),
  'Schemes/Brand': ('#5726D2', '#B69DF8'),
  'Schemes/On Brand': ('#FFFFFF', '#181818'),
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
