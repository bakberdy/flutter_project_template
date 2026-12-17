import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/desktop/places/desktop_places_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: DesktopPlacesFolder.components,
    declared: DesktopPlacesFolder.families,
    families: const {'DesktopLocationPicker': DesktopLocationPicker},
    path: path,
  );

  test('the picker has a use case per target and status', () {
    expect(
      DesktopPlacesFolder.components().single.useCases.map((u) => u.name),
      [
        'Visit Search',
        'Visit Selected',
        'Visit Error',
        'Meet Search',
        'Meet Selected',
        'Meet Error',
      ],
    );
  });

  testWidgets('a result tap selects the place', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('DesktopLocationPicker', 'Visit Search')}',
    );
    await tester.tap(find.text('Медеу').last);
    await tester.pump();
    expect(
      first<DesktopLocationPicker>(tester).status,
      LocationPickerStatus.selected,
    );
    expect(first<DesktopLocationPicker>(tester).selectedName, 'Медеу');
  });
}
