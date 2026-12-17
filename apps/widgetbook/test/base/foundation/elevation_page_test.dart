import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/elevation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_page.dart';

void main() {
  List<BoxShadow>? shadowsOf(WidgetTester tester, String figmaName) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: tileOf(figmaName),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).boxShadow;
  }

  testWidgets('lists levels 0-5 and the focus indicator', (tester) async {
    await pumpPage(tester, const ElevationPage(), DsTheme.light());

    expect(find.byType(TokenTile), findsNWidgets(7));
    expect(
      find.textContaining(RegExp(r'Elevation( Light| Dark)?/')),
      findsNWidgets(6),
    );
    expectToken('Elevation/0', 'none');
    expectToken(
      'M3/Elevation Light/1',
      '1 / 2 / 0 / 30 %  +  1 / 3 / 1 / 15 %',
    );
    expectToken(
      'M3/Elevation Light/2',
      '1 / 2 / 0 / 30 %  +  2 / 6 / 2 / 15 %',
    );
    expectToken(
      'M3/Elevation Light/3',
      '1 / 3 / 0 / 30 %  +  4 / 8 / 3 / 15 %',
    );
    expectToken(
      'M3/Elevation Light/4',
      '2 / 3 / 0 / 30 %  +  6 / 10 / 4 / 15 %',
    );
    expectToken(
      'M3/Elevation Light/5',
      '4 / 4 / 0 / 30 %  +  8 / 12 / 6 / 15 %',
    );
    expectToken('Focus/Indicator', '2 dp ring · offset 0');
  });

  testWidgets('paints the shadows of every level', (tester) async {
    // (y, blur, spread, opacity) of the two shadows, from token-mapping.md.
    const expected = <String, List<(double, double, double, double)>>{
      'M3/Elevation Light/1': [(1, 2, 0, 0.30), (1, 3, 1, 0.15)],
      'M3/Elevation Light/2': [(1, 2, 0, 0.30), (2, 6, 2, 0.15)],
      'M3/Elevation Light/3': [(1, 3, 0, 0.30), (4, 8, 3, 0.15)],
      'M3/Elevation Light/4': [(2, 3, 0, 0.30), (6, 10, 4, 0.15)],
      'M3/Elevation Light/5': [(4, 4, 0, 0.30), (8, 12, 6, 0.15)],
    };

    await pumpPage(tester, const ElevationPage(), DsTheme.light());

    expect(shadowsOf(tester, 'Elevation/0'), isEmpty);
    for (final MapEntry(key: name, value: shadows) in expected.entries) {
      final painted = shadowsOf(tester, name) ?? [];
      expect(painted, hasLength(2), reason: name);
      for (final (index, (y, blur, spread, opacity)) in shadows.indexed) {
        final shadow = painted[index];
        expect(shadow.offset, Offset(0, y), reason: name);
        expect(shadow.blurRadius, blur, reason: name);
        expect(shadow.spreadRadius, spread, reason: name);
        expect(shadow.color.a, closeTo(opacity, 0.001), reason: name);
        expect(
          shadow.color.withValues(alpha: 1),
          const Color(0xFF000000),
          reason: name,
        );
      }
    }
  });

  testWidgets('paints the focus ring in primary of the mode', (tester) async {
    BorderSide ring() {
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: tileOf('Focus/Indicator'),
          matching: find.byType(DecoratedBox),
        ),
      );
      final shape = (box.decoration as ShapeDecoration).shape;
      return (shape as RoundedRectangleBorder).side;
    }

    await pumpPage(tester, const ElevationPage(), DsTheme.light());
    expect(ring().width, 2);
    expect(ring().color, const Color(0xFF181818));

    await pumpPage(tester, const ElevationPage(), DsTheme.dark());
    await tester.pumpAndSettle();
    expect(ring().color, const Color(0xFFF5F5F5));
  });

  testWidgets('names the dark effect styles under the dark theme', (
    tester,
  ) async {
    await pumpPage(tester, const ElevationPage(), DsTheme.dark());

    expect(find.byType(TokenTile), findsNWidgets(7));
    expectToken('Elevation/0', 'none');
    expectToken('M3/Elevation Dark/1', '1 / 2 / 0 / 30 %  +  1 / 3 / 1 / 15 %');
    expectToken(
      'M3/Elevation Dark/5',
      '4 / 4 / 0 / 30 %  +  8 / 12 / 6 / 15 %',
    );
    expect(find.textContaining('Elevation Light'), findsNothing);
  });
}
