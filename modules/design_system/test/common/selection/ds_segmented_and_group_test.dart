import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'selection_harness.dart';

void main() {
  const segments = [
    DsSegment(label: 'Список'),
    DsSegment(label: 'Карта', icon: DsIcons.mapPin),
    DsSegment(label: 'Календарь'),
  ];

  group('DsSegmentedControl', () {
    testWidgets('tap selects; a repeated tap keeps the selection', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = Calls<int>();
      await pumpAction(
        tester,
        DsSegmentedControl(
          segments: segments,
          selectedIndex: 0,
          onChanged: calls.add,
        ),
      );
      await tester.tap(find.text('Список'));
      await tester.tap(find.text('Календарь'));
      expect(calls.values, [2]);
      expect(
        tester.getSemantics(
          find.ancestor(
            of: find.text('Список'),
            matching: find.byType(InkWell),
          ),
        ),
        isSemantics(
          label: 'Список',
          isButton: true,
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('fills its parent and shares the width equally', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsSegmentedControl(
          segments: segments,
          selectedIndex: 0,
          onChanged: (_) {},
        ),
      );
      final container = tester.getRect(find.byType(DsSegmentedControl));
      expect(container.width, 440);
      expect(container.height, 40 + 2 * 4);
      final items = tester
          .widgetList(find.byType(DsActionFrame))
          .map((item) => tester.getRect(find.byWidget(item)))
          .toList();
      expect(items, hasLength(3));
      expect(items.first.left - container.left, 4);
      expect(items[1].left - items.first.right, 4);
      const width = (440 - 2 * 4 - 2 * 4) / 3;
      for (final item in items) {
        expect(item.width, moreOrLessEquals(width));
        expect(item.height, 40);
      }
    });

    testWidgets('arrow keys select the neighbouring enabled segment', (
      tester,
    ) async {
      var index = 0;
      await pumpAction(
        tester,
        StatefulBuilder(
          builder: (context, setState) => DsSegmentedControl(
            segments: const [
              DsSegment(label: 'A'),
              DsSegment(label: 'B', enabled: false),
              DsSegment(label: 'C'),
            ],
            selectedIndex: index,
            onChanged: (value) => setState(() => index = value),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(index, 2, reason: 'the disabled segment is skipped');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(index, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(index, 0);
    });

    /// The label of the segment that has primary focus, or null.
    String? focusedSegment() {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) return null;
      String? label;
      void visit(Element element) {
        if (element.widget case Text(:final data?)) label ??= data;
        element.visitChildElements(visit);
      }

      (focused as Element).visitChildElements(visit);
      return label;
    }

    testWidgets('one Tab stop on the selected segment; focus follows the '
        'arrows', (tester) async {
      final field = FocusNode();
      addTearDown(field.dispose);
      var index = 1;
      await pumpAction(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatefulBuilder(
              builder: (context, setState) => DsSegmentedControl(
                segments: segments,
                selectedIndex: index,
                onChanged: (value) => setState(() => index = value),
              ),
            ),
            TextField(focusNode: field),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSegment(), 'Карта');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect((index, focusedSegment()), (2, 'Календарь'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect((index, focusedSegment()), (0, 'Список'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(field.hasFocus, isTrue, reason: 'Tab leaves the control');
    });

    testWidgets('arrows and Enter start from the focused segment when it '
        'differs from the selection', (tester) async {
      final calls = Calls<int>();
      Widget control(int selected) => DsSegmentedControl(
        segments: segments,
        selectedIndex: selected,
        onChanged: calls.add,
      );
      await pumpAction(tester, control(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      // The selection moves elsewhere while the first segment keeps focus.
      await pumpAction(tester, control(2));
      expect(focusedSegment(), 'Список');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(calls.values, [0], reason: 'Enter selects the focused segment');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(calls.values, [0, 1]);
      expect(focusedSegment(), 'Карта');
    });

    testWidgets('announces the group label and its selected item', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsSegmentedControl(
          segments: segments,
          selectedIndex: 1,
          semanticLabel: 'Вид',
          onChanged: (_) {},
        ),
      );
      expect(
        tester.getSemantics(
          find
              .descendant(
                of: find.byType(DsSegmentedControl),
                matching: find.byType(Semantics),
              )
              .first,
        ),
        isSemantics(label: 'Вид'),
      );
      expect(
        tester.getSemantics(
          find.ancestor(of: find.text('Карта'), matching: find.byType(InkWell)),
        ),
        isSemantics(
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('asserts that the selected segment is enabled', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsSegmentedControl(
          segments: const [
            DsSegment(label: 'A'),
            DsSegment(label: 'B', enabled: false),
          ],
          selectedIndex: 1,
          onChanged: (_) {},
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('removing segments keeps working', (tester) async {
      Widget control(int count) => DsSegmentedControl(
        segments: segments.take(count).toList(),
        selectedIndex: 0,
        onChanged: (_) {},
      );
      await pumpAction(tester, control(3));
      await pumpAction(tester, control(2));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    test('asserts 2 to 5 segments', () {
      expect(
        () => DsSegmentedControl(
          segments: const [DsSegment(label: 'A')],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        throwsAssertionError,
      );
      expect(
        () => DsSegmentedControl(
          segments: List.filled(6, const DsSegment(label: 'A')),
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        throwsAssertionError,
      );
    });

    for (final width in [320.0, 1440.0]) {
      testWidgets('5 long segments fit $width at text scale 2', (tester) async {
        await pumpAction(
          tester,
          DsSegmentedControl(
            segments: [
              for (var i = 0; i < 5; i++)
                const DsSegment(
                  label: longText,
                  icon: DsIcons.feedOutline,
                ),
            ],
            selectedIndex: 0,
            onChanged: (_) {},
          ),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(DsSegmentedControl)).width, width);
        expect(isEllipsized(tester, longText), isTrue);
      });
    }

    testWidgets('disabled ignores taps', (tester) async {
      final calls = Calls<int>();
      await pumpAction(
        tester,
        DsSegmentedControl(
          segments: segments,
          selectedIndex: 0,
          enabled: false,
          onChanged: calls.add,
        ),
      );
      await tester.tap(find.text('Карта'), warnIfMissed: false);
      expect(calls.values, isEmpty);
    });
  });

  group('DsFilterGroup', () {
    testWidgets('stacks title, helper and content with 12 gaps', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsFilterGroup(
          title: 'Категория',
          helper: 'Можно выбрать несколько',
          content: DsCheckbox(
            selection: DsCheckboxSelection.unchecked,
            label: 'Спорт',
            onChanged: (_) {},
          ),
        ),
      );
      final title = tester.getRect(find.text('Категория'));
      final helper = tester.getRect(find.text('Можно выбрать несколько'));
      final content = tester.getRect(find.byType(DsCheckbox));
      expect(helper.top - title.bottom, 12);
      expect(content.top - helper.bottom, 12);
      expect(content.width, 440, reason: 'content fills the width');
    });

    testWidgets('without a helper leaves no gap', (tester) async {
      await pumpAction(
        tester,
        const DsFilterGroup(
          title: 'Категория',
          content: SizedBox(height: 8),
        ),
      );
      final title = tester.getRect(find.text('Категория'));
      final content = tester.getRect(find.byType(SizedBox).last);
      expect(content.top - title.bottom, 12);
    });
  });
}
