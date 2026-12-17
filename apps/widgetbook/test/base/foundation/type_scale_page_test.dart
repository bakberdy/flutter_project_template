import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:design_system_widgetbook/src/base/foundation/type_scale_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_page.dart';

typedef _Style = ({
  String text,
  double size,
  double lineHeight,
  int weight,
  double spacing,
});

/// Figma name -> displayed value and style numbers, typed from
/// `token-mapping.md`.
const _expected = <String, _Style>{
  'M3/display/large': (
    text: '57/64 · 400',
    size: 57,
    lineHeight: 64,
    weight: 400,
    spacing: -0.25,
  ),
  'M3/display/medium': (
    text: '45/52 · 400',
    size: 45,
    lineHeight: 52,
    weight: 400,
    spacing: 0,
  ),
  'M3/display/small': (
    text: '36/44 · 400',
    size: 36,
    lineHeight: 44,
    weight: 400,
    spacing: 0,
  ),
  'M3/headline/large': (
    text: '32/40 · 400',
    size: 32,
    lineHeight: 40,
    weight: 400,
    spacing: 0,
  ),
  'M3/headline/medium': (
    text: '28/36 · 400',
    size: 28,
    lineHeight: 36,
    weight: 400,
    spacing: 0,
  ),
  'M3/headline/small': (
    text: '24/32 · 400',
    size: 24,
    lineHeight: 32,
    weight: 400,
    spacing: 0,
  ),
  'M3/title/large': (
    text: '22/28 · 400',
    size: 22,
    lineHeight: 28,
    weight: 400,
    spacing: 0,
  ),
  'M3/title/medium': (
    text: '16/24 · 500',
    size: 16,
    lineHeight: 24,
    weight: 500,
    spacing: 0.15,
  ),
  'M3/title/small': (
    text: '14/20 · 500',
    size: 14,
    lineHeight: 20,
    weight: 500,
    spacing: 0.1,
  ),
  'M3/label/large': (
    text: '14/20 · 500',
    size: 14,
    lineHeight: 20,
    weight: 500,
    spacing: 0.1,
  ),
  'M3/label/medium': (
    text: '12/16 · 500',
    size: 12,
    lineHeight: 16,
    weight: 500,
    spacing: 0.5,
  ),
  'M3/label/small': (
    text: '11/16 · 500',
    size: 11,
    lineHeight: 16,
    weight: 500,
    spacing: 0.5,
  ),
  'M3/body/large': (
    text: '16/24 · 400',
    size: 16,
    lineHeight: 24,
    weight: 400,
    spacing: 0.5,
  ),
  'M3/body/medium': (
    text: '14/20 · 400',
    size: 14,
    lineHeight: 20,
    weight: 400,
    spacing: 0.25,
  ),
  'M3/body/small': (
    text: '12/16 · 400',
    size: 12,
    lineHeight: 16,
    weight: 400,
    spacing: 0.4,
  ),
  'M3/display/large-emphasized': (
    text: '57/64 · 500',
    size: 57,
    lineHeight: 64,
    weight: 500,
    spacing: -0.25,
  ),
  'M3/display/medium-emphasized': (
    text: '45/52 · 500',
    size: 45,
    lineHeight: 52,
    weight: 500,
    spacing: 0,
  ),
  'M3/display/small-emphasized': (
    text: '36/44 · 500',
    size: 36,
    lineHeight: 44,
    weight: 500,
    spacing: 0,
  ),
  'M3/headline/large-emphasized': (
    text: '32/40 · 500',
    size: 32,
    lineHeight: 40,
    weight: 500,
    spacing: 0,
  ),
  'M3/headline/medium-emphasized': (
    text: '28/36 · 500',
    size: 28,
    lineHeight: 36,
    weight: 500,
    spacing: 0,
  ),
  'M3/headline/small-emphasized': (
    text: '24/32 · 500',
    size: 24,
    lineHeight: 32,
    weight: 500,
    spacing: 0,
  ),
  'M3/title/large-emphasized': (
    text: '22/28 · 500',
    size: 22,
    lineHeight: 28,
    weight: 500,
    spacing: 0,
  ),
  'M3/title/medium-emphasized': (
    text: '16/24 · 600',
    size: 16,
    lineHeight: 24,
    weight: 600,
    spacing: 0.15,
  ),
  'M3/title/small-emphasized': (
    text: '14/20 · 600',
    size: 14,
    lineHeight: 20,
    weight: 600,
    spacing: 0.1,
  ),
  'M3/label/large-emphasized': (
    text: '14/20 · 600',
    size: 14,
    lineHeight: 20,
    weight: 600,
    spacing: 0.1,
  ),
  'M3/label/medium-emphasized': (
    text: '12/16 · 600',
    size: 12,
    lineHeight: 16,
    weight: 600,
    spacing: 0.5,
  ),
  'M3/label/small-emphasized': (
    text: '11/16 · 600',
    size: 11,
    lineHeight: 16,
    weight: 600,
    spacing: 0.5,
  ),
  'M3/body/large-emphasized': (
    text: '16/24 · 500',
    size: 16,
    lineHeight: 24,
    weight: 500,
    spacing: 0.5,
  ),
  'M3/body/medium-emphasized': (
    text: '14/20 · 500',
    size: 14,
    lineHeight: 20,
    weight: 500,
    spacing: 0.25,
  ),
  'M3/body/small-emphasized': (
    text: '12/16 · 500',
    size: 12,
    lineHeight: 16,
    weight: 500,
    spacing: 0.4,
  ),
};

void main() {
  TextStyle? sampleStyleOf(WidgetTester tester, String figmaName) => tester
      .widget<Text>(
        find.descendant(
          of: tileOf(figmaName),
          matching: find.text('Meet people offline in Almaty'),
        ),
      )
      .style;

  test('the expected table holds 15 base and 15 emphasized styles', () {
    expect(_expected, hasLength(30));
    expect(
      _expected.keys.where((name) => name.endsWith('-emphasized')),
      hasLength(15),
    );
  });

  testWidgets('lists the 30 names in order', (tester) async {
    await pumpPage(tester, const TypeScalePage(), DsTheme.light());

    final names = tester
        .widgetList<TokenTile>(find.byType(TokenTile))
        .map((tile) => tile.figmaName)
        .toList();
    expect(names, _expected.keys.toList());
  });

  for (final (mode, theme, color) in [
    ('light', DsTheme.light(), const Color(0xFF1D1D1D)),
    ('dark', DsTheme.dark(), const Color(0xFFE6E6E6)),
  ]) {
    testWidgets('every row shows its value and renders its own style, $mode', (
      tester,
    ) async {
      await pumpPage(tester, const TypeScalePage(), theme);

      for (final MapEntry(key: name, value: style) in _expected.entries) {
        expectToken(name, style.text);

        final sample = sampleStyleOf(tester, name);
        expect(sample?.fontSize, style.size, reason: name);
        expect(
          (sample?.height ?? 0) * style.size,
          closeTo(style.lineHeight, 0.001),
          reason: name,
        );
        expect(sample?.fontWeight?.value, style.weight, reason: name);
        expect(sample?.letterSpacing, style.spacing, reason: name);
        expect(sample?.color, color, reason: name);
      }
    });
  }
}
