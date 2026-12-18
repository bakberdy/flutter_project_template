import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/icons_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/pump_page.dart';

void main() {
  usePackageAssets();

  ColorFilter? filterOf(WidgetTester tester, String figmaName) => tester
      .widget<SvgPicture>(
        find.descendant(
          of: tileOf(figmaName),
          matching: find.byType(SvgPicture),
        ),
      )
      .colorFilter;

  testWidgets('shows one tile per DsIcons value with its Figma name', (
    tester,
  ) async {
    await pumpPage(tester, const IconsPage(), DsTheme.light());

    expect(
      find.byType(TokenTile, skipOffstage: false),
      findsNWidgets(DsIcons.values.length),
    );
    expect(
      [
        for (final tile in tester.widgetList<TokenTile>(
          find.byType(TokenTile, skipOffstage: false),
        ))
          tile.figmaName,
      ],
      [for (final icon in DsIcons.values) icon.figmaName],
    );
    expectToken('Shared/Icon/Add', 'DsIcons.add');
    expectToken('Shared/Icon/Arrow Back', 'DsIcons.arrowBack');
    expectToken('Shared/Icon/Feed/Outline', 'DsIcons.feedOutline');

    final icon = tester.widget<DsIcon>(
      find.descendant(
        of: tileOf('Shared/Icon/Arrow Back'),
        matching: find.byType(DsIcon),
      ),
    );
    expect(icon.icon, DsIcons.arrowBack);
    expect(tester.getSize(find.byWidget(icon)), const Size(24, 24));
  });

  testWidgets('the glyphs take the on-surface color of the theme', (
    tester,
  ) async {
    await pumpPage(tester, const IconsPage(), DsTheme.light());
    expect(
      filterOf(tester, 'Shared/Icon/Add'),
      ColorFilter.mode(DsPalette.light.onSurface, BlendMode.srcIn),
    );

    await pumpPage(tester, const IconsPage(), DsTheme.dark());
    await tester.pumpAndSettle();
    expect(
      filterOf(tester, 'Shared/Icon/Add'),
      ColorFilter.mode(DsPalette.dark.onSurface, BlendMode.srcIn),
    );
  });

  testWidgets('a glyph loads from the design system package and paints', (
    tester,
  ) async {
    const icon = DsIcons.bookmarkFilled;
    final boundaryKey = GlobalKey();
    await pumpPage(
      tester,
      RepaintBoundary(key: boundaryKey, child: const IconsPage()),
      DsTheme.light(),
    );
    await tester.runAsync(
      () => SvgAssetLoader(
        icon.assetPath,
        packageName: DsIcons.package,
      ).loadBytes(null),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final glyph = find.descendant(
      of: tileOf(icon.figmaName),
      matching: find.byType(DsIcon),
    );
    await tester.ensureVisible(glyph);
    await tester.pumpAndSettle();
    final rect = tester.getRect(glyph);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      final width = image.width;
      image.dispose();
      return (data, width);
    });
    final (data, width) = bytes ?? (null, 0);
    if (data == null) fail('the page was not rasterized');

    // Pixels of the glyph square painted in on-surface.
    final glyphColor =
        ((DsPalette.light.onSurface.toARGB32() & 0xFFFFFF) << 8) | 0xFF;
    var painted = 0;
    for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
      for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
        if (data.getUint32((y * width + x) * 4) == glyphColor) {
          painted++;
        }
      }
    }
    expect(painted, greaterThan(0), reason: 'the glyph did not paint');
  });
}
