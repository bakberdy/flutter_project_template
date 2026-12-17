import 'package:design_system/design_system.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_bulk_bar.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_header_row.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_row.dart';
import 'package:design_system/src/desktop/data/internal/ds_table_skeleton_row.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

/// Pumps [child] in a themed app of [width] × [height]; with [boxHeight]
/// the child gets that bounded height, otherwise it sits in a vertical
/// scroll view (unbounded height).
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 1200,
  double height = 900,
  double? boxHeight,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: boxHeight == null
              ? SingleChildScrollView(child: child)
              : Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(height: boxHeight, child: child),
                ),
        ),
      ),
    ),
  );
}

@immutable
class _Person {
  const _Person(this.id, this.name);

  final int id;
  final String name;
  String get city => 'Almaty';

  @override
  bool operator ==(Object other) => other is _Person && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

List<_Person> _people(int count) => [
  for (var i = 0; i < count; i++) _Person(i, 'Person $i'),
];

const _empty = DsTableMessage(
  title: 'No participants yet',
  description: 'Add the first participant with the button above.',
);

List<DsTableColumn<_Person>> _columns({
  VoidCallback? onSortName,
  int? cityFlex,
}) => [
  DsTableColumn(
    label: 'Participant',
    width: 320,
    onSort: onSortName,
    cellBuilder: (context, row) =>
        DsTableCell.user(row.name, secondary: 'user_${row.id}'),
  ),
  DsTableColumn(
    label: 'Status',
    width: 160,
    cellBuilder: (context, row) => const DsTableCell.status(
      DsStatusLabel(label: 'Active', tone: DsStatusTone.success),
    ),
  ),
  DsTableColumn(
    label: 'Date',
    cellBuilder: (context, row) => const DsTableCell.date('30.10.2026'),
  ),
  DsTableColumn(
    label: 'City',
    width: 256,
    flex: cityFlex,
    cellBuilder: (context, row) => DsTableCell.text(row.city),
  ),
  DsTableColumn(
    label: 'Actions',
    width: 128,
    alignment: DsTableAlignment.end,
    cellBuilder: (context, row) => DsTableCell.actions([
      DsIconButton(
        icon: DsIcons.moreVert,
        semanticLabel: 'More for ${row.name}',
        type: DsButtonType.text,
        onPressed: () {},
      ),
    ]),
  ),
];

Finder _rows() => find.byType(DsTableRow);

Color? _rowFill(WidgetTester tester, int index) {
  final container = tester.widget<Container>(
    find
        .descendant(of: _rows().at(index), matching: find.byType(Container))
        .first,
  );
  return (container.decoration as BoxDecoration?)?.color;
}

ColorScheme _colors(WidgetTester tester) =>
    tester.element(find.byType(Scaffold)).dsColors;

void main() {
  usePackageAssets();

  group('DsTable', () {
    testWidgets('data: header 56, rows 64, on Surface, no inset of its own', (
      tester,
    ) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(4),
          empty: _empty,
        ),
        width: 1184,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsTableHeaderRow)).height, 56);
      expect(_rows(), findsNWidgets(4));
      expect(tester.getSize(_rows().first).height, 64);
      // The rows span the whole table (the fixed columns sum 1064).
      expect(
        tester.getRect(find.byType(DsTableHeaderRow)).topLeft,
        tester.getRect(find.byType(DsTable<_Person>)).topLeft,
      );
      expect(tester.getSize(_rows().first).width, 1184);
      final surface = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(DsTable<_Person>),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(surface.color, _colors(tester).surface);
      expect(find.text('Person 2'), findsOneWidget);
      expect(find.text('user_2'), findsOneWidget);
      expect(find.text('Active'), findsNWidgets(4));
    });

    testWidgets('long cell text wraps and the row grows past 64', (
      tester,
    ) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: [_Person(1, 'A very long participant name ' * 6)],
          empty: _empty,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_rows().first).height, greaterThan(64));
      final name = tester.widget<Text>(
        find.textContaining('A very long participant name'),
      );
      expect(name.maxLines, isNull);
      expect(name.overflow, isNot(TextOverflow.ellipsis));
    });

    testWidgets('a wrapped label of an end column ends with its numbers', (
      tester,
    ) async {
      await _pump(
        tester,
        DsTable<int>(
          columns: [
            DsTableColumn(
              label: 'Event views of the day',
              width: 120,
              alignment: DsTableAlignment.end,
              cellBuilder: (_, row) => DsTableCell.text('$row'),
            ),
          ],
          rows: const [1],
          empty: _empty,
        ),
      );
      expect(
        tester.widget<Text>(find.text('Event views of the day')).textAlign,
        TextAlign.end,
      );
    });

    testWidgets('the retry of an error hugs its label', (tester) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: const [],
          empty: _empty,
          error: DsTableMessage(
            title: 'Failed',
            actionLabel: 'Retry',
            onAction: () {},
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(DsButton)).width,
        lessThan(300),
      );
    });

    testWidgets('a flex column takes the leftover width', (tester) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(cityFlex: 1),
          rows: _people(1),
          empty: _empty,
        ),
        width: 1400,
      );
      // Fixed columns 320 + 160 + 200 + 128.
      final city = find.ancestor(
        of: find.text('Almaty'),
        matching: find.byType(SizedBox),
      );
      expect(tester.getSize(city.first).width, 1400 - 320 - 160 - 200 - 128);
    });

    testWidgets('narrow: columns keep widths and scroll horizontally', (
      tester,
    ) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(3),
          empty: _empty,
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_rows().first).width, 1064);
      final headerBefore = tester.getTopLeft(find.text('Participant'));
      final rowBefore = tester.getTopLeft(find.text('Person 0'));
      await tester.drag(find.text('Person 0'), const Offset(-300, 0));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Participant')).dx,
        lessThan(headerBefore.dx),
      );
      expect(
        tester.getTopLeft(find.text('Person 0')).dx - rowBefore.dx,
        tester.getTopLeft(find.text('Participant')).dx - headerBefore.dx,
      );
    });

    testWidgets('the horizontal scrollbar has its own strip under the rows', (
      tester,
    ) async {
      Future<double> stripAt(double width) async {
        await _pump(
          tester,
          DsTable<_Person>(
            columns: _columns(),
            rows: _people(3),
            empty: _empty,
          ),
          width: width,
        );
        return tester.getRect(find.byType(DsTable<_Person>)).bottom -
            tester.getRect(_rows().last).bottom;
      }

      expect(await stripAt(720), DsSpacing.spacing12);
      // Nothing to scroll: no strip.
      expect(await stripAt(1200), 0);
    });

    testWidgets('bounded height: the header row stays while rows scroll', (
      tester,
    ) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(30),
          empty: _empty,
        ),
        boxHeight: 500,
      );
      expect(tester.takeException(), isNull);
      final header = tester.getTopLeft(find.byType(DsTableHeaderRow));
      final first = tester.getTopLeft(find.text('Person 0'));
      await tester.drag(find.text('Person 2'), const Offset(0, -200));
      await tester.pump();
      expect(tester.getTopLeft(find.byType(DsTableHeaderRow)), header);
      expect(tester.getTopLeft(find.text('Person 0')).dy, lessThan(first.dy));
    });

    testWidgets('unbounded height: the table grows with its rows', (
      tester,
    ) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(30),
          empty: _empty,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_rows(), findsNWidgets(30));
    });

    testWidgets('sort: header button, arrow and announced order', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var sorts = 0;
      Future<void> pumpSorted({required bool ascending}) => _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(onSortName: () => sorts++),
          rows: _people(2),
          empty: _empty,
          sortColumnIndex: 0,
          sortAscending: ascending,
        ),
      );
      await pumpSorted(ascending: true);
      await tester.tap(find.text('Participant'));
      expect(sorts, 1);
      expect(
        find.byWidgetPredicate(
          (w) => w is DsIcon && w.icon == DsIcons.expandLess,
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.text('Participant')),
        matchesSemantics(
          label: 'Participant',
          value: 'Sorted ascending',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      await pumpSorted(ascending: false);
      expect(
        find.byWidgetPredicate(
          (w) => w is DsIcon && w.icon == DsIcons.expandMore,
        ),
        findsOneWidget,
      );
      // An unsortable header is not a button.
      expect(
        tester.getSemantics(find.text('Status')),
        isNot(matchesSemantics(isButton: true)),
      );
      semantics.dispose();
    });

    testWidgets('selection: row checkbox, select-all states, disabled rows', (
      tester,
    ) async {
      final people = _people(3);
      Set<_Person>? changed;
      Future<void> pumpSelected(Set<_Person> selected) => _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: people,
          empty: _empty,
          selected: selected,
          onSelectionChanged: (value) => changed = value,
          isRowEnabled: (row) => row.id != 2,
        ),
      );
      DsCheckboxSelection header() => tester
          .widget<DsCheckbox>(
            find.byWidgetPredicate(
              (w) => w is DsCheckbox && w.semanticLabel == 'Select all rows',
            ),
          )
          .selection;
      Finder rowBoxes() => find.byWidgetPredicate(
        (w) => w is DsCheckbox && w.semanticLabel == 'Select row',
      );

      await pumpSelected({});
      expect(header(), DsCheckboxSelection.unchecked);
      await tester.tap(rowBoxes().at(1));
      expect(changed, {people[1]});
      await tester.tap(find.bySemanticsLabel('Select all rows'));
      expect(changed, {people[0], people[1]});

      await pumpSelected({people[0]});
      expect(header(), DsCheckboxSelection.indeterminate);

      await pumpSelected({people[0], people[1]});
      expect(header(), DsCheckboxSelection.checked);
      await tester.tap(find.bySemanticsLabel('Select all rows'));
      expect(changed, isEmpty);

      // The disabled row ignores its checkbox.
      changed = null;
      await tester.tap(rowBoxes().at(2), warnIfMissed: false);
      expect(changed, isNull);
    });

    testWidgets('bulk bar only while rows are selected', (tester) async {
      Future<void> pumpSelected(Set<_Person> selected) => _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(2),
          empty: _empty,
          selected: selected,
          onSelectionChanged: (_) {},
          bulkLabel: 'Selected: ${selected.length}',
          bulkActions: [
            DsButton(
              label: 'Block',
              type: DsButtonType.outlined,
              size: DsButtonSize.small,
              onPressed: () {},
            ),
          ],
        ),
      );
      await pumpSelected({});
      expect(find.text('Selected: 0'), findsNothing);
      await pumpSelected({const _Person(0, '')});
      expect(find.text('Selected: 1'), findsOneWidget);
      expect(find.text('Block'), findsOneWidget);
      final bar = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('Selected: 1'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (bar.decoration as BoxDecoration?)?.color,
        _colors(tester).secondaryContainer,
      );
    });

    group('bulk bar (draft A, compact)', () {
      Set<_Person>? changed;

      Future<void> pumpBar(
        WidgetTester tester, {
        double width = 1280,
        double textScale = 1,
      }) {
        changed = null;
        return _pump(
          tester,
          MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: DsTable<_Person>(
              columns: _columns(),
              rows: _people(3),
              empty: _empty,
              selected: {const _Person(0, ''), const _Person(1, '')},
              onSelectionChanged: (value) => changed = value,
              bulkLabel: 'Selected: 2',
              bulkActions: [
                // Default `expand: true`: the bar still keeps it hugging.
                DsButton(
                  label: 'Block',
                  type: DsButtonType.outlined,
                  size: DsButtonSize.small,
                  onPressed: () {},
                ),
                DsButton(
                  label: 'Delete',
                  type: DsButtonType.outlined,
                  size: DsButtonSize.small,
                  tone: DsActionTone.destructive,
                  leadingIcon: DsIcons.trash,
                  expand: false,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          width: width,
        );
      }

      Rect button(WidgetTester tester, String label) =>
          tester.getRect(find.widgetWithText(DsButton, label));

      testWidgets('is 56 high at text scale 1', (tester) async {
        await pumpBar(tester);
        expect(tester.getSize(find.byType(DsTableBulkBar)).height, 56);
        expect(
          tester.getSize(
            find.byWidgetPredicate(
              (w) => w is DsIconButton && w.icon == DsIcons.close,
            ),
          ),
          const Size.square(DsSize.buttonSmall),
        );
      });

      testWidgets('actions hug their labels on one row at 1280', (
        tester,
      ) async {
        await pumpBar(tester);
        final bar = tester.getRect(find.byType(DsTableBulkBar));
        final label = tester.getRect(find.text('Selected: 2'));
        final block = button(tester, 'Block');
        final delete = button(tester, 'Delete');
        // Hugging: far from the bar width, and in label order at the end.
        expect(block.width, lessThan(bar.width / 4));
        expect(delete.width, lessThan(bar.width / 4));
        expect(block.right + DsSpacing.spacing8, closeTo(delete.left, 0.01));
        expect(delete.right, closeTo(bar.right - DsSpacing.spacing12, 0.01));
        expect(label.left, greaterThan(bar.left + DsSize.buttonSmall));
        // One row, centred vertically.
        for (final rect in [block, delete, label]) {
          expect(rect.center.dy, closeTo(bar.center.dy, 0.01));
        }
      });

      testWidgets('the clear button is named and clears the selection', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpBar(tester);
        expect(find.bySemanticsLabel('Clear selection'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Clear selection'));
        expect(changed, isEmpty);
        semantics.dispose();
      });

      testWidgets('actions wrap under the label at 320 without overflow', (
        tester,
      ) async {
        await pumpBar(tester, width: 320);
        expect(tester.takeException(), isNull);
        final bar = tester.getRect(find.byType(DsTableBulkBar));
        final label = tester.getRect(find.text('Selected: 2'));
        final block = button(tester, 'Block');
        final delete = button(tester, 'Delete');
        expect(block.top, greaterThan(label.bottom));
        expect(block.left, closeTo(label.left, 0.01));
        for (final rect in [block, delete]) {
          expect(bar.contains(rect.topLeft), isTrue);
          expect(rect.right, lessThanOrEqualTo(bar.right));
          expect(rect.bottom, lessThanOrEqualTo(bar.bottom));
        }
      });

      testWidgets('grows with large text without overflow', (tester) async {
        await pumpBar(tester, textScale: 2);
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(DsTableBulkBar)).height,
          greaterThan(56),
        );
      });
    });

    testWidgets('row states: hover, press, selected, disabled', (
      tester,
    ) async {
      final taps = <int>[];
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(3),
          empty: _empty,
          selected: {const _Person(1, '')},
          onSelectionChanged: (_) {},
          onRowTap: (row) => taps.add(row.id),
          isRowEnabled: (row) => row.id != 2,
        ),
      );
      final colors = _colors(tester);
      expect(_rowFill(tester, 0), colors.surface);
      expect(_rowFill(tester, 1), colors.surfaceContainerHighest);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Almaty').first));
      await tester.pump();
      expect(_rowFill(tester, 0), colors.surfaceContainerHigh);

      final press = await tester.startGesture(
        tester.getCenter(find.text('Almaty').first),
      );
      await tester.pump();
      expect(_rowFill(tester, 0), colors.surfaceContainerHighest);
      await press.up();
      expect(taps, [0]);

      // Disabled: 38 % and no taps.
      expect(
        tester
            .widget<Opacity>(
              find
                  .descendant(
                    of: _rows().at(2),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity,
        DsState.disabledContent,
      );
      await tester.tap(find.text('Person 2'), warnIfMissed: false);
      expect(taps, [0]);
    });

    testWidgets('keyboard: arrows, Home, End, Enter, Space, focus ring', (
      tester,
    ) async {
      final taps = <int>[];
      final toggles = <Set<_Person>>[];
      final people = _people(4);
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: people,
          empty: _empty,
          selected: const {},
          onSelectionChanged: toggles.add,
          onRowTap: (row) => taps.add(row.id),
          isRowEnabled: (row) => row.id != 2,
        ),
      );
      FocusNode node(int i) =>
          tester.widget<DsTableRow>(_rows().at(i)).focusNode;
      node(0).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(node(1).hasFocus, isTrue);
      // Row 2 is disabled and skipped.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(node(3).hasFocus, isTrue);
      final ring = tester.widget<Container>(
        find
            .descendant(of: _rows().at(3), matching: find.byType(Container))
            .first,
      );
      expect(
        (ring.foregroundDecoration as BoxDecoration?)?.border?.top.color,
        _colors(tester).primary,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(node(3).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(node(0).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(node(3).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, [3]);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(toggles, [
        {people[3]},
      ]);
    });

    testWidgets('row semantics: selected state and button', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(2),
          empty: _empty,
          selected: {const _Person(0, '')},
          onSelectionChanged: (_) {},
          onRowTap: (_) {},
        ),
      );
      expect(
        tester.getSemantics(_rows().first),
        isSemantics(isSelected: true, isButton: true),
      );
      semantics.dispose();
    });

    testWidgets('loading: skeleton rows, announcement, pagination kept', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: const [],
          empty: _empty,
          loading: true,
          loadingRowCount: 5,
          selected: const {},
          onSelectionChanged: (_) {},
          pagination: const Text('pagination'),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(DsTableSkeletonRow), findsNWidgets(5));
      expect(_rows(), findsNothing);
      expect(find.bySemanticsLabel('Loading table'), findsOneWidget);
      expect(find.text('pagination'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('empty and error: status texts, retry, no pagination', (
      tester,
    ) async {
      var retries = 0;
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: const [],
          empty: _empty,
          pagination: const Text('pagination'),
        ),
      );
      expect(find.text('No participants yet'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is DsIcon && w.icon == DsIcons.statusEmpty,
        ),
        findsOneWidget,
      );
      expect(find.text('pagination'), findsNothing);
      expect(find.byType(DsTableHeaderRow), findsOneWidget);

      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(2),
          empty: _empty,
          loading: true,
          error: DsTableMessage(
            title: 'Could not load the table',
            description: 'Check the connection and try again.',
            actionLabel: 'Retry',
            onAction: () => retries++,
          ),
          pagination: const Text('pagination'),
        ),
      );
      expect(find.text('Could not load the table'), findsOneWidget);
      expect(find.text('No participants yet'), findsNothing);
      expect(find.byType(DsTableSkeletonRow), findsNothing);
      expect(find.text('pagination'), findsNothing);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });

    testWidgets('refreshing: rows stay with a progress line', (tester) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: _people(2),
          empty: _empty,
          loading: true,
        ),
      );
      expect(_rows(), findsNWidgets(2));
      expect(find.byType(DsTableSkeletonRow), findsNothing);
      expect(find.byType(DsProgress), findsOneWidget);
      expect(
        tester.getSize(find.byType(DsProgress)).height,
        DsSpacing.spacing4,
      );
    });

    testWidgets('focus follows the data row when rows are sorted', (
      tester,
    ) async {
      final people = _people(3);
      Future<void> pumpRows(List<_Person> rows) => _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: rows,
          empty: _empty,
          onRowTap: (_) {},
        ),
      );
      await pumpRows(people);
      tester.widget<DsTableRow>(_rows().at(1)).focusNode.requestFocus();
      await tester.pump();
      await pumpRows(people.reversed.toList());
      await tester.pump();
      final focused = tester.widget<DsTableRow>(
        find.ancestor(
          of: find.text('Person 1'),
          matching: find.byType(DsTableRow),
        ),
      );
      expect(focused.focusNode.hasFocus, isTrue);
      // Shrinking rows disposes the gone rows' nodes after the frame.
      await pumpRows([people.first]);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_rows(), findsOneWidget);
    });

    testWidgets('bulk bar counts only this page; hidden in Empty / Error', (
      tester,
    ) async {
      Future<void> pumpTable({
        required List<_Person> rows,
        DsTableMessage? error,
      }) => _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: rows,
          empty: _empty,
          error: error,
          selected: {const _Person(99, '')},
          onSelectionChanged: (_) {},
          bulkLabel: 'Selected',
        ),
      );
      await pumpTable(rows: _people(2));
      expect(find.text('Selected'), findsNothing);
      await pumpTable(rows: const []);
      expect(find.text('Selected'), findsNothing);
      await pumpTable(
        rows: [const _Person(99, 'Kept')],
        error: const DsTableMessage(title: 'Failed'),
      );
      expect(find.text('Selected'), findsNothing);
    });

    testWidgets('short bounded height: the status block scrolls', (
      tester,
    ) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: const [],
          empty: _empty,
          error: DsTableMessage(
            title: 'Could not load the table',
            description: 'Check the connection and try again. ' * 6,
            actionLabel: 'Retry',
            onAction: () {},
          ),
        ),
        width: 400,
        boxHeight: 200,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keys that move nothing bubble; Space without selection', (
      tester,
    ) async {
      final bubbled = <LogicalKeyboardKey>[];
      final taps = <int>[];
      await _pump(
        tester,
        Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) bubbled.add(event.logicalKey);
            return KeyEventResult.handled;
          },
          child: DsTable<_Person>(
            columns: _columns(),
            rows: _people(2),
            empty: _empty,
            onRowTap: (row) => taps.add(row.id),
          ),
        ),
      );
      tester.widget<DsTableRow>(_rows().at(1)).focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(bubbled, [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.end]);
      expect(taps, isEmpty);
    });

    testWidgets('selection-only rows: tap and Enter toggle', (tester) async {
      final changes = <Set<_Person>>[];
      final people = _people(2);
      await _pump(
        tester,
        DsTable<_Person>(
          columns: _columns(),
          rows: people,
          empty: _empty,
          selected: const {},
          onSelectionChanged: changes.add,
        ),
      );
      await tester.tap(find.text('Person 0'));
      tester.widget<DsTableRow>(_rows().at(1)).focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(changes, [
        {people[0]},
        {people[1]},
      ]);
    });

    testWidgets('flex shares never make the rows scroll', (tester) async {
      await _pump(
        tester,
        DsTable<_Person>(
          columns: [
            for (var i = 0; i < 3; i++)
              DsTableColumn<_Person>(
                label: 'Column $i',
                width: 100,
                flex: 1,
                cellBuilder: (context, row) => DsTableCell.text(row.name),
              ),
          ],
          rows: _people(1),
          empty: _empty,
        ),
        width: 1000.3,
      );
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(DsTable<_Person>),
                  matching: find.byWidgetPredicate(
                    (w) => w is Scrollable && w.axis == Axis.horizontal,
                  ),
                )
                .first,
          )
          .position;
      expect(position.maxScrollExtent, 0);
    });

    testWidgets('header slot and unbounded width fallback', (tester) async {
      await _pump(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DsTable<_Person>(
            columns: _columns(),
            rows: _people(1),
            empty: _empty,
            header: const DsTableHeader(title: 'Participants'),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(DsTable<_Person>)).width,
        DsSize.tableDefaultWidth,
      );
      expect(find.text('Participants'), findsOneWidget);
    });
  });

  group('DsTableCell', () {
    testWidgets('kinds: paddings and styles', (tester) async {
      await _pump(
        tester,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DsTableCell.text('Text'),
            DsTableCell.date('30.10.2026'),
            DsTableCell.user('Aidana'),
            DsTableCell.custom(Text('Custom')),
            DsTableCell.actions([Text('A'), Text('B')]),
          ],
        ),
      );
      final colors = _colors(tester);
      EdgeInsetsGeometry padding(String text) => tester
          .widget<Padding>(
            find
                .ancestor(of: find.text(text), matching: find.byType(Padding))
                .first,
          )
          .padding;
      expect(
        padding('Text'),
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      );
      expect(
        padding('A'),
        const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
      );
      expect(
        tester.widget<Text>(find.text('Text')).style?.color,
        colors.onSurface,
      );
      expect(tester.widget<Text>(find.text('30.10.2026')).overflow, isNull);
      // User without a secondary line: one text and a small avatar.
      expect(
        tester.widget<DsAvatar>(find.byType(DsAvatar)).size,
        DsAvatarSize.small,
      );
      expect(find.text('Aidana'), findsOneWidget);
      expect(find.text('Custom'), findsOneWidget);
    });
  });

  group('DsTableCell actions', () {
    testWidgets('actions wider than the column wrap, without overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 240,
            child: DsTableCell.actions([
              for (final label in ['Отключить', 'Новая ссылка', 'Выйти'])
                DsButton(
                  label: label,
                  type: DsButtonType.outlined,
                  size: DsButtonSize.small,
                  onPressed: () {},
                ),
            ]),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final tops = {
        for (final button in tester.widgetList(find.byType(DsButton)))
          tester.getTopLeft(find.byWidget(button)).dy,
      };
      expect(tops.length, greaterThan(1), reason: 'a second line of actions');
      expect(
        tester.getSize(find.byType(DsTableCell)).width,
        lessThanOrEqualTo(240),
      );
    });

    testWidgets('text: a secondary line and a status after the value', (
      tester,
    ) async {
      await _pump(
        tester,
        const SizedBox(
          width: 400,
          child: DsTableCell.text(
            'Dana',
            secondary: 'Admin',
            emphasized: true,
            isAlert: true,
            status: DsStatusLabel(label: 'Emergency'),
          ),
        ),
      );
      final value = tester.getRect(find.text('Dana'));
      final secondary = tester.getRect(find.text('Admin'));
      final status = tester.getRect(find.byType(DsStatusLabel));
      expect(value.left, 16);
      expect(secondary.left, value.left);
      expect(secondary.top, greaterThan(value.bottom));
      expect(status.left, value.right + DsSpacing.spacing8);
      expect(status.center.dy, closeTo(value.center.dy, 0.5));
      final style = tester.widget<Text>(find.text('Dana')).style;
      final context = tester.element(find.text('Dana'));
      expect(style?.color, _colors(tester).error);
      expect(
        style?.fontWeight,
        context.dsTextEmphasized.bodyMedium.fontWeight,
      );
    });

    testWidgets('the first action lines up with the column label', (
      tester,
    ) async {
      Future<void> pumpActions(Widget action) => _pump(
        tester,
        SizedBox(width: 400, child: DsTableCell.actions([action])),
      );
      // 16 is where the header cell puts the label of the column.
      await pumpActions(
        DsButton(
          label: 'Change',
          type: DsButtonType.text,
          size: DsButtonSize.small,
          onPressed: () {},
        ),
      );
      expect(tester.getRect(find.text('Change')).left, 16);
      await pumpActions(
        DsButton(
          label: 'Change',
          type: DsButtonType.outlined,
          size: DsButtonSize.small,
          onPressed: () {},
        ),
      );
      expect(tester.getRect(find.byType(DsButton)).left, 16);
      await pumpActions(
        DsTableRowMenu(
          semanticLabel: 'More',
          items: [DsMenuItem(label: 'Open', onSelected: () {})],
        ),
      );
      expect(tester.getRect(find.byType(DsIcon)).left, 16);
    });

    testWidgets('actions that fit stay on one line', (tester) async {
      await _pump(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: DsTableCell.actions([
            // The default button fills the width it is given; in the
            // cell it hugs its label.
            for (final label in ['Edit', 'Remove'])
              DsButton(
                label: label,
                type: DsButtonType.text,
                size: DsButtonSize.small,
                onPressed: () {},
              ),
          ]),
        ),
      );

      final tops = {
        for (final button in tester.widgetList(find.byType(DsButton)))
          tester.getTopLeft(find.byWidget(button)).dy,
      };
      expect(tops, hasLength(1));
    });
  });

  group('DsTableHeader', () {
    Widget header() => DsTableHeader(
      title: 'Participants',
      description: 'View and manage records',
      recordCount: 48,
      actions: [DsButton(label: 'Add', onPressed: () {})],
      searchLabel: 'Search',
      search: const DsTextField(label: 'Search field'),
      filters: const [Text('From'), Text('To')],
      filtersAction: DsButton(
        label: 'Filters',
        type: DsButtonType.outlined,
        onPressed: () {},
      ),
    );

    testWidgets('regular: one filters row', (tester) async {
      await _pump(
        tester,
        SizedBox(width: 1120, child: header()),
        width: 1200,
      );
      expect(tester.takeException(), isNull);
      final searchY = tester.getBottomLeft(find.byType(DsTextField)).dy;
      expect(tester.getBottomLeft(find.text('To')).dy, closeTo(searchY, 1));
      expect(tester.getSize(find.text('From').hitTestable()).width, isPositive);
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.text('From'),
                    matching: find.byType(SizedBox),
                  )
                  .first,
            )
            .width,
        DsSize.tableFilterWidth,
      );
      expect(find.text('48'), findsOneWidget);
      final title = tester.widget<Text>(find.text('Participants'));
      expect(
        title.style?.fontSize,
        tester.element(find.text('Participants')).dsText.titleLarge?.fontSize,
      );
    });

    testWidgets('compact below 840: filters in a second row', (tester) async {
      await _pump(tester, SizedBox(width: 688, child: header()), width: 800);
      expect(tester.takeException(), isNull);
      final searchBottom = tester.getBottomLeft(find.byType(DsTextField)).dy;
      expect(
        tester.getTopLeft(find.text('From')).dy,
        greaterThan(searchBottom),
      );
      expect(
        tester.getTopLeft(find.text('To')).dy,
        tester.getTopLeft(find.text('From')).dy,
      );
    });

    testWidgets('regular falls back to compact when filters do not fit', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 1000,
          child: DsTableHeader(
            search: const DsTextField(label: 'Search field'),
            filters: const [Text('A'), Text('B'), Text('C')],
            filtersAction: DsButton(label: 'Filters', onPressed: () {}),
            actions: [
              for (var i = 0; i < 6; i++)
                DsButton(label: 'Action $i', onPressed: () {}),
            ],
            title: 'Participants',
          ),
        ),
        width: 1100,
      );
      expect(tester.takeException(), isNull);
      // Compact: the filters sit under the search.
      expect(
        tester.getTopLeft(find.text('A')).dy,
        greaterThan(tester.getBottomLeft(find.byType(DsTextField)).dy),
      );
    });

    testWidgets('missing parts take no space', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          width: 1120,
          child: DsTableHeader(title: 'Participants'),
        ),
      );
      expect(
        tester.getSize(find.byType(DsTableHeader)).height,
        tester.getSize(find.text('Participants')).height,
      );
    });

    testWidgets('narrow 320 with every part: no overflow', (tester) async {
      await _pump(tester, header(), width: 320);
      expect(tester.takeException(), isNull);
    });

    testWidgets('actions hug their labels on a wide header', (tester) async {
      await _pump(
        tester,
        SizedBox(width: 1120, child: header()),
        width: 1200,
      );
      final button = tester.getSize(find.widgetWithText(DsButton, 'Add'));
      expect(button.width, lessThan(1120 / 4));
    });

    testWidgets('actions sit flush with the end, beside the title', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 1120,
          child: DsTableHeader(
            title: 'Users',
            recordCount: 48,
            actions: [
              for (final label in ['Refresh', 'Deletions', 'Staff accounts'])
                DsButton(
                  label: label,
                  type: DsButtonType.outlined,
                  expand: false,
                  onPressed: () {},
                ),
            ],
          ),
        ),
        width: 1200,
      );
      final header = tester.getRect(find.byType(DsTableHeader));
      final title = tester.getRect(find.text('Users'));
      final refresh = tester.getRect(
        find.widgetWithText(DsButton, 'Refresh'),
      );
      final last = tester.getRect(
        find.widgetWithText(DsButton, 'Staff accounts'),
      );
      // One line, with the last action at the end of the header.
      expect(last.right, closeTo(header.right, 0.5));
      expect(last.center.dy, closeTo(refresh.center.dy, 0.5));
      expect(title.left, closeTo(header.left, 0.5));
    });

    testWidgets('actions that do not fit wrap and stay at the end', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 600,
          child: DsTableHeader(
            title: 'Moderation queue',
            actions: [
              for (var i = 0; i < 6; i++)
                DsButton(
                  label: 'Action $i',
                  expand: false,
                  onPressed: () {},
                ),
            ],
          ),
        ),
        width: 700,
      );
      expect(tester.takeException(), isNull);
      final header = tester.getRect(find.byType(DsTableHeader));
      final first = tester.getRect(
        find.widgetWithText(DsButton, 'Action 0'),
      );
      final last = tester.getRect(find.widgetWithText(DsButton, 'Action 5'));
      expect(last.top, greaterThan(first.top));
      expect(last.right, closeTo(header.right, 0.5));
    });

    testWidgets('without a search the filters and toggles start at the left', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 1120,
          child: DsTableHeader(
            title: 'Places',
            filters: const [Text('State')],
            toggles: [
              DsCheckbox(
                label: 'Not confirmed',
                selection: DsCheckboxSelection.unchecked,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
        width: 1200,
      );
      final header = tester.getRect(find.byType(DsTableHeader));
      final toggle = tester.getRect(find.byType(DsCheckbox));
      expect(
        tester.getTopLeft(find.text('State')).dx,
        closeTo(header.left, 0.5),
      );
      expect(
        toggle.left,
        closeTo(
          header.left + DsSize.tableFilterWidth + DsSpacing.spacing12,
          0.5,
        ),
      );
    });

    testWidgets('a label longer than the actions share: no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 328,
          child: DsTableHeader(
            title: 'Action log',
            description: 'Every action of staff and of the system.',
            recordCount: 48,
            actions: [
              DsButton(
                label: 'Refresh',
                type: DsButtonType.text,
                onPressed: () {},
              ),
              DsButton(
                label: 'Filters (on) with a much longer label',
                type: DsButtonType.outlined,
                expand: false,
                onPressed: () {},
              ),
            ],
          ),
        ),
        width: 400,
      );
      expect(tester.takeException(), isNull);
      final header = tester.getRect(find.byType(DsTableHeader));
      for (final label in [
        'Refresh',
        'Filters (on) with a much longer label',
      ]) {
        final button = tester.getRect(find.widgetWithText(DsButton, label));
        expect(button.right, lessThanOrEqualTo(header.right));
        expect(button.width, isPositive);
      }
    });
  });
}
