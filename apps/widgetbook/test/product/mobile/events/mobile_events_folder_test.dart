import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/mobile/events/mobile_events_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: MobileEventsFolder.components,
    declared: MobileEventsFolder.families,
    families: const {'QRScanner': QrScannerFrame},
    path: path,
  );

  test('the QR scanner has a use case per state', () {
    expect(
      MobileEventsFolder.components().single.useCases.map((u) => u.name),
      ['Scanning', 'Checking'],
    );
  });

  testWidgets('the Checking use case shows the checking state', (
    tester,
  ) async {
    await pumpCatalogue(tester, '/?path=${path('QRScanner', 'Checking')}');
    expect(
      first<QrScannerFrame>(tester).state,
      QrScannerState.checking,
    );
  });
}
