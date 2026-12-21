import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/mobile/navigation/mobile_navigation_folder.dart';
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

  const families = {
    'Pagination': DsPagination,
    'NavigationRail': DsNavigationRail,
  };

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => CatalogueTree.route(
    component,
    useCase,
    platforms: const [CatalogueTree.mobile],
  );

  test('every mobile navigation family has its variants', () {
    final all = MobileNavigationFolder.components();
    expect(all.map((component) => component.name), families.keys);
    expect(MobileNavigationFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(
      useCases['Pagination'],
      MobileNavigationFolder.paginationVariants.keys,
    );
    expect(
      useCases['NavigationRail'],
      MobileNavigationFolder.railVariants.keys,
    );
  });

  testWidgets('rail variants select their destination', (tester) async {
    for (final MapEntry(key: name, value: index)
        in MobileNavigationFolder.railVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('NavigationRail', name)}');
      expect(
        first<DsNavigationRail>(tester).selectedIndex,
        index,
        reason: name,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in MobileNavigationFolder.components()) {
      for (final useCase in component.useCases) {
        final route = path(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$route');

        expect(tester.takeException(), isNull, reason: route);
        expect(
          find.byType(families[component.name] ?? Never),
          findsWidgets,
          reason: route,
        );
        expect(
          tester.widget<ActionStage>(find.byType(ActionStage)).width,
          DsSize.referenceWidthMobile,
          reason: route,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('pagination variants map to the component properties', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: (index, loading))
        in MobileNavigationFolder.paginationVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('Pagination', name)}');
      final pagination = first<DsPagination>(tester);
      expect(pagination.currentIndex, index, reason: name);
      expect(pagination.loading, loading, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('pagination reacts to taps', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('Pagination', 'First')}');
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is DsIconButton && widget.icon == DsIcons.arrowForward,
      ),
    );
    await tester.pump();
    expect(first<DsPagination>(tester).currentIndex, 1);
  });
}
