import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/expected_tokens.dart';

Future<BuildContext> _pump(WidgetTester tester, ThemeData theme) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return captured;
}

void main() {
  final modes = <String, (ThemeData, Color, Color)>{
    'light': (
      DsTheme.light(),
      expectedLightColor('primary'),
      expectedLightColor('onSurface'),
    ),
    'dark': (
      DsTheme.dark(),
      expectedDarkColor('primary'),
      expectedDarkColor('onSurface'),
    ),
  };

  for (final MapEntry(key: mode, value: (theme, primary, onSurface))
      in modes.entries) {
    testWidgets('accessors read the $mode theme', (tester) async {
      final context = await _pump(tester, theme);

      expect(context.dsColors.primary, primary);
      final brand = mode == 'light' ? DsBrandColors.light : DsBrandColors.dark;
      expect(context.dsBrand, brand);
      expect(context.dsText.bodyLarge?.fontSize, 16);
      expect(context.dsText.bodyLarge?.color, onSurface);
      expect(context.dsTextEmphasized.bodyLarge.fontWeight, FontWeight.w500);
      expect(context.dsTextEmphasized.bodyLarge.color, onSurface);
      expect(
        context.dsElevations.focusIndicator,
        BorderSide(color: primary, width: 2),
      );
      expect(
        context.dsElevations.focusIndicator.strokeAlign,
        BorderSide.strokeAlignInside,
      );
    });
  }

  testWidgets('dsAssets exposes the country flags', (tester) async {
    final context = await _pump(tester, DsTheme.light());

    expect(
      context.dsAssets.icons.countryFlags.kazakhstan.path,
      'assets/icons/country_flags/kazakhstan.png',
    );
    expect(context.dsAssets.icons.countryFlags.values, hasLength(4));
  });

  testWidgets('a missing extension throws a StateError naming it', (
    tester,
  ) async {
    final context = await _pump(tester, ThemeData());

    expect(
      () => context.dsBrand,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('DsBrandColors'),
        ),
      ),
    );
    expect(
      () => context.dsTextEmphasized,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('DsEmphasizedTextTheme'),
        ),
      ),
    );
    expect(
      () => context.dsElevations,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('DsElevations'),
        ),
      ),
    );
    expect(context.dsColors, isA<ColorScheme>());
    expect(context.dsText, isA<TextTheme>());
  });
}
