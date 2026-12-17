import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/mobile/upload/mobile_upload_folder.dart';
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

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String useCase) => CatalogueTree.route(
    'PhotoUpload',
    useCase,
    platforms: const [CatalogueTree.mobile],
  );

  test('the photo upload has a use case per status and a preview', () {
    final all = MobileUploadFolder.components();
    expect(all.map((component) => component.name), ['PhotoUpload']);
    expect(MobileUploadFolder.families, ['PhotoUpload']);
    expect(all.single.useCases.map((useCase) => useCase.name), [
      'Empty',
      'Selected',
      'Uploading',
      'Uploaded',
      'Error',
      MobileUploadFolder.previewUseCase,
    ]);
  });

  testWidgets('every use case renders the photo upload in a stage', (
    tester,
  ) async {
    for (final useCase in MobileUploadFolder.components().single.useCases) {
      final route = path(useCase.name);
      await pumpCatalogue(tester, '/?path=$route');
      expect(tester.takeException(), isNull, reason: route);
      expect(find.byType(DsPhotoUpload), findsWidgets, reason: route);
      expect(
        tester.widget<ActionStage>(find.byType(ActionStage)).width,
        DsSize.referenceWidthMobile,
        reason: route,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final status in DsPhotoUploadStatus.values) {
      final name = '${status.name[0].toUpperCase()}${status.name.substring(1)}';
      await pumpCatalogue(tester, '/?path=${path(name)}');
      expect(first<DsPhotoUpload>(tester).status, status, reason: name);
      expect(first<DsPhotoUpload>(tester).preview, isNull, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(
      tester,
      '/?path=${path(MobileUploadFolder.previewUseCase)}',
    );
    expect(first<DsPhotoUpload>(tester).preview, isNotNull);
  });
}
