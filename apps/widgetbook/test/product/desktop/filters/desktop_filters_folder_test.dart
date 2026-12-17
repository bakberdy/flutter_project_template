import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/desktop/filters/desktop_filters_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: DesktopFiltersFolder.components,
    declared: DesktopFiltersFolder.families,
    families: const {
      'DesktopFilterPanel': DesktopFilterPanel,
      'UserFilterContent': AdminUserFilterContent,
    },
    path: path,
  );

  test('every desktop filter family has its Figma variants', () {
    final useCases = {
      for (final component in DesktopFiltersFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['DesktopFilterPanel'], [
      'All',
      'Active',
      'Blocked',
      'Event filters',
    ]);
    expect(useCases['UserFilterContent'], ['Default']);
  });

  testWidgets('variants map to the filter contents', (tester) async {
    for (final (name, id) in [
      ('All', 'all'),
      ('Active', 'active'),
      ('Blocked', 'blocked'),
    ]) {
      await pumpCatalogue(
        tester,
        '/?path=${path('DesktopFilterPanel', name)}',
      );
      expect(
        first<AdminUserFilterContent>(tester).selectedStatusId,
        id,
        reason: name,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(
      tester,
      '/?path=${path('DesktopFilterPanel', 'Event filters')}',
    );
    expect(find.byType(EventFilterContent), findsOneWidget);
  });
}
