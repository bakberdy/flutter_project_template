import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_folder.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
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

  /// The family components with the widget type each use case shows.
  const families = {
    'Checkbox': DsCheckbox,
    'Radio': DsRadio<int?>,
    'Switch': DsSwitch,
    'Chip/Filter': DsFilterChip,
    'Chip/Choice': DsChoiceChip,
    'Chip/Assist': DsAssistChip,
    'Chip/Input': DsInputChip,
    'SegmentedControl': DsSegmentedControl,
    'FilterGroup': DsFilterGroup,
  };

  List<WidgetbookComponent> components() => [
    ...?SelectionFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every selection family of the component catalog has use cases', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(SelectionFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Checkbox'], ['Unchecked', 'Checked', 'Indeterminate']);
    expect(useCases['Radio'], ['Unselected', 'Selected']);
    expect(useCases['Switch'], ['Off', 'On']);
    expect(useCases['Chip/Filter'], ['Unselected', 'Selected']);
    expect(useCases['Chip/Choice'], ['Unselected', 'Selected']);
    expect(useCases['Chip/Assist'], ['Enabled', 'Disabled']);
    expect(useCases['Chip/Input'], ['Enabled', 'Disabled']);
    expect(useCases['SegmentedControl'], [
      'First',
      'Second',
      'Third',
      'Fourth',
      'Fifth',
    ]);
    expect(useCases['FilterGroup'], ['Default']);
  });

  /// Checks that each use case renders its Figma variant.
  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: name, value: selection)
        in SelectionFolder.checkboxVariants.entries)
      'Checkbox/$name': (tester, reason) => expect(
        first<DsCheckbox>(tester).selection,
        selection,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: selected)
        in SelectionFolder.selectionVariants.entries) ...{
      'Radio/$name': (tester, reason) => expect(
        first<DsRadioGroup<int?>>(tester).groupValue == 0,
        selected,
        reason: reason,
      ),
      'Chip/Filter/$name': (tester, reason) => expect(
        first<DsFilterChip>(tester).selected,
        selected,
        reason: reason,
      ),
      'Chip/Choice/$name': (tester, reason) => expect(
        first<DsChoiceChip>(tester).selected,
        selected,
        reason: reason,
      ),
    },
    for (final MapEntry(key: name, value: on)
        in SelectionFolder.switchVariants.entries)
      'Switch/$name': (tester, reason) =>
          expect(first<DsSwitch>(tester).selected, on, reason: reason),
    for (final MapEntry(key: name, value: enabled)
        in SelectionFolder.availabilityVariants.entries) ...{
      'Chip/Assist/$name': (tester, reason) => expect(
        first<DsAssistChip>(tester).enabled,
        enabled,
        reason: reason,
      ),
      'Chip/Input/$name': (tester, reason) => expect(
        first<DsInputChip>(tester).enabled,
        enabled,
        reason: reason,
      ),
    },
    for (final MapEntry(key: name, value: active)
        in SelectionFolder.segmentedVariants.entries)
      'SegmentedControl/$name': (tester, reason) {
        final control = first<DsSegmentedControl>(tester);
        expect(control.selectedIndex, active, reason: reason);
        expect(control.segments.length, greaterThan(active), reason: reason);
      },
  };

  testWidgets('every use case renders its selection component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = CatalogueTree.route(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$path');

        expect(tester.takeException(), isNull, reason: path);
        expect(
          find.byType(families[component.name] ?? Never),
          findsWidgets,
          reason: path,
        );
        expect(
          tester.widget<ActionStage>(find.byType(ActionStage)).width,
          DsSize.referenceWidthMobile,
          reason: path,
        );
        variants['${component.name}/${useCase.name}']?.call(tester, path);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('a use case reacts to taps and follows a new variant', (
    tester,
  ) async {
    Widget host(bool initial) => MaterialApp(
      theme: DsTheme.light(),
      home: Material(
        child: SelectionValueHost<bool>(
          initialValue: initial,
          builder: (context, value, onChanged) => DsSwitch(
            selected: value,
            semanticLabel: 'Switch',
            onChanged: onChanged,
          ),
        ),
      ),
    );
    await tester.pumpWidget(host(false));
    await tester.tap(find.byType(DsSwitch));
    await tester.pump();
    expect(tester.widget<DsSwitch>(find.byType(DsSwitch)).selected, true);
    await tester.pumpWidget(host(true));
    await tester.pumpWidget(host(false));
    expect(
      tester.widget<DsSwitch>(find.byType(DsSwitch)).selected,
      false,
    );
  });
}
