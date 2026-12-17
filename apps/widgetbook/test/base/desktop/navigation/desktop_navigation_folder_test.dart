import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/desktop/navigation/desktop_navigation_folder.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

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

  Type family(String component) => switch (component) {
    'NavigationRail' => DsNavigationRail,
    _ => DsDesktopPagination,
  };

  List<WidgetbookComponent> components() => [
    ...DesktopNavigationFolder.components(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => CatalogueTree.route(
    component,
    useCase,
    platforms: const [CatalogueTree.desktop],
  );

  test('every desktop navigation family has its variants', () {
    final all = components();
    expect(
      all.map((component) => component.name),
      DesktopNavigationFolder.families,
    );
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(
      useCases['Pagination'],
      DesktopNavigationFolder.paginationVariants.keys,
    );
    expect(
      useCases['NavigationRail'],
      DesktopNavigationFolder.railVariants.keys,
    );
  });

  testWidgets('rail variants map to Alignment and react to taps', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: alignment)
        in DesktopNavigationFolder.railVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('NavigationRail', name)}');
      final rail = first<DsNavigationRail>(tester);
      expect(rail.alignment, alignment, reason: name);
      expect(rail.destinations, hasLength(4), reason: name);
      expect(rail.fabLabel, DesktopNavigationFolder.railFabLabel, reason: name);
      expect(rail.onMenuPressed, isNotNull, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(tester, '/?path=${path('NavigationRail', 'Top')}');
    await tester.tap(find.text('Профиль'));
    await tester.pump();
    expect(first<DsNavigationRail>(tester).selectedIndex, 3);
  });

  test('range and page count follow the page size', () {
    expect(DesktopNavigationFolder.pagesFor(4), 12);
    expect(DesktopNavigationFolder.pagesFor(100), 1);
    expect(DesktopNavigationFolder.range(0, 100), '1–48 из 48');
    expect(DesktopNavigationFolder.range(11, 25), '48–48 из 48');
  });

  testWidgets('a larger page size resets the page', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('Pagination', 'Last')}');
    await tester.tap(
      find.descendant(
        of: find.byType(DsDesktopPagination),
        matching: find.text('4'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('100').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final pagination = first<DsDesktopPagination>(tester);
    expect(pagination.pageCount, 1);
    expect(pagination.currentIndex, 0);
  });

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final route = path(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$route');
        expect(tester.takeException(), isNull, reason: route);
        expect(
          find.byType(family(component.name)),
          findsWidgets,
          reason: route,
        );
        expect(find.byType(ActionStage), findsOneWidget, reason: route);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: (index, loading))
        in DesktopNavigationFolder.paginationVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('Pagination', name)}');
      final pagination = first<DsDesktopPagination>(tester);
      expect(pagination.currentIndex, index, reason: name);
      expect(pagination.loading, loading, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('pagination reacts to taps', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('Pagination', 'First')}');
    await tester.tap(
      find.descendant(
        of: find.byType(DsDesktopPagination),
        matching: find.text('2'),
      ),
    );
    await tester.pump();
    expect(first<DsDesktopPagination>(tester).currentIndex, 1);
  });
}
