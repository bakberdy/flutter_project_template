import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/gen/assets.gen.dart';
import 'package:shared/shared.dart';

import '../../../support/package_assets.dart';
import '../../../support/painted_colors.dart';

void main() {
  usePackageAssets();

  test('every colour of the SVG is in the role table', () {
    final svg = assetFile(Assets.media.authHero).readAsStringSync();
    final colours =
        RegExp(
            '(?:fill|stroke)="([^"]*)"',
          ).allMatches(svg).map((match) => match.group(1) ?? '').toSet()
          ..remove('none');
    expect(colours, hasLength(AuthHeroColors.roles.length));
    for (final value in colours) {
      expect(value, matches(RegExp(r'^#[0-9A-F]{6}$')));
      final argb = 0xFF000000 | int.parse(value.substring(1), radix: 16);
      expect(AuthHeroColors.roles, contains(argb), reason: value);
    }
  });

  for (final (name, theme) in [
    ('light', DsTheme.light()),
    ('dark', DsTheme.dark()),
  ]) {
    testWidgets('maps every role to the $name theme', (tester) async {
      late Map<int, Color> colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              colors = const AuthHeroIllustration().colorsOf(context);
              return const SizedBox();
            },
          ),
        ),
      );
      final scheme = theme.colorScheme;
      expect(colors, {
        0xFF5726D2: theme.extension<DsBrandColors>()?.brand,
        0xFFFFB84D: scheme.tertiaryContainer,
        0xFF1D1D1D: scheme.onSurface,
        0xFFFAFAFA: scheme.surface,
        0xFFFFFFFF: scheme.onPrimary,
      });
    });
  }

  test('the art points at the bundled SVG of this package', () {
    expect(const AuthHeroIllustration().assetPath, Assets.media.authHero);
    expect(Assets.media.authHero, startsWith('packages/shared/'));
  });

  testWidgets('dark theme paints its own role colours', (tester) async {
    final boundaryKey = GlobalKey();
    final theme = DsTheme.dark();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: boundaryKey,
            child: const SizedBox(
              width: 392,
              child: DsAuthHeroArt(AuthHeroIllustration()),
            ),
          ),
        ),
      ),
    );
    await settleSvg(tester);
    final colours = await paintedColors(tester, boundaryKey);
    int rgb(Color color) => color.toARGB32() & 0xFFFFFF;
    final scheme = theme.colorScheme;
    expect(colours, contains(rgb(scheme.onSurface)));
    expect(colours, contains(rgb(scheme.tertiaryContainer)));
    // The light `Tertiary Container` of the file is gone.
    expect(colours, isNot(contains(0xFFB84D)));
  });
}
