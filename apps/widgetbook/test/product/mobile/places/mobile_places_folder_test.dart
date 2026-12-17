import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/mobile/places/mobile_places_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: MobilePlacesFolder.components,
    declared: MobilePlacesFolder.families,
    families: const {'MobileLocationPicker': MobileLocationPicker},
    path: path,
  );

  test('the picker has a use case per target and status', () {
    expect(
      MobilePlacesFolder.components().single.useCases.map((u) => u.name),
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

  testWidgets('variants map to the picker and react to taps', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('MobileLocationPicker', 'Meet Error')}',
    );
    expect(
      first<MobileLocationPicker>(tester).target,
      LocationPickerTarget.meet,
    );
    expect(
      first<MobileLocationPicker>(tester).status,
      LocationPickerStatus.error,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(
      tester,
      '/?path=${path('MobileLocationPicker', 'Visit Search')}',
    );
    await tester.tap(find.text('Точка сбора'));
    await tester.pump();
    expect(
      first<MobileLocationPicker>(tester).target,
      LocationPickerTarget.meet,
    );
    await tester.tap(find.text('Парковка у Медеу').last);
    await tester.pump();
    expect(
      first<MobileLocationPicker>(tester).status,
      LocationPickerStatus.selected,
    );
    expect(
      first<MobileLocationPicker>(tester).selectedName,
      'Парковка у Медеу',
    );
  });
}
