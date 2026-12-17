import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/desktop/shell/desktop_shell_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: DesktopShellFolder.components,
    declared: DesktopShellFolder.families,
    families: const {
      'Sidebar': Sidebar,
      'AdminPageHeader': AdminPageHeader,
      'SectionNavigation': SectionNavigation,
      'DesktopHeader': DesktopHeader,
      'DesktopFooter': DesktopFooter,
    },
    path: path,
  );

  test('every desktop shell family has its Figma variants', () {
    final useCases = {
      for (final component in DesktopShellFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Sidebar'], DesktopShellFolder.sidebarVariants.keys);
    expect(
      useCases['AdminPageHeader'],
      DesktopShellFolder.pageHeaderVariants.keys,
    );
    expect(
      useCases['SectionNavigation'],
      DesktopShellFolder.sectionNavigationVariants,
    );
    expect(
      useCases['DesktopHeader'],
      DesktopShellFolder.desktopHeaderVariants.keys,
    );
    expect(useCases['DesktopFooter'], DesktopShellFolder.footerVariants);
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: collapsed)
        in DesktopShellFolder.sidebarVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('Sidebar', name)}');
      expect(first<Sidebar>(tester).collapsed, collapsed, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: guest)
        in DesktopShellFolder.desktopHeaderVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('DesktopHeader', name)}');
      final header = first<DesktopHeader>(tester);
      expect(header.signInLabel != null, guest, reason: name);
      expect(header.destinations.length, guest ? 3 : 4, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('selection and the sidebar toggle react to taps', (
    tester,
  ) async {
    await pumpCatalogue(tester, '/?path=${path('Sidebar', 'Expanded')}');
    await tester.tap(find.text('Пользователи'));
    await tester.pump();
    expect(first<Sidebar>(tester).selectedIndex, 1);
    await tester.tap(find.bySemanticsLabel('Collapse menu'));
    await tester.pump();
    expect(first<Sidebar>(tester).collapsed, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '/?path=${path('SectionNavigation', 'Default')}',
    );
    await tester.tap(find.text('Воронка'));
    await tester.pump();
    expect(first<SectionNavigation>(tester).selectedIndex, 1);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '/?path=${path('DesktopHeader', 'Signed in')}',
    );
    await tester.tap(find.text('Уведомления'));
    await tester.pump();
    expect(first<DesktopHeader>(tester).selectedIndex, 2);
    // The catalogue panels may cover the end of the stage; choose directly.
    first<DesktopHeader>(tester).languages[2].onSelected();
    await tester.pump();
    expect(first<DesktopHeader>(tester).languageLabel, 'EN');
    await tester.pumpWidget(const SizedBox.shrink());

    // A selection does not carry over to the guest variant.
    await pumpCatalogue(tester, '/?path=${path('DesktopHeader', 'Guest')}');
    expect(first<DesktopHeader>(tester).selectedIndex, 0);
  });
}
