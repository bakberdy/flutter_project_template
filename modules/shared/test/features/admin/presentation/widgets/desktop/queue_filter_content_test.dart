import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

void main() {
  usePackageAssets();

  QueueFilterContent content({
    required List<String> log,
    bool overdueOnly = false,
  }) => QueueFilterContent(
    groups: [
      QueueFilterGroup(
        title: 'Severity',
        options: const [
          FilterOption(id: 'all', label: 'All'),
          FilterOption(id: 's1', label: 'S1'),
        ],
        selectedId: 'all',
        onSelected: (id) => log.add('severity:$id'),
      ),
      QueueFilterGroup(
        title: 'Status',
        options: const [
          FilterOption(id: 'all', label: 'All'),
          FilterOption(id: 'received', label: 'Received'),
        ],
        selectedId: 'received',
        onSelected: (id) => log.add('status:$id'),
      ),
    ],
    overdueOnlyLabel: 'Overdue only',
    overdueOnly: overdueOnly,
    onOverdueOnlyChanged: (value) => log.add('overdue:$value'),
  );

  group('QueueFilterContent', () {
    testWidgets('shows the groups with one selected option each', (
      tester,
    ) async {
      await pumpProduct(tester, content(log: []), locale: const Locale('en'));
      expect(find.text('Severity'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.byType(DsChoiceChip), findsNWidgets(4));
      expect(
        tester
            .widgetList<DsChoiceChip>(find.byType(DsChoiceChip))
            .where((chip) => chip.selected)
            .map((chip) => chip.label),
        ['All', 'Received'],
      );
    });

    testWidgets('reports a chosen option and the overdue checkbox', (
      tester,
    ) async {
      final log = <String>[];
      await pumpProduct(tester, content(log: log), locale: const Locale('en'));
      await tester.tap(find.text('S1'));
      await tester.tap(find.text('Overdue only'));
      expect(log, ['severity:s1', 'overdue:true']);
    });

    testWidgets('a checked box reports false', (tester) async {
      final log = <String>[];
      await pumpProduct(
        tester,
        content(log: log, overdueOnly: true),
        locale: const Locale('en'),
      );
      await tester.tap(find.text('Overdue only'));
      expect(log, ['overdue:false']);
    });
  });
}
