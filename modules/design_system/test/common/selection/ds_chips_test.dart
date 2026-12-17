import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'selection_harness.dart';

void main() {
  /// The visual box of the chip (its outer action frame).
  Finder chipBox(Type type) => find
      .descendant(
        of: find.byType(type),
        matching: find.byType(DsActionFrame),
      )
      .first;

  group('DsFilterChip', () {
    for (final selected in [false, true]) {
      testWidgets('tap on selected=$selected calls onSelected(${!selected})', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final calls = Calls<bool>();
        await pumpAction(
          tester,
          DsFilterChip(
            label: 'Хайкинг',
            selected: selected,
            onSelected: calls.add,
          ),
        );
        await tester.tap(find.text('Хайкинг'));
        expect(calls.values, [!selected]);
        expect(
          tester.getSemantics(find.byType(InkWell)),
          isSemantics(
            label: 'Хайкинг',
            isButton: true,
            hasSelectedState: true,
            isSelected: selected,
          ),
        );
        handle.dispose();
      });
    }

    testWidgets('paints the Global Rules colors', (tester) async {
      Future<DsActionFrame> frame({required bool selected}) async {
        await pumpAction(
          tester,
          DsFilterChip(label: 'A', selected: selected, onSelected: (_) {}),
        );
        return tester.widget<DsActionFrame>(find.byType(DsActionFrame));
      }

      final unselected = await frame(selected: false);
      final scheme = tester.element(find.byType(DsActionFrame)).dsColors;
      expect(unselected.style.background, isNull);
      expect(unselected.style.content, scheme.onSurfaceVariant);
      expect(unselected.style.border?.color, scheme.outline);
      final selected = await frame(selected: true);
      expect(selected.style.background, scheme.onSurface);
      expect(selected.style.content, scheme.surfaceContainerLowest);
      expect(find.byType(DsIcon), findsNothing);
    });

    testWidgets('is 32 high with padding 12 and a 48 × 48 touch target', (
      tester,
    ) async {
      final calls = Calls<bool>();
      await pumpAction(
        tester,
        DsFilterChip(label: 'A', selected: false, onSelected: calls.add),
      );
      final box = tester.getRect(chipBox(DsFilterChip));
      expect(box.height, DsSize.chip);
      expect(tester.getTopLeft(find.text('A')).dx - box.left, 12);
      expect(box.right - tester.getTopRight(find.text('A')).dx, 12);
      // 7 above the 32 box is inside the 48 target.
      await tester.tapAt(Offset(box.center.dx, box.top - 7));
      await tester.tapAt(Offset(box.left - 2, box.center.dy));
      expect(calls.values, [true, true]);
    });
  });

  group('DsFilterChip contrast', () {
    double luminance(Color color) => color.computeLuminance();
    double contrast(Color a, Color b) {
      final la = luminance(a);
      final lb = luminance(b);
      return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
    }

    for (final (name, theme) in [
      ('light', DsTheme.light()),
      ('dark', DsTheme.dark()),
    ]) {
      testWidgets('selected and unselected differ by at least 3:1 ($name)', (
        tester,
      ) async {
        Future<DsActionFrame> frame({required bool selected}) async {
          await pumpAction(
            tester,
            DsFilterChip(label: 'A', selected: selected, onSelected: (_) {}),
            theme: theme,
          );
          return tester.widget<DsActionFrame>(find.byType(DsActionFrame));
        }

        final on = (await frame(selected: true)).style;
        final off = (await frame(selected: false)).style;
        final onFill = on.background;
        if (onFill == null) fail('the selected Filter chip is filled');
        // The unselected chip is outlined: the surface shows through it.
        final offFill = theme.colorScheme.surface;
        expect(contrast(onFill, offFill), greaterThanOrEqualTo(3));
        expect(contrast(on.content, off.content), greaterThanOrEqualTo(3));
      });
    }
  });

  group('DsChoiceChip', () {
    testWidgets('onReselected: a repeated tap on the selected chip', (
      tester,
    ) async {
      final log = <String>[];
      await pumpAction(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DsChoiceChip(
              label: 'Свои даты',
              selected: true,
              onSelected: () => log.add('selected'),
              onReselected: () => log.add('again'),
            ),
            DsChoiceChip(
              label: 'Сегодня',
              selected: false,
              onSelected: () => log.add('today'),
              onReselected: () => log.add('never'),
            ),
          ],
        ),
      );
      await tester.tap(find.text('Свои даты'));
      await tester.tap(find.text('Сегодня'));
      expect(log, ['again', 'today']);
    });

    testWidgets('selects on tap; a repeated tap keeps the selection', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var selections = 0;
      await pumpAction(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DsChoiceChip(
              label: 'Ближе',
              selected: true,
              onSelected: () => selections++,
            ),
            DsChoiceChip(
              label: 'Раньше',
              selected: false,
              onSelected: () => selections++,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Ближе'));
      await tester.tap(find.text('Раньше'));
      expect(selections, 1);
      final selected = find.ancestor(
        of: find.text('Ближе'),
        matching: find.byType(DsChoiceChip),
      );
      expect(
        find.descendant(of: selected, matching: find.byType(DsIcon)),
        findsOneWidget,
        reason: 'the check icon shows the selection beyond color',
      );
      expect(
        tester.getSemantics(
          find.descendant(of: selected, matching: find.byType(InkWell)),
        ),
        isSemantics(isSelected: true, isInMutuallyExclusiveGroup: true),
      );
      final box = tester.getRect(chipBox(DsChoiceChip));
      final icon = tester.getRect(
        find.descendant(of: selected, matching: find.byType(DsIcon)),
      );
      expect(icon.size, const Size.square(16));
      expect(icon.left - box.left, 8, reason: '8 on the icon side');
      handle.dispose();
    });
  });

  group('DsAssistChip', () {
    testWidgets('tap calls onPressed; disabled ignores taps', (tester) async {
      var pressed = 0;
      await pumpAction(
        tester,
        DsAssistChip(
          label: 'Поделиться',
          icon: DsIcons.add,
          onPressed: () => pressed++,
        ),
      );
      await tester.tap(find.text('Поделиться'));
      expect(pressed, 1);
      await pumpAction(
        tester,
        DsAssistChip(
          label: 'Поделиться',
          enabled: false,
          onPressed: () => pressed++,
        ),
      );
      await tester.tap(find.text('Поделиться'), warnIfMissed: false);
      expect(pressed, 1);
    });
  });

  group('DsInputChip', () {
    testWidgets('remove target calls onRemoved without the chip tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var removed = 0;
      var pressed = 0;
      await pumpAction(
        tester,
        DsInputChip(
          label: 'Походы',
          onRemoved: () => removed++,
          onPressed: () => pressed++,
        ),
      );
      final remove = find.bySemanticsLabel('Remove Походы');
      expect(remove, findsOneWidget);
      await tester.tap(find.byType(DsIcon));
      expect((removed, pressed), (1, 0));
      await tester.tap(find.text('Походы'));
      expect((removed, pressed), (1, 1));
      handle.dispose();
    });

    testWidgets('Backspace and Delete on the focused chip body remove it, '
        'also without onPressed', (tester) async {
      var removed = 0;
      await pumpAction(
        tester,
        DsInputChip(label: 'Походы', onRemoved: () => removed++),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final body = tester.widget<DsActionFrame>(chipBox(DsInputChip));
      expect(body.focusNode, isNull);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        focused?.findAncestorWidgetOfExactType<DsActionFrame>()?.semanticLabel,
        isNull,
        reason: 'the body (no semantic label) has focus, not the remove target',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      expect(removed, 2);
    });

    testWidgets('the remove target is 48 × 48 from the glyph outward and '
        'never covers the label', (tester) async {
      var removed = 0;
      var pressed = 0;
      await pumpAction(
        tester,
        DsInputChip(
          label: 'Походы',
          onRemoved: () => removed++,
          onPressed: () => pressed++,
        ),
      );
      final glyph = tester.getRect(find.byType(DsIcon));
      final chip = tester.getRect(chipBox(DsInputChip));
      final label = tester.getRect(find.text('Походы'));
      // Inside the area: glyph start edge, beyond the chip end, above and
      // below the 32 chip.
      for (final point in [
        Offset(glyph.left + 1, glyph.center.dy),
        Offset(glyph.left + 47, glyph.center.dy),
        Offset(chip.right + 10, glyph.center.dy),
        Offset(glyph.center.dx, glyph.center.dy - 23),
        Offset(glyph.center.dx, glyph.center.dy + 23),
      ]) {
        await tester.tapAt(point);
      }
      expect((removed, pressed), (5, 0));
      // Outside it: the label end goes to the chip.
      await tester.tapAt(Offset(label.right - 2, label.center.dy));
      await tester.tapAt(Offset(glyph.left - 3, glyph.center.dy));
      expect((removed, pressed), (5, 2));
      await tester.tapAt(Offset(glyph.left + 49, glyph.center.dy));
      expect((removed, pressed), (5, 2));
    });

    testWidgets('disabled hides the removal', (tester) async {
      var removed = 0;
      await pumpAction(
        tester,
        DsInputChip(
          label: 'Походы',
          enabled: false,
          onRemoved: () => removed++,
        ),
      );
      expect(find.byType(DsIcon), findsNothing);
      await tester.tap(find.text('Походы'), warnIfMissed: false);
      expect(removed, 0);
    });

    testWidgets('is filled Surface Container High without a stroke', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsInputChip(label: 'A', onRemoved: () {}),
      );
      final frame = tester.widget<DsActionFrame>(chipBox(DsInputChip));
      final scheme = tester.element(chipBox(DsInputChip)).dsColors;
      expect(frame.style.background, scheme.surfaceContainerHigh);
      expect(frame.style.border, isNull);
      final box = tester.getRect(chipBox(DsInputChip));
      expect(box.right - tester.getRect(find.byType(DsIcon)).right, 8);
    });
  });

  group('Chip layout', () {
    for (final width in [320.0, 1440.0]) {
      testWidgets('long labels ellipsize at $width and text scale 2', (
        tester,
      ) async {
        await pumpAction(
          tester,
          Wrap(
            spacing: DsSpacing.spacing8,
            runSpacing: DsSpacing.spacing8,
            children: [
              DsFilterChip(
                label: longText * 3,
                selected: true,
                onSelected: (_) {},
              ),
              DsChoiceChip(
                label: longText * 3,
                selected: true,
                onSelected: () {},
              ),
              DsAssistChip(
                label: longText * 3,
                icon: DsIcons.add,
                onPressed: () {},
              ),
              DsInputChip(label: longText * 3, onRemoved: () {}),
            ],
          ),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        expect(isEllipsized(tester, longText * 3), isTrue);
      });
    }

    testWidgets('a chip hugs its label inside a Row', (tester) async {
      await pumpAction(
        tester,
        Row(
          children: [
            DsFilterChip(label: 'A', selected: false, onSelected: (_) {}),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(chipBox(DsFilterChip)).width, lessThan(100));
    });
  });
}
