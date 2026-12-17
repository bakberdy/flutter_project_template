import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/desktop/layout/desktop_layout_folder.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DesignSystemWidgetbook(initialRoute: '$initialRoute&preview'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  String path(String component, String useCase) {
    final route = CatalogueTree.route(
      component,
      useCase,
      platforms: const [CatalogueTree.desktop],
    );
    return '/?path=$route';
  }

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('the layout families have their Figma variants', () {
    final components = {
      for (final component in DesktopLayoutFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(components.keys, DesktopLayoutFolder.families);
    expect(components['PageLayout'], DesktopLayoutFolder.pageVariants.keys);
    expect(components['SplitPane'], DesktopLayoutFolder.splitVariants.keys);
    expect(
      components['ResizablePanel'],
      DesktopLayoutFolder.panelVariants.keys,
    );
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: container)
        in DesktopLayoutFolder.pageVariants.entries) {
      await pumpCatalogue(tester, path('PageLayout', name));
      expect(tester.takeException(), isNull, reason: name);
      expect(first<DsPageLayout>(tester).container, container);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: ratio)
        in DesktopLayoutFolder.splitVariants.entries) {
      await pumpCatalogue(tester, path('SplitPane', name));
      expect(tester.takeException(), isNull, reason: name);
      expect(first<DsSplitPane>(tester).ratio, ratio);
      expect(find.byType(DsResizablePanel), findsNWidgets(2));
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: (expanded, edge))
        in DesktopLayoutFolder.panelVariants.entries) {
      await pumpCatalogue(tester, path('ResizablePanel', name));
      final panel = first<DsResizablePanel>(tester);
      expect(panel.expanded, expanded, reason: name);
      expect(panel.resizeEdge, edge, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('the panel use case toggles its expansion', (tester) async {
    await pumpCatalogue(tester, path('ResizablePanel', 'Expanded'));
    await tester.tap(find.text(DesktopLayoutFolder.panelTitle));
    await tester.pumpAndSettle();
    expect(first<DsResizablePanel>(tester).expanded, isFalse);
    expect(find.text(DesktopLayoutFolder.panelContent), findsNothing);
  });
}
