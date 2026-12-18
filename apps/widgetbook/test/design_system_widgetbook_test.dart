import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/foundation/elevation_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/icons_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/palette_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/shape_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/spacing_page.dart';
import 'package:design_system_widgetbook/src/base/foundation/token_tile.dart';
import 'package:design_system_widgetbook/src/base/foundation/type_scale_page.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/design_tokens.dart';
import 'support/pump_page.dart';

void main() {
  Future<void> pumpCatalogue(
    WidgetTester tester, {
    String initialRoute = '/',
  }) async {
    // Widgetbook's own panel layout (navigation tree and addon panels
    // beside the use case) needs a wide window.
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DesignSystemWidgetbook(initialRoute: initialRoute));
    await tester.pumpAndSettle();
  }

  Brightness brightnessOf(WidgetTester tester, Type page) =>
      tester.element(find.byType(page)).dsColors.brightness;

  testWidgets('navigation lists the six foundation pages', (tester) async {
    await pumpCatalogue(tester);

    expect(find.text(CatalogueTree.base), findsOneWidget);
    expect(find.text(CatalogueTree.foundation), findsOneWidget);
    expect(find.text('Palette'), findsOneWidget);
    expect(find.text('Type scale'), findsOneWidget);
    expect(find.text('Spacing'), findsOneWidget);
    expect(find.text('Shape'), findsOneWidget);
    expect(find.text('Elevation'), findsOneWidget);
    expect(find.text('Icons'), findsOneWidget);
    expect(find.byType(TokenTile), findsNothing);
  });

  testWidgets('a page opens from the navigation under the light theme', (
    tester,
  ) async {
    await pumpCatalogue(tester);

    await tester.tap(find.text('Palette'));
    await tester.pumpAndSettle();

    expect(find.byType(PalettePage), findsOneWidget);
    expect(find.byType(TokenTile), findsNWidgets(51));
    expect(brightnessOf(tester, PalettePage), Brightness.light);
    expectToken('Schemes/Primary', hexOf(DsPalette.light.primary));
    expectToken('Schemes/Surface', hexOf(DsPalette.light.surface));
  });

  testWidgets('every page has its own route', (tester) async {
    final pages = {
      CatalogueTree.pageRoute(PalettePage.name): (PalettePage, 51),
      CatalogueTree.pageRoute(TypeScalePage.name): (TypeScalePage, 30),
      CatalogueTree.pageRoute(SpacingPage.name): (SpacingPage, 12),
      CatalogueTree.pageRoute(ShapePage.name): (ShapePage, 10),
      CatalogueTree.pageRoute(ElevationPage.name): (ElevationPage, 7),
      CatalogueTree.pageRoute(IconsPage.name): (
        IconsPage,
        DsIcons.values.length,
      ),
    };

    for (final MapEntry(key: path, value: (page, tiles)) in pages.entries) {
      await pumpCatalogue(tester, initialRoute: '/?path=$path');

      expect(find.byType(page), findsOneWidget, reason: path);
      expect(find.byType(TokenTile), findsNWidgets(tiles), reason: path);
      expect(brightnessOf(tester, page), Brightness.light, reason: path);

      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('selecting Dark in the theme addon renders the dark theme', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      initialRoute: '/?path=${CatalogueTree.pageRoute(PalettePage.name)}',
    );
    expectToken('Schemes/Primary', hexOf(DsPalette.light.primary));

    await tester.tap(find.text('Addons'));
    await tester.pumpAndSettle();
    // The theme dropdown shows its value in more than one widget.
    await tester.tap(find.text('Light').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();

    expect(brightnessOf(tester, PalettePage), Brightness.dark);
    expect(find.byType(TokenTile), findsNWidgets(51));
    expectToken('Schemes/Primary', hexOf(DsPalette.dark.primary));
    expectToken('Schemes/Surface', hexOf(DsPalette.dark.surface));
    expectToken('Schemes/Background', hexOf(DsPalette.dark.background));
    expectToken('Schemes/Brand', hexOf(DsPalette.dark.brand));

    final surface = tester.widget<Material>(
      find
          .ancestor(
            of: find.byType(PalettePage),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(surface.color, DsPalette.dark.surface);
  });

  testWidgets('the theme addon state is part of the route', (tester) async {
    await pumpCatalogue(
      tester,
      initialRoute:
          '/?path=${CatalogueTree.pageRoute(ElevationPage.name)}'
          '&theme={name:Dark}',
    );

    expect(brightnessOf(tester, ElevationPage), Brightness.dark);
    expectToken('M3/Elevation Dark/1', '1 / 2 / 0 / 30 %  +  1 / 3 / 1 / 15 %');
  });
}
