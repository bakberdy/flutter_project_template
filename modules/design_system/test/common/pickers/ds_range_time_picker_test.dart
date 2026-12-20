import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/pickers/internal/ds_calendar_grid.dart';
import 'package:design_system/src/common/pickers/internal/ds_time_wheel.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'picker_harness.dart';

DsDateRangePicker _range({
  ValueChanged<DateTimeRange>? onApply,
  VoidCallback? onCancel,
  DateTimeRange? initialRange,
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? currentDate,
  SelectableDayPredicate? predicate,
}) => DsDateRangePicker(
  title: 'Выберите период',
  applyLabel: 'Применить',
  cancelLabel: 'Отмена',
  onApply: onApply ?? (_) {},
  onCancel: onCancel,
  initialRange: initialRange,
  firstDate: firstDate ?? pickerFirst,
  lastDate: lastDate ?? pickerLast,
  currentDate: currentDate ?? DateTime(2026, 11),
  selectableDayPredicate: predicate,
  autofocus: true,
);

DsTimePicker _time({
  ValueChanged<TimeOfDay>? onConfirm,
  TimeOfDay initial = const TimeOfDay(hour: 18, minute: 30),
  int minuteStep = 1,
  List<TimeOfDay> quickTimes = const [],
  ValueChanged<TimeOfDay>? onChanged,
}) => DsTimePicker(
  title: 'Выберите время',
  confirmLabel: 'Готово',
  onConfirm: onConfirm ?? (_) {},
  initialTime: initial,
  minuteStep: minuteStep,
  quickTimes: quickTimes,
  timezoneLabel: 'Время Алматы',
  onChanged: onChanged,
);

Finder _wheel(String label) => find.byWidgetPredicate(
  (widget) => widget is DsTimeWheel && widget.label == label,
);

String _wheelValue(WidgetTester tester, String label) {
  final wheel = tester.widget<DsTimeWheel>(_wheel(label));
  return DsTimeWheel.format(wheel.values[wheel.index]);
}

