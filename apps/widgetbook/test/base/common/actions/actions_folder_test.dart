import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/actions/actions_folder.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

String title(String name) => '${name[0].toUpperCase()}${name.substring(1)}';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(
    WidgetTester tester, {
    String initialRoute = '/',
  }) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DesignSystemWidgetbook(initialRoute: '$initialRoute&preview'),
    );
    // Loading spinners never settle; a few frames lay the use case out.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// The family components with the widget type each use case shows.
  const families = {
    'Button': DsButton,
    'IconButton': DsIconButton,
    'SplitButton': DsSplitButton,
    'ButtonGroup': DsButtonGroup,
    'Link': DsLink,
    'Link/Inline': DsLinkText,
    'ToggleIconButton': DsToggleIconButton,
    'FAB': DsFab,
    'Button/Apple': DsAppleButton,
    'Button/Google': DsGoogleButton,
  };

  List<WidgetbookComponent> components() => [
    ...?ActionsFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  test('every action family of the component catalog has use cases', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(ActionsFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Button'], ['Primary', 'Secondary', 'Outlined', 'Text']);
    expect(useCases['IconButton'], [
      'Primary',
      'Secondary',
      'Outlined',
      'Text',
    ]);
    expect(useCases['SplitButton'], ['Idle', 'Loading']);
    expect(useCases['ButtonGroup'], ['Horizontal', 'Vertical']);
    expect(useCases['Link'], ['Medium', 'Large']);
    expect(useCases['Link/Inline'], ['Medium', 'Large']);
    expect(useCases['ToggleIconButton'], ['Unselected', 'Selected']);
    expect(useCases['FAB'], ['Regular', 'Extended']);
    expect(useCases['Button/Apple'], ['White Outline', 'Black', 'White']);
    expect(useCases['Button/Google'], ['Neutral', 'Light', 'Dark']);
  });

  testWidgets('navigation lists Base → Common → Actions', (tester) async {
    await pumpCatalogue(tester);
    expect(find.text(CatalogueTree.base), findsOneWidget);
    // The folder and the `Actions` use case of the overlay menu share a name.
    expect(find.text(ActionsFolder.name), findsWidgets);
  });

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  /// Checks that each use case renders its variant.
  final variants = <String, void Function(WidgetTester, String)>{
    for (final type in DsButtonType.values) ...{
      'Button/${title(type.name)}': (tester, reason) {
        final button = first<DsButton>(tester);
        expect(button.type, type, reason: reason);
        expect(button.size, DsButtonSize.medium, reason: reason);
        expect(button.loading, isFalse, reason: reason);
      },
      'IconButton/${title(type.name)}': (tester, reason) {
        final button = first<DsIconButton>(tester);
        expect(button.type, type, reason: reason);
        expect(button.loading, isFalse, reason: reason);
      },
    },
    for (final (name, loading) in [('Idle', false), ('Loading', true)])
      'SplitButton/$name': (tester, reason) {
        final split = first<DsSplitButton>(tester);
        expect(split.loading, loading, reason: reason);
        expect(
          split.menuItems.map((item) => item.label),
          ActionsFolder.splitMenuItems.map((item) => item.$1),
          reason: reason,
        );
        expect(split.menuSemanticLabel, ActionKnobs.menuLabel, reason: reason);
      },
    for (final orientation in DsButtonGroupOrientation.values)
      'ButtonGroup/${title(orientation.name)}': (tester, reason) => expect(
        first<DsButtonGroup>(tester).orientation,
        orientation,
        reason: reason,
      ),
    for (final size in DsLinkSize.values)
      'Link/${title(size.name)}': (tester, reason) =>
          expect(first<DsLink>(tester).size, size, reason: reason),
    for (final size in DsLinkSize.values)
      'Link/Inline/${title(size.name)}': (tester, reason) =>
          expect(first<DsLinkText>(tester).size, size, reason: reason),
    for (final selected in [false, true])
      'ToggleIconButton/${selected ? 'Selected' : 'Unselected'}':
          (tester, reason) => expect(
            first<DsToggleIconButton>(tester).selected,
            selected,
            reason: reason,
          ),
    for (final type in DsFabType.values)
      'FAB/${title(type.name)}': (tester, reason) =>
          expect(first<DsFab>(tester).type, type, reason: reason),
    for (final (name, style) in [
      ('White Outline', DsAppleButtonStyle.whiteOutline),
      ('Black', DsAppleButtonStyle.black),
      ('White', DsAppleButtonStyle.white),
    ])
      'Button/Apple/$name': (tester, reason) => expect(
        first<DsAppleButton>(tester).style,
        style,
        reason: reason,
      ),
    for (final theme in DsGoogleButtonTheme.values)
      'Button/Google/${title(theme.name)}': (tester, reason) => expect(
        first<DsGoogleButton>(tester).theme,
        theme,
        reason: reason,
      ),
  };

  testWidgets('every use case renders its action in a sized stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = CatalogueTree.route(component.name, useCase.name);
        await pumpCatalogue(tester, initialRoute: '/?path=$path');

        final reason = path;
        expect(tester.takeException(), isNull, reason: reason);
        expect(
          find.byType(families[component.name] ?? Never),
          findsWidgets,
          reason: reason,
        );
        final stage = tester.widget<ActionStage>(find.byType(ActionStage));
        expect(
          stage.width,
          DsSize.referenceWidthMobile,
          reason: reason,
        );
        final variant = variants['${component.name}/${useCase.name}'];
        expect(variant, isNotNull, reason: reason);
        variant?.call(tester, reason);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });
}
