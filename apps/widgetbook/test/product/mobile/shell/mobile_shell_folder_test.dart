import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/mobile/shell/mobile_shell_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: MobileShellFolder.components,
    declared: MobileShellFolder.families,
    families: const {
      'BottomNavigation': BottomNavigation,
    },
    path: path,
  );

  test('every mobile shell family has its variants', () {
    final useCases = {
      for (final component in MobileShellFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['BottomNavigation'], MobileShellFolder.bottomVariants.keys);
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: index)
        in MobileShellFolder.bottomVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('BottomNavigation', name)}');
      final bar = first<BottomNavigation>(tester);
      expect(bar.selectedIndex, index, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('the bottom navigation selection reacts to taps', (
    tester,
  ) async {
    await pumpCatalogue(tester, '/?path=${path('BottomNavigation', 'Home')}');
    await tester.tap(find.text(MobileShellFolder.mainLabels[2]));
    await tester.pump();
    expect(first<BottomNavigation>(tester).selectedIndex, 2);
  });
}
