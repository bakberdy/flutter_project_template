import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/desktop/upload/desktop_upload_folder.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  String path(String component, String useCase) {
    final route = CatalogueTree.route(
      component,
      useCase,
      platforms: const [CatalogueTree.desktop],
    );
    return '/?path=$route';
  }

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('the upload families have their Figma variants', () {
    final components = {
      for (final component in DesktopUploadFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(components.keys, DesktopUploadFolder.families);
    expect(components['FileUpload'], DesktopUploadFolder.fileVariants.keys);
    expect(
      components['PhotoUpload'],
      ['Empty', 'Selected', 'Uploading', 'Uploaded', 'Error'],
    );
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: (status, dragOver))
        in DesktopUploadFolder.fileVariants.entries) {
      await pumpCatalogue(tester, path('FileUpload', name));
      final upload = first<DsFileUpload>(tester);
      expect(upload.status, status, reason: name);
      expect(upload.dragOver, dragOver, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: status)
        in DesktopUploadFolder.photoVariants.entries) {
      await pumpCatalogue(tester, path('PhotoUpload', name));
      expect(first<DsDesktopPhotoUpload>(tester).status, status);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
