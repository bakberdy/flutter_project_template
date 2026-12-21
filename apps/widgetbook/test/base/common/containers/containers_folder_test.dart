import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/containers/containers_folder.dart';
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
    'Container': DsContainer,
    'Card': DsCard,
    'Divider': DsDivider,
    'Callout': DsCallout,
    'SectionHeader': DsSectionHeader,
    'ContentWidth': DsContentWidth,
  };

  List<WidgetbookComponent> components() => [
    ...?ContainersFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every container family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(ContainersFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Container'], ['Filled', 'Outlined', 'Elevated']);
    expect(useCases['Card'], ['Filled', 'Outlined', 'Elevated']);
    expect(useCases['Divider'], ['None', 'Start', 'Both']);
    expect(useCases['Callout'], [
      'Compact Filled',
      'Compact Outlined',
      'Large Filled',
      'Large Outlined',
    ]);
    expect(useCases['SectionHeader'], ['Default']);
    expect(useCases['ContentWidth'], ['Page', 'Form']);
  });

  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: name, value: appearance)
        in ContainersFolder.appearanceVariants.entries) ...{
      'Container/$name': (tester, reason) => expect(
        first<DsContainer>(tester).appearance,
        appearance,
        reason: reason,
      ),
      'Card/$name': (tester, reason) => expect(
        first<DsCard>(tester).appearance,
        appearance,
        reason: reason,
      ),
    },
    for (final MapEntry(key: name, value: maxWidth)
        in ContainersFolder.contentWidthVariants.entries)
      'ContentWidth/$name': (tester, reason) => expect(
        first<DsContentWidth>(tester).maxWidth,
        maxWidth,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: inset)
        in ContainersFolder.dividerVariants.entries)
      'Divider/$name': (tester, reason) =>
          expect(first<DsDivider>(tester).inset, inset, reason: reason),
    for (final MapEntry(key: name, value: (size, appearance))
        in ContainersFolder.calloutVariants.entries)
      'Callout/$name': (tester, reason) {
        final callout = first<DsCallout>(tester);
        expect(callout.size, size, reason: reason);
        expect(callout.appearance, appearance, reason: reason);
      },
  };

  testWidgets('every use case renders its component in a stage', (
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

  testWidgets('the card reacts to a tap', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${CatalogueTree.route('Card', 'Filled')}',
    );
    expect(first<DsCard>(tester).onTap, isNotNull);
    await tester.tap(find.byType(DsCard));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
