import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/search/search_folder.dart';
import 'package:design_system_widgetbook/src/base/common/search/search_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/search/search_query_host.dart';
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
    'SearchBar': DsSearchBar,
    'SearchQuickResults': DsSearchQuickResults,
    'SearchPanel': DsSearchPanel,
    'SearchHeader': DsSearchHeader,
  };

  List<WidgetbookComponent> components() => [
    ...?SearchFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every search family has its Figma variants as use cases', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(SearchFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['SearchBar'], ['Empty', 'Filled', 'Loading', 'Disabled']);
    expect(useCases['SearchQuickResults'], [
      'Recent',
      'Suggestions',
      'Loading',
      'Empty',
      'Error',
    ]);
    expect(useCases['SearchPanel'], [
      'Idle',
      'Recent',
      'Suggestions',
      'Loading',
      'Empty',
      'Error',
      'Disabled',
    ]);
    expect(useCases['SearchHeader'], ['Default']);
  });

  /// Checks that each use case renders its Figma variant.
  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: name, value: state)
        in SearchFolder.barVariants.entries)
      'SearchBar/$name': (tester, reason) {
        final bar = first<DsSearchBar>(tester);
        expect(bar.loading, state.loading, reason: reason);
        expect(bar.enabled, state.enabled, reason: reason);
        expect(bar.controller?.text.isNotEmpty, state.filled, reason: reason);
      },
    for (final MapEntry(key: name, value: content)
        in SearchKnobs.contents.entries)
      'SearchQuickResults/$name': (tester, reason) => expect(
        first<DsSearchQuickResults>(tester).content,
        content,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: (content, enabled))
        in SearchFolder.panelVariants.entries)
      'SearchPanel/$name': (tester, reason) {
        final panel = first<DsSearchPanel>(tester);
        expect(panel.results?.content, content, reason: reason);
        expect(panel.searchBar.enabled, enabled, reason: reason);
        expect(
          panel.presentation,
          DsSearchPanelPresentation.inline,
          reason: reason,
        );
        expect(
          find.byType(DsSearchQuickResults),
          content == null || !enabled ? findsNothing : findsOneWidget,
          reason: reason,
        );
      },
  };

  testWidgets('every use case renders its search component in a stage', (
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

  testWidgets('the query host follows a new initial query', (tester) async {
    Widget host(String query) => MaterialApp(
      home: SearchQueryHost(
        initialQuery: query,
        builder: (context, controller) => Text(controller.text),
      ),
    );
    await tester.pumpWidget(host('поход'));
    expect(find.text('поход'), findsOneWidget);
    await tester.pumpWidget(host(''));
    expect(find.text('поход'), findsNothing);
  });
}
