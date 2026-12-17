import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/mobile/filters/mobile_filters_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  folderTests(
    components: MobileFiltersFolder.components,
    declared: MobileFiltersFolder.families,
    families: const {'MobileFilterPanel': MobileFilterPanel},
    path: (component, useCase) =>
        CatalogueTree.route(component, useCase, root: CatalogueTree.product),
  );

  test('the mobile filter panel has its Figma variant', () {
    expect(
      MobileFiltersFolder.components().single.useCases.map((u) => u.name),
      ['Default'],
    );
  });
}
