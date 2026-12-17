import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/selection/internal/ds_checkbox_indicator.dart';
import 'package:design_system/src/common/selection/internal/ds_switch_track.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'selection_harness.dart';

void main() {
  group('DsCheckbox', () {
    for (final (selection, expected) in [
      (DsCheckboxSelection.unchecked, true),
      (DsCheckboxSelection.checked, false),
      (DsCheckboxSelection.indeterminate, true),
    ]) {
      testWidgets('tap on ${selection.name} calls onChanged($expected)', (
        tester,
      ) async {
        final calls = Calls<bool>();
        await pumpAction(
          tester,
          DsCheckbox(
            selection: selection,
            label: 'Label',
            onChanged: calls.add,
          ),
        );
        await tester.tap(find.text('Label'));
        expect(calls.values, [expected]);
      });
    }

    testWidgets('announces checked and mixed with its label and description', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Future<void> pump(DsCheckboxSelection selection) => pumpAction(
        tester,
        DsCheckbox(
          selection: selection,
          label: 'Label',
          description: 'Description',
          onChanged: (_) {},
        ),
      );
      await pump(DsCheckboxSelection.checked);
      expect(
        tester.getSemantics(selectionControl),
        isSemantics(
          label: 'Label\nDescription',
          hasCheckedState: true,
          isChecked: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      await pump(DsCheckboxSelection.indeterminate);
      expect(
        tester.getSemantics(selectionControl),
        isSemantics(isCheckStateMixed: true, isChecked: false),
      );
      handle.dispose();
    });

    testWidgets('matches the Figma geometry', (tester) async {
      await pumpAction(
        tester,
        DsCheckbox(
          selection: DsCheckboxSelection.checked,
          label: 'Label',
          onChanged: (_) {},
        ),
      );
      final row = tester.getRect(selectionControl);
      expect(row.width, 440, reason: 'the labelled row fills its parent');
      expect(row.height, DsSize.touchTargetMobile);
      final box = tester.getRect(find.byType(DsCheckboxIndicator));
      expect(box.size, const Size.square(24));
      expect(box.left - row.left, 12, reason: 'centred in the 48 target');
      expect(tester.getTopLeft(find.text('Label')).dx - row.left, 56);
      expect(
        tester.getSize(
          find.descendant(
            of: find.byType(DsCheckboxIndicator),
            matching: find.byType(DsIcon),
          ),
        ),
        const Size.square(18),
      );
    });

    testWidgets('without a label is 48 × 48 and named by semanticLabel', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = Calls<bool>();
      await pumpAction(
        tester,
        DsCheckbox(
          selection: DsCheckboxSelection.unchecked,
          semanticLabel: 'Select row',
          onChanged: calls.add,
        ),
      );
      expect(tester.getSize(selectionControl), const Size.square(48));
      expect(
        tester.getSemantics(selectionControl),
        isSemantics(label: 'Select row'),
      );
      await tester.tap(selectionControl);
      expect(calls.values, [true]);
      handle.dispose();
    });

    testWidgets('Space and Enter toggle the focused checkbox', (tester) async {
      final calls = Calls<bool>();
      await pumpAction(
        tester,
        DsCheckbox(
          selection: DsCheckboxSelection.unchecked,
          label: 'Label',
          onChanged: calls.add,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(calls.values, [true, true]);
    });

    testWidgets('a long label wraps and the row grows', (tester) async {
      await pumpAction(
        tester,
        DsCheckbox(
          selection: DsCheckboxSelection.unchecked,
          label: 'Получать уведомления о новых встречах рядом со мной',
          description: 'Description',
          onChanged: (_) {},
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(selectionControl).width, 320);
      expect(tester.getSize(selectionControl).height, greaterThan(48));
    });
  });

  group('Availability', () {
    testWidgets('read-only is focusable, shows its value and ignores input', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = Calls<bool>();
      await pumpAction(
        tester,
        DsCheckbox(
          selection: DsCheckboxSelection.checked,
          availability: DsFieldAvailability.readOnly,
          label: 'Label',
          onChanged: calls.add,
        ),
      );
      await tester.tap(find.text('Label'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(calls.values, isEmpty);
      expect(
        tester.getSemantics(selectionControl),
        isSemantics(
          isReadOnly: true,
          isChecked: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: false,
        ),
      );
      expect(find.byType(Opacity), findsNothing);
      handle.dispose();
    });

    testWidgets('disabled ignores input, is not focusable and is dimmed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = Calls<bool>();
      await pumpAction(
        tester,
        DsSwitch(
          selected: true,
          availability: DsFieldAvailability.disabled,
          label: 'Label',
          onChanged: calls.add,
        ),
      );
      await tester.tap(find.text('Label'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(calls.values, isEmpty);
      expect(
        tester.getSemantics(selectionControl),
        isSemantics(
          hasEnabledState: true,
          isEnabled: false,
          isFocusable: false,
          isToggled: true,
        ),
      );
      final opacities = tester.widgetList<Opacity>(find.byType(Opacity));
      expect(opacities.map((o) => o.opacity), [
        DsState.disabledContent,
        DsState.disabledContent,
      ]);
      handle.dispose();
    });

    testWidgets('hover and press layers show only while enabled', (
      tester,
    ) async {
      Future<int> layersWhilePressed(
        DsFieldAvailability availability,
      ) async {
        await pumpAction(
          tester,
          DsRadioGroup<int>(
            groupValue: 0,
            onChanged: (_) {},
            child: DsRadio<int>(
              value: 1,
              availability: availability,
              label: 'Label',
            ),
          ),
        );
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Label')),
        );
        await tester.pump();
        final count = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: selectionControl,
                matching: find.byType(DecoratedBox),
              ),
            )
            .where(
              (box) =>
                  box.decoration is ShapeDecoration &&
                  (box.decoration as ShapeDecoration).shape is StadiumBorder,
            )
            .length;
        await gesture.up();
        await tester.pumpWidget(const SizedBox.shrink());
        return count;
      }

      expect(await layersWhilePressed(DsFieldAvailability.enabled), 1);
      expect(await layersWhilePressed(DsFieldAvailability.readOnly), 0);
      expect(await layersWhilePressed(DsFieldAvailability.disabled), 0);
    });
  });

  group('DsSwitch', () {
    testWidgets('tap toggles; dragging the thumb sets the dragged side', (
      tester,
    ) async {
      final calls = Calls<bool>();
      Future<void> pump({required bool selected}) => pumpAction(
        tester,
        DsSwitch(selected: selected, label: 'Label', onChanged: calls.add),
      );
      await pump(selected: false);
      await tester.tap(find.text('Label'));
      await tester.drag(find.byType(DsSwitchTrack), const Offset(40, 0));
      await pump(selected: true);
      await tester.drag(find.byType(DsSwitchTrack), const Offset(-40, 0));
      await tester.drag(find.byType(DsSwitchTrack), const Offset(40, 0));
      expect(calls.values, [true, true, false]);
    });

    /// Drags the thumb past the touch slop (20) and then [distance]
    /// further, which is the distance the switch measures.
    Future<void> dragThumb(WidgetTester tester, double distance) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(DsSwitchTrack)),
      );
      await gesture.moveBy(Offset(20 * distance.sign, 0));
      await gesture.moveBy(Offset(distance, 0));
      await gesture.up();
      await tester.pump();
    }

    testWidgets('the thumb follows the finger and returns on release', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsSwitch(selected: false, label: 'Label', onChanged: (_) {}),
      );
      final thumb = find.descendant(
        of: find.byType(DsSwitchTrack),
        matching: find.byType(AnimatedPositionedDirectional),
      );
      final rest = tester.getRect(thumb).left;
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(DsSwitchTrack)),
      );
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveBy(const Offset(6, 0));
      await tester.pump();
      expect(tester.getRect(thumb).left - rest, 6);
      // The thumb stops at the end of the track.
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(tester.getRect(thumb).left - rest, 20);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(thumb).left, rest);
    });

    testWidgets('a drag toggles only past half the thumb travel', (
      tester,
    ) async {
      final calls = Calls<bool>();
      Future<void> pump({required bool selected}) => pumpAction(
        tester,
        DsSwitch(selected: selected, label: 'Label', onChanged: calls.add),
      );
      await pump(selected: false);
      // Half the travel is (52 - 32) / 2 = 10.
      await dragThumb(tester, 6);
      await dragThumb(tester, -30);
      expect(calls.values, isEmpty, reason: 'too short, or toward Off');
      await dragThumb(tester, 14);
      await pump(selected: true);
      await dragThumb(tester, -6);
      await dragThumb(tester, 30);
      expect(calls.values, [true], reason: 'too short, or toward On');
      await dragThumb(tester, -30);
      expect(calls.values, [true, false]);
    });

    testWidgets('dragging is mirrored in RTL', (tester) async {
      final calls = Calls<bool>();
      await pumpAction(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: DsSwitch(
            selected: false,
            label: 'Label',
            onChanged: calls.add,
          ),
        ),
      );
      await dragThumb(tester, 30);
      expect(calls.values, isEmpty, reason: 'right is toward Off in RTL');
      await dragThumb(tester, -30);
      expect(calls.values, [true]);
    });

    for (final availability in [
      DsFieldAvailability.readOnly,
      DsFieldAvailability.disabled,
    ]) {
      testWidgets('${availability.name} ignores taps, keys and drags', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final calls = Calls<bool>();
        await pumpAction(
          tester,
          DsSwitch(
            selected: false,
            availability: availability,
            label: 'Label',
            onChanged: calls.add,
          ),
        );
        await tester.tap(find.text('Label'));
        await tester.drag(find.byType(DsSwitchTrack), const Offset(40, 0));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        expect(calls.values, isEmpty);
        final readOnly = availability.isReadOnly;
        expect(
          tester.getSemantics(selectionControl),
          isSemantics(
            hasToggledState: true,
            isToggled: false,
            isReadOnly: readOnly,
            isEnabled: readOnly,
            hasEnabledState: true,
            isFocusable: readOnly,
            isFocused: readOnly,
          ),
        );
        handle.dispose();
      });
    }

    test('a description needs a label', () {
      expect(
        () => DsSwitch(
          selected: false,
          semanticLabel: 'Switch',
          description: 'Description',
          onChanged: (_) {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('matches the Figma geometry and announces toggled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsSwitch(selected: true, semanticLabel: 'Notify', onChanged: (_) {}),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(selectionControl), const Size(64, 48));
      final track = tester.getRect(find.byType(DsSwitchTrack));
      expect(track.size, const Size(52, 32));
      final thumb = tester.getRect(
        find
            .descendant(
              of: find.byType(DsSwitchTrack),
              matching: find.byType(DecoratedBox),
            )
            .last,
      );
      expect(thumb.size, const Size.square(24));
      expect(track.right - thumb.right, 4);
      expect(
        tester.getSemantics(selectionControl),
        isSemantics(
          label: 'Notify',
          hasToggledState: true,
          isToggled: true,
        ),
      );
      handle.dispose();
    });
  });

  group('Layout', () {
    for (final width in [320.0, 1440.0]) {
      testWidgets('rows fill $width and wrap at text scale 2', (tester) async {
        await pumpAction(
          tester,
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DsCheckbox(
                  selection: DsCheckboxSelection.indeterminate,
                  label: longText,
                  onChanged: (_) {},
                ),
                DsRadioGroup<int>(
                  groupValue: 0,
                  onChanged: (_) {},
                  child: const DsRadio<int>(
                    value: 0,
                    label: longText,
                    description: longText,
                  ),
                ),
                DsSwitch(
                  selected: false,
                  label: longText,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        for (final row in tester.widgetList(selectionControl)) {
          expect(tester.getSize(find.byWidget(row)).width, width);
        }
      });
    }
  });
}
