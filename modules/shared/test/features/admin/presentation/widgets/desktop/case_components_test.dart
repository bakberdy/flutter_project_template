import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

CaseListRow _row(
  String id, {
  DeadlineTone tone = DeadlineTone.normal,
}) => CaseListRow(
  id: id,
  caseNumberLabel: 'C-$id',
  caseKindLabel: 'Report',
  statusLabel: 'Received',
  severityLabel: 'S2',
  targetLabel: 'Sunset yoga',
  reporterLabel: 'Aigerim',
  deadline: QueueDeadline(
    relativeLabel: 'in 3 days',
    absoluteLabel: '1 Dec, 10:00',
    tone: tone,
    markerLabel: tone == DeadlineTone.normal ? null : 'Overdue',
  ),
);

const _labels = CaseListTableLabels(
  tableLabel: 'Cases',
  caseColumn: 'Case',
  targetColumn: 'Target',
  reporterColumn: 'Reporter',
  statusColumn: 'Status',
  severityColumn: 'Severity',
  deadlineColumn: 'Deadline',
);

void main() {
  usePackageAssets();

  group('CaseSection', () {
    testWidgets('shows its title as a heading over the child', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpProduct(
        tester,
        const CaseSection(title: 'Reporter', child: Text('body')),
      );
      expect(find.text('Reporter'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Reporter')).flagsCollection.isHeader,
        isTrue,
      );
      handle.dispose();
    });
  });

  group('CaseFacts', () {
    testWidgets('each fact reads its label and value; an alert is red', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpProduct(
        tester,
        const CaseFacts(
          facts: [
            CaseFact(label: 'Category', value: 'Spam'),
            CaseFact(label: 'Deadline', value: 'Overdue', isAlert: true),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Category, Spam'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Overdue')).style?.color,
        DsTheme.light().colorScheme.error,
      );
      handle.dispose();
    });
  });

  testWidgets('CaseFacts emphasized: the value is the main figure', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      const CaseFacts(
        emphasized: true,
        facts: [CaseFact(label: 'Joins', value: '14,950')],
      ),
    );
    final text = DsTheme.light().textTheme;
    expect(
      tester.widget<Text>(find.text('14,950')).style?.fontSize,
      text.headlineSmall?.fontSize,
    );
    expect(
      tester.widget<Text>(find.text('Joins')).style?.fontSize,
      text.bodyMedium?.fontSize,
    );
  });

  testWidgets('CaseSection: the divider can be left out', (tester) async {
    await pumpProduct(
      tester,
      const CaseSection(title: 'A', divider: false, child: Text('b')),
    );
    expect(find.byType(DsDivider), findsNothing);
    await pumpProduct(
      tester,
      const CaseSection(title: 'A', child: Text('b')),
    );
    expect(find.byType(DsDivider), findsOneWidget);
  });

  group('CaseTimeline', () {
    testWidgets('every time starts at the same x, on the status line', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        const CaseTimeline(
          label: 'Timeline',
          entries: [
            CaseTimelineEntry(statusLabel: 'New', timeLabel: '10:00'),
            CaseTimelineEntry(
              statusLabel: 'Awaiting review',
              timeLabel: '11:00',
            ),
          ],
        ),
      );
      final first = tester.getRect(find.text('10:00'));
      final second = tester.getRect(find.text('11:00'));
      expect(first.left, second.left);
      expect(
        second.left,
        greaterThan(tester.getRect(find.text('Awaiting review')).right),
      );
      expect(
        first.center.dy,
        closeTo(tester.getCenter(find.text('New')).dy, 1),
      );
    });

    testWidgets('lists the entries in order without any edit control', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        const CaseTimeline(
          label: 'Timeline',
          entries: [
            CaseTimelineEntry(
              statusLabel: 'Received',
              timeLabel: '1 Dec, 10:00',
            ),
            CaseTimelineEntry(
              statusLabel: 'Triaged',
              timeLabel: '1 Dec, 11:00',
              actorLabel: 'Moderator',
              detailLabel: 'R6: harassment',
            ),
          ],
        ),
      );
      expect(
        tester.getTopLeft(find.text('Received')).dy,
        lessThan(tester.getTopLeft(find.text('Triaged')).dy),
      );
      expect(find.text('1 Dec, 11:00 · Moderator'), findsOneWidget);
      expect(find.text('R6: harassment'), findsOneWidget);
      expect(find.byType(DsButton), findsNothing);
      expect(find.byType(DsIconButton), findsNothing);
    });

    testWidgets('shows more lines and a trailing control of an entry', (
      tester,
    ) async {
      var restored = 0;
      await pumpProduct(
        tester,
        CaseTimeline(
          label: 'Actions',
          entries: [
            CaseTimelineEntry(
              statusLabel: 'Suspension',
              timeLabel: '1 Dec, 11:00',
              detailLabel: 'P6: fraud',
              detailLabels: const ['From 1 Dec to 8 Dec', 'Evidence: doc-7'],
              trailing: DsButton(
                label: 'Restore',
                type: DsButtonType.text,
                size: DsButtonSize.small,
                expand: false,
                onPressed: () => restored++,
              ),
            ),
          ],
        ),
      );
      expect(find.text('From 1 Dec to 8 Dec'), findsOneWidget);
      expect(find.text('Evidence: doc-7'), findsOneWidget);
      await tester.tap(find.text('Restore'));
      expect(restored, 1);
      expect(
        const CaseTimelineEntry(
          statusLabel: 'a',
          timeLabel: 'b',
          detailLabels: ['x'],
        ),
        const CaseTimelineEntry(
          statusLabel: 'a',
          timeLabel: 'b',
          detailLabels: ['x'],
        ),
      );
    });

    testWidgets('shows the empty text without entries', (tester) async {
      await pumpProduct(
        tester,
        const CaseTimeline(
          label: 'Timeline',
          entries: [],
          emptyLabel: 'No steps',
        ),
      );
      expect(find.text('No steps'), findsOneWidget);
    });
  });

  group('CaseListTable', () {
    testWidgets('shows a row per case and reports the tapped one', (
      tester,
    ) async {
      CaseListRow? tapped;
      final rows = [_row('1'), _row('2', tone: DeadlineTone.overdue)];
      await pumpProduct(
        tester,
        SizedBox(
          height: 400,
          width: 1400,
          child: CaseListTable(
            rows: rows,
            labels: _labels,
            empty: const DsTableMessage(title: 'None', description: ''),
            onRowTap: (row) => tapped = row,
          ),
        ),
      );
      expect(find.text('C-1'), findsOneWidget);
      expect(find.text('C-2'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      await tester.tap(find.text('C-2'));
      expect(tapped, same(rows[1]));
    });

    testWidgets('shows the empty message without rows', (tester) async {
      await pumpProduct(
        tester,
        const SizedBox(
          height: 400,
          width: 1400,
          child: CaseListTable(
            rows: [],
            labels: _labels,
            empty: DsTableMessage(title: 'No cases', description: 'None'),
          ),
        ),
      );
      expect(find.text('No cases'), findsOneWidget);
    });
  });
}
