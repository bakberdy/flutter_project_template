import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/navigation/navigation_folder.dart';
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

  const families = {
    'Tabs': DsTabs,
    'NavigationItem': DsNavigationItem,
    'Breadcrumbs': DsBreadcrumbs,
    'Stepper': DsStepper,
    'StepIndicator': DsStepIndicator,
    'NavigationTab': DsNavigationTab,
  };

  List<WidgetbookComponent> components() => [
    ...?NavigationFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase);

  test('every navigation family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(NavigationFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Tabs'], hasLength(20));
    expect(useCases['NavigationItem'], NavigationFolder.itemVariants.keys);
    expect(useCases['Breadcrumbs'], ['Full', 'Collapsed']);
    expect(useCases['Stepper'], NavigationFolder.stepperVariants.keys);
    expect(useCases['StepIndicator'], ['1', '2', '3']);
    expect(useCases['NavigationTab'], ['Unselected', 'Selected']);
  });

  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: look, value: (appearance, layout))
        in NavigationFolder.tabsAppearances.entries)
      for (final MapEntry(key: active, value: index)
          in NavigationFolder.activeVariants.entries)
        'Tabs/$look $active': (tester, reason) {
          final tabs = first<DsTabs>(tester);
          expect(tabs.appearance, appearance, reason: reason);
          expect(tabs.layout, layout, reason: reason);
          expect(tabs.selectedIndex, index, reason: reason);
        },
    for (final MapEntry(key: name, value: (layout, selected))
        in NavigationFolder.itemVariants.entries)
      'NavigationItem/$name': (tester, reason) {
        final item = first<DsNavigationItem>(tester);
        expect(item.layout, layout, reason: reason);
        expect(item.selected, selected, reason: reason);
      },
    for (final MapEntry(key: name, value: layout)
        in NavigationFolder.breadcrumbsVariants.entries)
      'Breadcrumbs/$name': (tester, reason) => expect(
        first<DsBreadcrumbs>(tester).layout,
        layout,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: (orientation, current, error))
        in NavigationFolder.stepperVariants.entries)
      'Stepper/$name': (tester, reason) {
        final stepper = first<DsStepper>(tester);
        expect(stepper.orientation, orientation, reason: reason);
        expect(stepper.currentIndex, current, reason: reason);
        expect(stepper.hasError, error, reason: reason);
      },
    for (final MapEntry(key: name, value: current)
        in NavigationFolder.indicatorVariants.entries)
      'StepIndicator/$name': (tester, reason) => expect(
        first<DsStepIndicator>(tester).currentIndex,
        current,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: selected)
        in NavigationFolder.navigationTabVariants.entries)
      'NavigationTab/$name': (tester, reason) => expect(
        first<DsNavigationTab>(tester).selected,
        selected,
        reason: reason,
      ),
  };

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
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
        variants['${component.name}/${useCase.name}']?.call(tester, route);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('tabs and navigation items react to taps', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('Tabs', 'Primary Fixed First')}',
    );
    await tester.tap(find.text(NavigationFolder.tabLabels[1]));
    await tester.pump();
    expect(first<DsTabs>(tester).selectedIndex, 1);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '/?path=${path('NavigationItem', 'Vertical Unselected')}',
    );
    await tester.tap(find.text(NavigationFolder.itemLabel));
    await tester.pump();
    expect(first<DsNavigationItem>(tester).selected, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '/?path=${path('NavigationTab', 'Unselected')}',
    );
    await tester.tap(find.text(NavigationFolder.itemLabel));
    await tester.pump();
    expect(first<DsNavigationTab>(tester).selected, isTrue);
  });

  testWidgets('navigation tab shows the badge and can be disabled', (
    tester,
  ) async {
    final route = path('NavigationTab', 'Selected');
    await pumpCatalogue(tester, '/?path=$route&knobs={Show%20Badge:true}');
    expect(first<DsNavigationTab>(tester).badge, isNotNull);
    expect(
      find.descendant(
        of: find.byType(DsNavigationTab),
        matching: find.byType(DsBadge),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(tester, '/?path=$route&knobs={Enabled:false}');
    expect(first<DsNavigationTab>(tester).badge, isNull);
    expect(first<DsNavigationTab>(tester).onPressed, isNull);
    await tester.tap(find.text(NavigationFolder.itemLabel));
    await tester.pump();
    expect(first<DsNavigationTab>(tester).selected, isTrue);
  });
}
