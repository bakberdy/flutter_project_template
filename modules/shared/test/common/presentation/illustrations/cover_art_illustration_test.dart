import 'package:design_system/design_system.dart' hide Assets;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/gen/assets.gen.dart';
import 'package:shared/shared.dart';

import '../../../support/package_assets.dart';
import '../../../support/painted_colors.dart';

void main() {
  usePackageAssets();

  testWidgets('the cover art asset is bundled', (tester) async {
    final bytes = await tester.runAsync(
      () => rootBundle.load(const CoverArtIllustration().assetPath),
    );
    expect(bytes?.lengthInBytes, greaterThan(0));
    expect(Assets.media.coverMountains, startsWith('packages/shared/'));
  });

  test('every colour of the SVG is in the role table', () {
    final svg = assetFile(Assets.media.coverMountains).readAsStringSync();
    final colours =
        RegExp(
            '(?:fill|stroke)="([^"]*)"',
          ).allMatches(svg).map((match) => match.group(1) ?? '').toSet()
          ..remove('none');
    expect(colours, isNotEmpty);
    for (final value in colours) {
      expect(value, matches(RegExp(r'^#[0-9A-F]{6}$')));
      final argb = 0xFF000000 | int.parse(value.substring(1), radix: 16);
      expect(CoverArtColors.roles, contains(argb), reason: value);
    }
  });

  for (final (name, theme) in [
    ('light', DsTheme.light()),
    ('dark', DsTheme.dark()),
  ]) {
    testWidgets('maps every role to the $name theme and paints it', (
      tester,
    ) async {
      final boundaryKey = GlobalKey();
      late Map<int, Color> mapped;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: boundaryKey,
              child: SizedBox(
                width: 440,
                height: 200,
                child: Builder(
                  builder: (context) {
                    mapped = const CoverArtIllustration().colorsOf(context);
                    return const DsCoverArt(CoverArtIllustration());
                  },
                ),
              ),
            ),
          ),
        ),
      );
      final scheme = theme.colorScheme;
      final brand = theme.extension<DsBrandColors>()?.brand;
      expect(mapped, {
        0xFFC8C8C8: scheme.outlineVariant,
        0xFF5726D2: brand,
      });

      await settleSvg(tester);
      int rgb(Color color) => color.toARGB32() & 0xFFFFFF;
      final colors = await paintedColors(tester, boundaryKey);
      expect(colors, contains(rgb(scheme.surfaceContainer)));
      expect(colors, contains(rgb(scheme.outlineVariant)));
      if (brand != null) expect(colors, contains(rgb(brand)));
      if (theme.brightness == Brightness.dark) {
        expect(colors, isNot(contains(0xC8C8C8)));
      }
    });
  }
}
