import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/desktop/attendance/desktop_attendance_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: DesktopAttendanceFolder.components,
    declared: DesktopAttendanceFolder.families,
    families: const {'AttendanceTable': AttendanceTable},
    path: path,
  );

  test('the attendance table has its states', () {
    final useCases = {
      for (final component in DesktopAttendanceFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['AttendanceTable'], [
      'Editable',
      'ReadOnly',
      'Loading',
      'Empty',
      'Error',
    ]);
  });

  testWidgets('the editable table locks the Organizer and offers an add', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('AttendanceTable', 'Editable')}',
    );

    final table = first<AttendanceTable>(tester);
    expect(table.rows.first.lockedLabel, isNotNull);
    expect(table.rows.first.actions, isEmpty);
    expect(table.labels.actionsColumn, isNotNull);
  });

  testWidgets('the read-only table has no actions column', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('AttendanceTable', 'ReadOnly')}',
    );

    expect(first<AttendanceTable>(tester).labels.actionsColumn, isNull);
  });
}
