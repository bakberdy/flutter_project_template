import 'package:design_system/design_system.dart';
import 'package:design_system/src/desktop/navigation/internal/ds_page_number.dart';
import 'package:design_system/src/desktop/navigation/internal/ds_page_window.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 1200,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = Size(width, 800);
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
          body: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );
}

/// The page numbers shown, null for "…".
List<int?> _shown(WidgetTester tester) {
  final row = find
      .ancestor(
        of: find.byType(DsPageNumber).first,
        matching: find.byType(Row),
      )
      .first;
  return [
    for (final element
        in find
            .descendant(
              of: row,
              matching: find.byWidgetPredicate(
                (w) => w is DsPageNumber || (w is Text && w.data == '…'),
              ),
            )
            .evaluate())
      switch (element.widget) {
        DsPageNumber(:final page) => page,
        _ => null,
      },
  ];
}

DsIconButton _arrow(WidgetTester tester, DsIcons icon) =>
    tester.widget<DsIconButton>(
      find.byWidgetPredicate((w) => w is DsIconButton && w.icon == icon),
    );

void main() {
  usePackageAssets();

  group('DsPageWindow', () {
    test('Figma First and Middle windows, gaps of one page filled', () {
      expect(DsPageWindow.of(0, 12), [0, 1, null, 10, 11]);
      expect(DsPageWindow.of(5, 12), [0, 1, null, 5, null, 10, 11]);
      expect(DsPageWindow.of(11, 12), [0, 1, null, 10, 11]);
      expect(DsPageWindow.of(3, 12), [0, 1, 2, 3, null, 10, 11]);
      expect(DsPageWindow.of(0, 1), [0]);
      expect(DsPageWindow.of(1, 3), [0, 1, 2]);
      expect(DsPageWindow.of(2, 5), [0, 1, 2, 3, 4]);
    });
  });

  group('DsDesktopPagination', () {
    Future<List<int>> pumpAt(
      WidgetTester tester,
      int index, {
      bool loading = false,
      bool enabled = true,
      double width = 1200,
      String? range = '1–4 of 48',
      TextDirection direction = TextDirection.ltr,
    }) async {
      final calls = <int>[];
      await _pump(
        tester,
        DsDesktopPagination(
          currentIndex: index,
          pageCount: 12,
          onChanged: calls.add,
          rangeLabel: range,
          loading: loading,
          enabled: enabled,
        ),
        width: width,
        direction: direction,
      );
      return calls;
    }

    testWidgets('layout: on Surface, no inset, range, 40 high controls', (
      tester,
    ) async {
      await pumpAt(tester, 0);
      expect(tester.takeException(), isNull);
      final pagination = tester.getRect(find.byType(DsDesktopPagination));
      final next = tester.getRect(find.byType(DsIconButton).last);
      expect(pagination.height, DsSize.buttonSmall);
      // The last arrow ends where the table above ends.
      expect(next.right, pagination.right);
      expect(find.text('1–4 of 48'), findsOneWidget);
      expect(
        tester.getSize(find.byType(DsPageNumber).first),
        const Size(40, 40),
      );
    });

    testWidgets('First / Middle / Last: numbers and arrows', (tester) async {
      await pumpAt(tester, 0);
      expect(_shown(tester), [1, 2, null, 11, 12]);
      expect(_arrow(tester, DsIcons.arrowBack).onPressed, isNull);
      expect(_arrow(tester, DsIcons.arrowForward).onPressed, isNotNull);

      await pumpAt(tester, 5);
      expect(_shown(tester), [1, 2, null, 6, null, 11, 12]);

      await pumpAt(tester, 11);
      expect(_arrow(tester, DsIcons.arrowForward).onPressed, isNull);
    });

    testWidgets('taps: page number, arrows; selected page is tonal', (
      tester,
    ) async {
      final calls = await pumpAt(tester, 5);
      await tester.tap(find.text('11'));
      await tester.tap(find.text('6'));
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is DsIconButton && w.icon == DsIcons.arrowForward,
        ),
      );
      expect(calls, [10, 6]);
      final selected = tester.widget<Container>(
        find
            .descendant(
              of: find.byWidgetPredicate(
                (w) => w is DsPageNumber && w.selected,
              ),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (selected.decoration as BoxDecoration?)?.color,
        tester.element(find.text('6')).dsColors.surfaceContainerHighest,
      );
    });

    testWidgets('loading: progress, everything disabled', (tester) async {
      final calls = await pumpAt(tester, 5, loading: true);
      expect(find.byType(DsProgress), findsOneWidget);
      expect(_arrow(tester, DsIcons.arrowBack).onPressed, isNull);
      expect(_arrow(tester, DsIcons.arrowForward).onPressed, isNull);
      await tester.tap(find.text('11'), warnIfMissed: false);
      expect(calls, isEmpty);
      expect(
        tester
            .widgetList<DsPageNumber>(find.byType(DsPageNumber))
            .every((number) => !number.enabled),
        isTrue,
      );
    });

    testWidgets('disabled: texts at 38 %, no taps', (tester) async {
      final calls = await pumpAt(tester, 5, enabled: false);
      final color = tester.widget<Text>(find.text('1–4 of 48')).style?.color;
      expect(color?.a, closeTo(DsState.disabledContent, 0.01));
      await tester.tap(find.text('11'), warnIfMissed: false);
      expect(calls, isEmpty);
      expect(find.byType(DsProgress), findsNothing);
    });

    testWidgets('keyboard: arrows, Home, End; mirrored in RTL', (
      tester,
    ) async {
      var calls = await pumpAt(tester, 5);
      Focus.of(tester.element(find.text('11'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(calls, [6, 4, 11, 0]);

      calls = await pumpAt(tester, 5, direction: TextDirection.rtl);
      Focus.of(tester.element(find.text('11'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(calls, [6]);

      // On the first page Home changes nothing and bubbles.
      calls = await pumpAt(tester, 0);
      Focus.of(tester.element(find.text('11'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(calls, isEmpty);
    });

    testWidgets('page numbers: "Page N", selected; range is live', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAt(tester, 5);
      expect(
        tester.getSemantics(
          find.byWidgetPredicate(
            (w) => w is DsPageNumber && w.page == 6,
          ),
        ),
        matchesSemantics(
          label: 'Page 6',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('1–4 of 48')),
        matchesSemantics(label: '1–4 of 48', isLiveRegion: true),
      );
      semantics.dispose();
    });

    testWidgets('page size: menu of sizes, hidden without label', (
      tester,
    ) async {
      final sizes = <int>[];
      await _pump(
        tester,
        DsDesktopPagination(
          currentIndex: 0,
          pageCount: 12,
          onChanged: (_) {},
          pageSizeLabel: 'Rows per page:',
          pageSize: 10,
          pageSizes: const [4, 10, 25],
          onPageSizeChanged: sizes.add,
        ),
      );
      expect(find.text('Rows per page:'), findsOneWidget);
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25'));
      await tester.pumpAndSettle();
      expect(sizes, [25]);

      await pumpAt(tester, 0);
      expect(find.text('Rows per page:'), findsNothing);
    });

    testWidgets('focus stays inside when the focused control turns off', (
      tester,
    ) async {
      final calls = <int>[];
      await _pump(
        tester,
        SelectionHost(onChanged: calls.add),
      );
      // Next on page 11 moves to the last page; Next turns disabled.
      Focus.of(
        tester.element(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is DsIconButton && w.icon == DsIcons.arrowForward,
            ),
            matching: find.byType(DsIcon),
          ),
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(calls, [11]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(calls, [11, 10]);
      // Selecting a focused page number keeps the keys working too.
      final second = find.byWidgetPredicate(
        (w) => w is DsPageNumber && w.page == 2,
      );
      Focus.of(
        tester.element(find.descendant(of: second, matching: find.text('2'))),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(calls.last, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(calls.last, 2);
    });

    testWidgets('page-size menu rows show no icon but the check', (
      tester,
    ) async {
      await _pump(
        tester,
        DsDesktopPagination(
          currentIndex: 0,
          pageCount: 12,
          onChanged: (_) {},
          pageSizeLabel: 'Rows per page:',
          pageSize: 10,
          pageSizes: const [4, 10, 25],
          onPageSizeChanged: (_) {},
        ),
      );
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      final menu = find.byType(DsMenu);
      final icons = tester
          .widgetList<DsIcon>(
            find.descendant(of: menu, matching: find.byType(DsIcon)),
          )
          .map((icon) => icon.icon);
      expect(icons, [DsIcons.check]);
    });

    testWidgets('narrow: stacked, numbers hidden, label fallback', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 480,
          child: DsDesktopPagination(
            currentIndex: 5,
            pageCount: 12,
            onChanged: (_) {},
            pageSizeLabel: 'Rows per page:',
            pageSize: 10,
            pageSizes: const [10, 25],
            onPageSizeChanged: (_) {},
          ),
        ),
        width: 480,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(DsPageNumber), findsNothing);
      expect(find.text('Page 6 of 12'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Page 6 of 12')).dy,
        greaterThan(tester.getBottomLeft(find.text('Rows per page:')).dy),
      );

      await pumpAt(tester, 5, width: 320);
      expect(tester.takeException(), isNull);
      expect(find.text('1–4 of 48'), findsOneWidget);
    });
  });
}

/// A pagination of 12 pages that feeds `onChanged` back, starting on
/// page 11 (index 10).
class SelectionHost extends StatefulWidget {
  const SelectionHost({required this.onChanged, super.key});

  final ValueChanged<int> onChanged;

  @override
  State<SelectionHost> createState() => _SelectionHostState();
}

class _SelectionHostState extends State<SelectionHost> {
  int _index = 10;

  @override
  Widget build(BuildContext context) => DsDesktopPagination(
    currentIndex: _index,
    pageCount: 12,
    onChanged: (index) {
      widget.onChanged(index);
      setState(() => _index = index);
    },
  );
}
