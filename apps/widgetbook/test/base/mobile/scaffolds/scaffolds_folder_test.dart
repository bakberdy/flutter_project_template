import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/mobile/scaffolds/scaffolds_folder.dart';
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

  /// The component each use case renders (Compact Scrolled and Large
  /// Collapsing use the slivers).
  Type family(String component, String useCase) => switch ((
    component,
    useCase,
  )) {
    ('AppBar Compact', _) => DsSliverAppBar,
    ('AppBar Large', 'Collapsing') => DsSliverLargeAppBar,
    ('AppBar Large', _) => DsLargeAppBar,
    ('AppBar Modal', _) => DsModalAppBar,
    ('PageHeader', _) => DsPageHeader,
    _ => DsBottomActionBar,
  };

  List<WidgetbookComponent> components() => [
    ...?ScaffoldsFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => CatalogueTree.route(
    component,
    useCase,
    platforms: const [CatalogueTree.mobile],
  );

  test('every mobile scaffold family has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), ScaffoldsFolder.families);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['AppBar Compact'], ['Default', 'Scrolled']);
    expect(useCases['AppBar Large'], ['Default', 'Collapsing']);
    expect(useCases['AppBar Modal'], ['Default']);
    expect(useCases['PageHeader'], ['Large', 'Compact']);
    expect(
      useCases['BottomActionBar'],
      ScaffoldsFolder.bottomBarVariants.keys,
    );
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
          find.byType(family(component.name, useCase.name)),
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

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: (secondary, stacked))
        in ScaffoldsFolder.bottomBarVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('BottomActionBar', name)}');
      final bar = first<DsBottomActionBar>(tester);
      expect(bar.secondary != null, secondary, reason: name);
      expect(bar.stacked, stacked, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final name in ScaffoldsFolder.bottomBarVariants.keys) {
      await pumpCatalogue(tester, '/?path=${path('BottomActionBar', name)}');
      expect(first<DsBottomActionBar>(tester).safeArea, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
