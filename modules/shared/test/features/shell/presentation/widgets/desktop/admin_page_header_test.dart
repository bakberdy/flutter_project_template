import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

SectionNavigation _navigation({
  int selected = 0,
  int count = 3,
  ValueChanged<String>? onOpened,
}) => SectionNavigation(
  semanticLabel: 'Metrics screens',
  selectedIndex: selected,
  links: [
    for (final label in [
      'Metrics',
      'Funnel',
      'Users from Kazakhstan',
    ].take(count))
      SectionLink(label: label, onPressed: () => onOpened?.call(label)),
  ],
);

DsButton _button(String label, DsButtonType type) =>
    DsButton(label: label, type: type, onPressed: () {});

void main() {
  usePackageAssets();

  Future<void> pumpPage(
    WidgetTester tester,
    Widget header, {
    double width = 1112,
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: const Size(1440, 900),
    textScale: textScale,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: header),
    ),
  );

  testWidgets('every block starts at the left edge; actions end at the right', (
    tester,
  ) async {
    await pumpPage(
      tester,
      AdminPageHeader(
        title: 'Attendance metrics',
        description: 'Attendance figures of a period.',
        note: 'Recalculated today',
        onBack: () {},
        navigation: _navigation(),
        actions: [
          _button('Refresh', DsButtonType.text),
          _button('Add', DsButtonType.primary),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    for (final finder in [
      find.byType(DsPressable),
      find.text('Attendance metrics'),
      find.text('Attendance figures of a period.'),
      find.text('Recalculated today'),
      find.byType(DsNavigationTab).first,
    ]) {
      expect(tester.getRect(finder).left, 0, reason: '$finder');
    }
    expect(tester.getRect(find.byType(DsButton).last).right, 1112);
    expect(
      {
        for (final button in tester.widgetList(find.byType(DsButton)))
          tester.getSize(find.byWidget(button)).height,
      },
      {DsSize.buttonMedium},
    );
    // Order: back, navigation, title, description, note.
    final tops = [
      tester.getTopLeft(find.text('Back')).dy,
      tester.getTopLeft(find.byType(SectionNavigation)).dy,
      tester.getTopLeft(find.text('Attendance metrics')).dy,
      tester.getTopLeft(find.text('Attendance figures of a period.')).dy,
      tester.getTopLeft(find.text('Recalculated today')).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('the title starts where a table and its header start', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Column(
        children: [
          const AdminPageHeader(title: 'Places', recordCount: 8),
          DsTable<int>(
            header: const DsTableHeader(title: 'By day'),
            columns: [
              DsTableColumn(
                label: 'Day',
                cellBuilder: (_, row) => DsTableCell.text('$row'),
              ),
            ],
            rows: const [1],
            empty: const DsTableMessage(title: 'Empty'),
          ),
        ],
      ),
    );
    expect(tester.getRect(find.text('Places')).left, 0);
    expect(tester.getRect(find.text('By day')).left, 0);
    expect(tester.getRect(find.byType(DsTable<int>)).left, 0);
    expect(find.text('8'), findsOneWidget);
  });

  testWidgets('status labels follow the title and wrap under a long one', (
    tester,
  ) async {
    Widget header(String title) => AdminPageHeader(
      title: title,
      recordCount: 2,
      labels: const [
        DsStatusLabel(label: 'Draft'),
        DsStatusLabel(label: 'Private'),
      ],
      actions: [_button('Refresh', DsButtonType.text)],
    );
    await pumpPage(tester, header('Terms'));
    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('Terms'));
    final draft = tester.getRect(find.byType(DsStatusLabel).first);
    final last = tester.getRect(find.byType(DsStatusLabel).last);
    expect(draft.left, greaterThan(title.right));
    expect(draft.center.dy, closeTo(title.center.dy, 1));
    expect(last.center.dy, closeTo(title.center.dy, 1));

    await pumpPage(tester, header('A long title ' * 8), width: 600);
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byType(DsStatusLabel).last).dy,
      greaterThan(tester.getTopLeft(find.textContaining('A long')).dy),
    );
  });

  testWidgets('back: a button above the title, with the name it is given', (
    tester,
  ) async {
    var backs = 0;
    final semantics = tester.ensureSemantics();
    await pumpPage(
      tester,
      AdminPageHeader(
        title: 'Case C-1',
        onBack: () => backs++,
        backLabel: 'Moderation queue',
      ),
    );
    await tester.tap(find.text('Moderation queue'));
    expect(backs, 1);
    expect(
      tester.getSemantics(find.text('Moderation queue')),
      isSemantics(label: 'Moderation queue', isButton: true),
    );
    expect(
      tester.getSemantics(find.text('Case C-1')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('navigation: links by content width, the shown one selected', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final opened = <String>[];
    await pumpPage(
      tester,
      AdminPageHeader(
        title: 'Title',
        navigation: _navigation(selected: 1, onOpened: opened.add),
      ),
    );
    final links = [
      for (final tab in tester.widgetList(find.byType(DsNavigationTab)))
        tester.getSize(find.byWidget(tab)).width,
    ];
    expect(links.reduce((a, b) => a + b), lessThan(1112));
    expect(
      tester.getSize(find.byType(SectionNavigation)).width,
      1112,
    );
    await tester.tap(find.text('Metrics'));
    await tester.tap(find.text('Funnel'));
    expect(opened, ['Metrics']);
    expect(
      tester.getSemantics(find.text('Funnel')),
      isSemantics(isLink: true, isSelected: true),
    );
    final landmark = tester.getSemantics(
      find.bySemanticsLabel('Metrics screens'),
    );
    expect(landmark.role, SemanticsRole.navigation);
    semantics.dispose();
  });

  testWidgets('navigation: arrows move focus, Enter opens', (tester) async {
    final opened = <String>[];
    await pumpPage(
      tester,
      AdminPageHeader(
        title: 'Title',
        navigation: _navigation(onOpened: opened.add),
      ),
    );
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    await pressKey(tester, LogicalKeyboardKey.enter);
    expect(opened, ['Funnel']);
  });

  testWidgets('a role with one screen sees no navigation', (tester) async {
    await pumpPage(
      tester,
      AdminPageHeader(title: 'Title', navigation: _navigation(count: 1)),
    );
    expect(find.byType(DsNavigationTab), findsNothing);
    expect(
      tester.getSize(find.byType(AdminPageHeader)).height,
      tester.getSize(find.text('Title')).height,
    );
  });

  testWidgets('narrow with 200 % text: no overflow', (tester) async {
    await pumpPage(
      tester,
      AdminPageHeader(
        title: 'A long title of a page that needs two lines',
        description: 'A description that is long enough to wrap as well.',
        onBack: () {},
        backLabel: 'A very long name of the page this one was opened from',
        navigation: _navigation(),
        actions: [
          _button('Refresh', DsButtonType.text),
          _button('Export CSV', DsButtonType.outlined),
          _button('Add', DsButtonType.primary),
        ],
      ),
      width: 560,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    await pumpPage(
      tester,
      AdminPageHeader(
        title: 'Metrics page',
        onBack: () {},
        navigation: _navigation(),
        actions: [_button('Refresh', DsButtonType.text)],
      ),
    );
    await expectAccessibilityGuidelines(tester);
  });
}
