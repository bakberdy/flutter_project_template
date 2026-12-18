import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/upload/upload_folder.dart';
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

  String path(String useCase) => CatalogueTree.route(
    'AttachmentCard',
    useCase,
    platforms: const [CatalogueTree.common],
  );

  test('the attachment card has a use case per type and status', () {
    final all = UploadFolder.components();
    expect(all.map((component) => component.name), ['AttachmentCard']);
    expect(UploadFolder.families, ['AttachmentCard']);
    expect(all.single.useCases.map((useCase) => useCase.name), [
      'File Ready',
      'File Uploading',
      'File Error',
      'Image Ready',
      'Image Uploading',
      'Image Error',
    ]);
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: (type, status))
        in UploadFolder.attachmentVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path(name)}');
      expect(tester.takeException(), isNull, reason: name);
      final card = tester.widget<DsAttachmentCard>(
        find.byType(DsAttachmentCard).first,
      );
      expect(card.type, type, reason: name);
      expect(card.status, status, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
