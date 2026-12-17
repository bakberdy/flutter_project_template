import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/desktop/data/desktop_data_folder.dart';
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
    'Table' => DsTable<DesktopSampleRow>,
    'FilterRow' => DsFilterRow,
    'TableRowMenu' => DsTableRowMenu,
    _ => DsTableHeader,
  };

  List<WidgetbookComponent> components() => [
    ...DesktopDataFolder.components(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => CatalogueTree.route(
    component,
    useCase,
    platforms: const [CatalogueTree.desktop],
  );

  test('every desktop data family has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), DesktopDataFolder.families);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Table'], DesktopDataFolder.tableVariants.keys);
    expect(useCases['TableHeader'], DesktopDataFolder.headerVariants);
    expect(useCases['FilterRow'], DesktopDataFolder.filterRowVariants.keys);
    expect(useCases['TableRowMenu'], DesktopDataFolder.rowMenuVariants.keys);
  });

  test('the selection label counts the rows', () {
    expect(DesktopDataFolder.selectedLabel(2), 'Выбрано: 2');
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
    for (final MapEntry(key: name, value: (loading, error, empty, some))
        in DesktopDataFolder.tableVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('Table', name)}');
      final table = first<DsTable<DesktopSampleRow>>(tester);
      expect(table.loading, loading, reason: name);
      expect(table.error != null, error, reason: name);
      expect(table.rows.isEmpty, empty, reason: name);
      expect(table.selected?.isNotEmpty, some, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('table selection reacts to taps', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('Table', 'Data')}');
    await tester.tap(find.bySemanticsLabel('Select all rows'));
    await tester.pump();
    expect(
      first<DsTable<DesktopSampleRow>>(tester).selected,
      hasLength(DesktopDataFolder.rows.length),
    );
  });
}