void main() {
  usePackageAssets();

  group('DsDateRangePicker', () {
    testWidgets('start, then end: band between, Apply enabled and reports', (
      tester,
    ) async {
      final applied = <DateTimeRange>[];
      await pumpPickerApp(tester, child: _range(onApply: applied.add));
      expect(find.text('November 2026'), findsOneWidget);
      expect(buttonLabelled(tester, 'Применить').onPressed, isNull);
      await tester.tap(dayCell(12));
      await tester.pump();
      expect(dayWidget(tester, 12).selected, isTrue);
      expect(find.text('November 12, 2026'), findsOneWidget);
      // The separator and the end not chosen yet.
      expect(find.text('—'), findsNWidgets(2));
      expect(buttonLabelled(tester, 'Применить').onPressed, isNull);
      await tester.tap(dayCell(18));
      await tester.pump();
      expect(dayWidget(tester, 18).selected, isTrue);
      expect(dayWidget(tester, 15).inRange, isTrue);
      expect(dayWidget(tester, 19).inRange, isFalse);
      expect(find.text('November 12'), findsOneWidget);
      expect(find.text('November 18, 2026'), findsOneWidget);
      final band = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                DsTheme.light().colorScheme.secondaryContainer,
      );
      // 12–14 in one week row, 15–18 in the next (weeks start on Sunday).
      expect(band, findsNWidgets(2));
      expect(
        tester.getRect(band.first).left,
        moreOrLessEquals(tester.getCenter(dayCell(12)).dx, epsilon: 1),
      );
      expect(
        tester.getRect(band.last).right,
        moreOrLessEquals(tester.getCenter(dayCell(18)).dx, epsilon: 1),
      );
      // The band is as tall as the days it lies under, so it can be seen.
      for (final rect in [
        tester.getRect(band.first),
        tester.getRect(band.last),
      ]) {
        expect(rect.height, tester.getSize(dayCell(13)).height);
      }
      await tester.tap(find.text('Применить'));
      expect(applied.single.start, DateTime(2026, 11, 12));
      expect(applied.single.end, DateTime(2026, 11, 18));
    });

    testWidgets('a day before the start restarts; the same day twice is one '
        'day', (tester) async {
      final applied = <DateTimeRange>[];
      await pumpPickerApp(tester, child: _range(onApply: applied.add));
      await tester.tap(dayCell(12));
      await tester.pump();
      await tester.tap(dayCell(5));
      await tester.pump();
      expect(dayWidget(tester, 5).selected, isTrue);
      expect(dayWidget(tester, 12).selected, isFalse);
      await tester.tap(dayCell(5));
      await tester.pump();
      await tester.tap(find.text('Применить'));
      expect(applied.single.start, applied.single.end);
      expect(applied.single.start, DateTime(2026, 11, 5));
    });

    testWidgets('Shift + arrow extends the end', (tester) async {
      await pumpPickerApp(tester, child: _range());
      await tester.tap(dayCell(10));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(dayWidget(tester, 12).selected, isTrue);
      expect(dayWidget(tester, 11).inRange, isTrue);
    });

    testWidgets('one month is shown; the arrows move it', (tester) async {
      await pumpPickerApp(tester, child: _range());
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('December 2026'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pump();
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('November 2026'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pump();
      expect(find.text('November 2026'), findsOneWidget);
    });

    testWidgets('Cancel calls onCancel', (tester) async {
      var cancelled = false;
      await pumpPickerApp(
        tester,
        child: _range(onCancel: () => cancelled = true),
      );
      await tester.tap(find.text('Отмена'));
      expect(cancelled, isTrue);
    });

    testWidgets('initial range and the period announced on its ends', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPickerApp(
        tester,
        child: _range(
          initialRange: DateTimeRange(
            start: DateTime(2026, 11, 2),
            end: DateTime(2026, 11, 4),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Monday, November 2, 2026, Start of period'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Tuesday, November 3, 2026, In period'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Wednesday, November 4, 2026, End of period'),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });

  group('DsTimePicker', () {
    testWidgets('Figma: wheel 18:30 with neighbours, band, Done reports', (
      tester,
    ) async {
      final confirmed = <TimeOfDay>[];
      await pumpPickerApp(
        tester,
        width: 320,
        child: _time(onConfirm: confirmed.add),
      );
      for (final value in ['16', '17', '18', '19', '20', '28', '30', '32']) {
        expect(find.text(value), findsOneWidget);
      }
      expect(find.text('Время Алматы'), findsOneWidget);
      final band = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                DsTheme.light().colorScheme.secondaryContainer,
      );
      expect(tester.getSize(band).width, 288);
      expect(
        tester.getCenter(band).dy,
        moreOrLessEquals(tester.getCenter(find.text('18')).dy, epsilon: 1),
      );
      await tester.tap(find.text('Готово'));
      expect(confirmed, [const TimeOfDay(hour: 18, minute: 30)]);
    });

    testWidgets('adjustable semantics, keys, taps, drag and wheel; wraps', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPickerApp(
        tester,
        child: _time(initial: const TimeOfDay(hour: 23, minute: 30)),
      );
      final hours = tester.getSemantics(_wheel('Hours'));
      expect(hours.label, 'Hours');
      expect(hours.value, '23');
      expect(hours.increasedValue, '00');
      expect(hours.decreasedValue, '22');
      tester.semantics.performAction(
        find.semantics.byLabel('Hours'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(_wheelValue(tester, 'Hours'), '00');
      Finder hoursText(String value) => find.descendant(
        of: _wheel('Hours'),
        matching: find.text(value),
      );
      // Arrow keys on the focused wheel.
      await tester.tap(hoursText('00'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_wheelValue(tester, 'Hours'), '23');
      // A tap on the neighbour after.
      await tester.tap(hoursText('00'));
      await tester.pump();
      expect(_wheelValue(tester, 'Hours'), '00');
      // A drag up by one row (after the touch slop) moves one step.
      await tester.drag(_wheel('Minutes'), const Offset(0, -70));
      await tester.pump();
      expect(_wheelValue(tester, 'Minutes'), '31');
      semantics.dispose();
    });

    testWidgets('every "down" input goes to the previous value', (
      tester,
    ) async {
      await pumpPickerApp(tester, child: _time());
      Future<void> expectMinutes(String value) async {
        await tester.pump();
        expect(_wheelValue(tester, 'Minutes'), value);
      }

      // Arrow Down.
      await tester.tap(
        find.descendant(of: _wheel('Minutes'), matching: find.text('30')),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await expectMinutes('29');
      // A drag down by one row.
      await tester.drag(_wheel('Minutes'), const Offset(0, 70));
      await expectMinutes('28');
      // The mouse wheel scrolled down.
      final center = tester.getCenter(_wheel('Minutes'));
      final pointer = TestPointer(1, PointerDeviceKind.mouse)..hover(center);
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
      await expectMinutes('27');
      // A tap on the value above.
      await tester.tap(
        find.descendant(of: _wheel('Minutes'), matching: find.text('26')),
      );
      await expectMinutes('26');
      // And the "up" inputs go the other way.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await expectMinutes('27');
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -40)));
      await expectMinutes('28');
    });

    testWidgets('minute step 5 wraps 55 → 00', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPickerApp(
        tester,
        child: _time(
          initial: const TimeOfDay(hour: 9, minute: 57),
          minuteStep: 5,
        ),
      );
      expect(_wheelValue(tester, 'Minutes'), '55');
      tester.semantics.performAction(
        find.semantics.byLabel('Minutes'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(_wheelValue(tester, 'Minutes'), '00');
      semantics.dispose();
    });

    testWidgets('quick times: a chip sets the time and shows Selected', (
      tester,
    ) async {
      final confirmed = <TimeOfDay>[];
      await pumpPickerApp(
        tester,
        child: _time(
          onConfirm: confirmed.add,
          quickTimes: const [
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 30),
          ],
        ),
      );
      DsFilterChip chip(String label) => tester.widget<DsFilterChip>(
        find.widgetWithText(DsFilterChip, label),
      );
      expect(chip('18:30').selected, isTrue);
      expect(chip('09:00').selected, isFalse);
      await tester.tap(find.text('09:00'));
      await tester.pump();
      expect(chip('09:00').selected, isTrue);
      expect(_wheelValue(tester, 'Hours'), '09');
      await tester.tap(find.text('Готово'));
      expect(confirmed, [const TimeOfDay(hour: 9, minute: 0)]);
    });

    for (final width in [320.0, 1440.0]) {
      for (final (name, panel) in [('range', _range()), ('time', _time())]) {
        testWidgets('$name: no overflow at $width × 600, text scale 2', (
          tester,
        ) async {
          await pumpPickerApp(
            tester,
            width: width,
            height: 600,
            textScale: 2,
            child: panel,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('adaptive show', () {
    Future<void> openAt(
      WidgetTester tester,
      double width,
      void Function(BuildContext context) open,
    ) async {
      await pumpPickerApp(tester, width: width, open: open);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    for (final (width, overlay) in [
      (390.0, DsBottomSheet<DateTime>),
    ]) {
      testWidgets('DatePicker at $width: $overlay, returns the day', (
        tester,
      ) async {
        DateTime? result;
        await openAt(tester, width, (context) async {
          result = await DsDatePicker.show(
            context,
            confirmLabel: 'Готово',
            firstDate: pickerFirst,
            lastDate: pickerLast,
            initialDate: DateTime(2026, 10, 14),
            currentDate: pickerToday,
            style: DsPickerStyle.designSystem,
          );
        });
        expect(find.byType(overlay), findsOneWidget);
        await tester.tap(dayCell(20));
        await tester.pump();
        await tester.tap(find.text('Готово'));
        await tester.pumpAndSettle();
        expect(result, DateTime(2026, 10, 20));
        expect(find.byType(DsDatePicker), findsNothing);
      });
    }

    for (final (width, overlay, months) in [
      (390.0, DsBottomSheet<DateTimeRange>, 1),
    ]) {
      testWidgets('DateRangePicker at $width: $months month(s); Cancel null', (
        tester,
      ) async {
        var closed = false;
        DateTimeRange? result;
        await openAt(tester, width, (context) async {
          result = await DsDateRangePicker.show(
            context,
            applyLabel: 'Применить',
            cancelLabel: 'Отмена',
            firstDate: pickerFirst,
            lastDate: pickerLast,
            currentDate: pickerToday,
            style: DsPickerStyle.designSystem,
          );
          closed = true;
        });
        if (overlay != Dialog) {
          expect(find.byType(overlay), findsOneWidget);
        }
        expect(find.byType(DsDateRangePicker), findsOneWidget);
        expect(find.byType(DsCalendarGrid), findsNWidgets(months));
        expect(
          find.byType(DsIconButton),
          // Two Months: back on the first month, forward on the second.
          findsNWidgets(2),
        );
        await tester.tap(find.text('Отмена'));
        await tester.pumpAndSettle();
        expect(closed, isTrue);
        expect(result, isNull);
      });
    }

    testWidgets('DateRangePicker dialog returns the period', (tester) async {
      DateTimeRange? result;
      await openAt(tester, 1280, (context) async {
        result = await DsDateRangePicker.show(
          context,
          applyLabel: 'Применить',
          cancelLabel: 'Отмена',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          currentDate: pickerToday,
          style: DsPickerStyle.designSystem,
        );
      });
      await tester.tap(dayCell(3));
      await tester.tap(dayCell(5));
      await tester.pump();
      await tester.tap(find.text('Применить'));
      await tester.pumpAndSettle();
      expect(result?.start, DateTime(2026, 10, 3));
      expect(result?.end, DateTime(2026, 10, 5));
    });

    for (final (width, overlay) in [
      (390.0, DsBottomSheet<TimeOfDay>),
    ]) {
      testWidgets('TimePicker at $width: $overlay; dismiss returns null', (
        tester,
      ) async {
        var closed = false;
        TimeOfDay? result = const TimeOfDay(hour: 1, minute: 1);
        await openAt(tester, width, (context) async {
          result = await DsTimePicker.show(
            context,
            confirmLabel: 'Готово',
            initialTime: const TimeOfDay(hour: 10, minute: 0),
            style: DsPickerStyle.designSystem,
          );
          closed = true;
        });
        expect(find.byType(overlay), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(closed, isTrue);
        expect(result, isNull);
      });
    }

    testWidgets('TimePicker returns the time from the sheet', (tester) async {
      TimeOfDay? result;
      await openAt(tester, 390, (context) async {
        result = await DsTimePicker.show(
          context,
          confirmLabel: 'Готово',
          initialTime: const TimeOfDay(hour: 10, minute: 15),
          style: DsPickerStyle.designSystem,
        );
      });
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      expect(result, const TimeOfDay(hour: 10, minute: 15));
    });

    testWidgets('reduced motion: the sheet opens without animation', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        width: 390,
        reducedMotion: true,
        open: (context) => DsTimePicker.show(
          context,
          confirmLabel: 'Готово',
          initialTime: const TimeOfDay(hour: 10, minute: 15),
          style: DsPickerStyle.designSystem,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(DsTimePicker), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
