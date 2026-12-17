import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/product/desktop/moderation/desktop_moderation_folder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/catalogue_harness.dart';

void main() {
  usePackageAssets();

  String path(String component, String useCase) =>
      CatalogueTree.route(component, useCase, root: CatalogueTree.product);

  folderTests(
    components: DesktopModerationFolder.components,
    declared: DesktopModerationFolder.families,
    families: const {
      'DeadlineBadge': DeadlineBadge,
      'QueueTable': QueueTable,
      'QueueFilterContent': QueueFilterContent,
      'CaseSection': CaseSection,
      'CaseFacts': CaseFacts,
      'CaseTimeline': CaseTimeline,
      'CaseListTable': CaseListTable,
      'ActionForm': ModerationActionForm<Object>,
    },
    path: path,
  );

  test('every moderation family has its states', () {
    final useCases = {
      for (final component in DesktopModerationFolder.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['DeadlineBadge'], ['Normal', 'Alerted', 'Overdue']);
    expect(useCases['QueueTable'], ['Default', 'Loading', 'Empty', 'Error']);
    expect(useCases['QueueFilterContent'], ['Default']);
    expect(useCases['CaseSection'], ['Default']);
    expect(useCases['CaseFacts'], ['Default']);
    expect(useCases['CaseTimeline'], ['Default', 'Empty']);
    expect(useCases['CaseListTable'], ['Default', 'Loading', 'Empty']);
    expect(useCases['ActionForm'], ['Warn', 'Suspend', 'Restore', 'Error']);
  });

  testWidgets('the default table lists overdue first', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('QueueTable', 'Default')}');
    expect(
      first<QueueTable>(tester).rows.first.isOverdue,
      isTrue,
    );
  });
}
