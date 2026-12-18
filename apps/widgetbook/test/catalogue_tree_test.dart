import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  usePackageAssets();

  WidgetbookComponent component(String name) => WidgetbookComponent(
    name: name,
    useCases: [WidgetbookUseCase.child(name: name, child: const Text(''))],
  );

  test('every section is built with the components it lists', () {
    for (final root in [CatalogueTree.base, CatalogueTree.product]) {
      for (final platform in CatalogueTree.platforms) {
        for (final folder in CatalogueTree.folders(root, platform)) {
          final section = CatalogueTree.sections.singleWhere(
            (section) =>
                section.root == root &&
                section.platform == platform &&
                section.name == folder.name,
          );
          expect(
            folder.children?.map((child) => child.name),
            section.families,
            reason: '$root / $platform / ${folder.name}',
          );
        }
      }
    }
  });

  test('a duplicate name in one platform is rejected', () {
    expect(
      () => CatalogueTree.indexComponents(
        (
          CatalogueTree.base,
          CatalogueTree.mobile,
        ),
        [component('Pagination'), component('Pagination')],
      ),
      throwsStateError,
    );
  });

  test('a component in no section is rejected', () {
    expect(
      () => CatalogueTree.indexComponents(
        (
          CatalogueTree.base,
          CatalogueTree.mobile,
        ),
        [component('Unplaced')],
      ),
      throwsStateError,
    );
  });

  test('a route resolves to its platform', () {
    expect(
      CatalogueTree.route(
        'Pagination',
        'First',
        platforms: const [CatalogueTree.mobile],
      ),
      'base/mobile/navigation/pagination/first',
    );
    expect(
      CatalogueTree.pageRoute('Type scale'),
      'base/foundation/type-scale/type-scale',
    );
  });

  test('the account section is placed under Product / Common', () {
    final folders = CatalogueTree.folders(
      CatalogueTree.product,
      CatalogueTree.common,
    );
    expect(folders.map((folder) => folder.name), ['Account']);
    expect(
      folders.single.children?.map((child) => child.name),
      CatalogueTree.account.families,
    );
    expect(
      CatalogueTree.route(
        'NotificationItem',
        'Unread',
        root: CatalogueTree.product,
        platforms: const [CatalogueTree.common],
      ),
      'product/common/account/notificationitem/unread',
    );
  });

  test('a component of one root is not placed in another', () {
    expect(
      () => CatalogueTree.indexComponents(
        (CatalogueTree.product, CatalogueTree.common),
        [component('Pagination')],
      ),
      throwsStateError,
    );
  });
}
