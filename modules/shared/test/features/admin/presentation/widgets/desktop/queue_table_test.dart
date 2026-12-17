import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _labels = QueueTableLabels(
  tableLabel: 'Moderation queue',
  caseColumn: 'Case',
  kindColumn: 'Kind and category',
  targetColumn: 'Target',
  severityColumn: 'Severity',
  statusColumn: 'Status and assignee',
  legalDeadlineColumn: 'Legal deadline',
  targetDeadlineColumn: 'Target deadline',
  emptyValue: '-',
);

QueueRow _row(
  String id, {
  bool overdue = false,
  bool alerted = false,
  bool withTarget = true,
}) => QueueRow(
  id: id,
  itemKindLabel: 'Case',
  caseNumberLabel: 'C-$id',
  caseKindLabel: 'Report',
  targetTypeLabel: 'Event',
  title: 'Title $id',
  categoryLabel: 'Spam',
  severityLabel: 'S2',
  statusLabel: 'Received',
  reportsLabel: '3 reports',
  assigneeLabel: 'Unassigned',
  isOverdue: overdue,
  legalDeadline: QueueDeadline(
    relativeLabel: overdue ? '2 days overdue' : 'in 4 days',
    absoluteLabel: '1 Dec, 10:00',
    tone: overdue
        ? DeadlineTone.overdue
        : alerted
        ? DeadlineTone.alerted
        : DeadlineTone.normal,
    markerLabel: overdue
        ? 'Overdue'
        : alerted
        ? '80 % used'
        : null,
  ),
  targetDeadline: withTarget
      ? const QueueDeadline(
          relativeLabel: 'in 1 day',
          absoluteLabel: '28 Nov, 18:00',
        )
      : null,
);

Future<void> _pump(
  WidgetTester tester,
  List<QueueRow> rows, {
  ValueChanged<QueueRow>? onRowTap,
  bool loading = false,
  DsTableMessage? error,
  double width = 1400,
}) => pumpProduct(
  tester,
  SizedBox(
    height: 700,
    child: QueueTable(
      rows: rows,
      labels: _labels,
      empty: const DsTableMessage(title: 'The queue is empty'),
      error: error,
      loading: loading,
      onRowTap: onRowTap,
    ),
  ),
  width: width,
  locale: const Locale('en'),
);

void main() {
  usePackageAssets();

  group('QueueTable', () {
    testWidgets('shows the columns and rows in the order it is given', (
      tester,
    ) async {
      await _pump(tester, [_row('1', overdue: true), _row('2'), _row('3')]);
      for (final label in [
        'Case',
        'Kind and category',
        'Target',
        'Severity',
        'Status and assignee',
        'Legal deadline',
        'Target deadline',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      final tops = [
        for (final id in ['1', '2', '3'])
          tester.getTopLeft(find.text('C-$id')).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(find.text('Title 1'), findsOneWidget);
      expect(find.text('Event · 3 reports'), findsNWidgets(3));
      expect(find.text('Unassigned'), findsNWidgets(3));
    });

    testWidgets('an overdue row is red and says Overdue in words', (
      tester,
    ) async {
      final scheme = DsTheme.light().colorScheme;
      await _pump(tester, [
        _row('1', overdue: true),
        _row('2', alerted: true),
        _row('3'),
      ]);
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('80 % used'), findsOneWidget);
      expect(tester.widget<Text>(find.text('C-1')).style?.color, scheme.error);
      expect(
        tester.widget<Text>(find.text('C-2')).style?.color,
        scheme.onSurface,
      );
      expect(
        tester.widget<Text>(find.text('2 days overdue')).style?.color,
        scheme.error,
      );
    });

    testWidgets('the deadlines show without scrolling and rows are even', (
      tester,
    ) async {
      await _pump(tester, [
        _row('1', alerted: true),
        _row('2'),
        _row('3'),
      ], width: 1144);
      expect(
        tester.getTopRight(find.text('Target deadline')).dx,
        lessThan(600),
      );
      expect(
        tester.getTopRight(find.text('Status and assignee')).dx,
        lessThanOrEqualTo(1144),
      );
      final centers = [
        for (final id in ['1', '2', '3'])
          tester.getCenter(find.text('C-$id')).dy,
      ];
      expect(
        centers[1] - centers[0],
        moreOrLessEquals(centers[2] - centers[1], epsilon: 1),
      );
    });

    testWidgets('the case column holds a whole case number', (tester) async {
      await _pump(tester, [_row('1')], width: 1144);
      await tester.pumpAndSettle();

      // "KZ-2026-000002" must not break in the middle (BRQ-13 S1 step 2).
      final table = tester.widget<DsTable<QueueRow>>(
        find.byType(DsTable<QueueRow>),
      );
      expect(table.columns.first.width, greaterThanOrEqualTo(168));
    });

    testWidgets('a missing target deadline shows the dash', (tester) async {
      await _pump(tester, [_row('1', withTarget: false)]);
      expect(find.text('-'), findsOneWidget);
    });

    testWidgets('a tap and the keyboard open a row', (tester) async {
      final opened = <String>[];
      await _pump(
        tester,
        [_row('1'), _row('2')],
        onRowTap: (r) {
          opened.add(r.id);
        },
      );
      await tester.tap(find.text('Title 2'));
      await tester.pump();
      expect(opened, ['2']);

      Focus.of(tester.element(find.text('Title 1'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened.last, '1');
    });

    testWidgets('names the table for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, [_row('1')]);
      expect(find.bySemanticsLabel('Moderation queue'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the empty and error states are the table messages', (
      tester,
    ) async {
      await _pump(tester, const []);
      expect(find.text('The queue is empty'), findsOneWidget);
      await _pump(
        tester,
        const [],
        error: const DsTableMessage(
          title: 'Could not load',
          actionLabel: 'Retry',
          onAction: _noop,
        ),
      );
      expect(find.text('Could not load'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}

void _noop() {}
