import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/pickers/internal/ds_month_navigation.dart';
import 'package:design_system/src/common/pickers/internal/ds_time_wheel.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'picker_harness.dart';

DsDatePicker _date({
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? initialDate,
  SelectableDayPredicate? predicate,
  ValueChanged<DateTime>? onChanged,
  bool autofocus = true,
}) => DsDatePicker(
  confirmLabel: 'Готово',
  onConfirm: (_) {},
  firstDate: firstDate ?? pickerFirst,
  lastDate: lastDate ?? pickerLast,
  initialDate: initialDate,
  currentDate: pickerToday,
  selectableDayPredicate: predicate,
  onChanged: onChanged,
  autofocus: autofocus,
);

DsDateRangePicker _range({
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? currentDate,
  DateTimeRange? initialRange,
  SelectableDayPredicate? predicate,
  DsDateRangePickerLayout layout = DsDateRangePickerLayout.oneMonth,
}) => DsDateRangePicker(
  applyLabel: 'Применить',
  cancelLabel: 'Отмена',
  onApply: (_) {},
  firstDate: firstDate ?? pickerFirst,
  lastDate: lastDate ?? pickerLast,
  currentDate: currentDate ?? DateTime(2026, 11),
  initialRange: initialRange,
  selectableDayPredicate: predicate,
  layout: layout,
  autofocus: true,
);

DsTimePicker _time({
  TimeOfDay initial = const TimeOfDay(hour: 18, minute: 30),
  int minuteStep = 1,
  List<TimeOfDay> quickTimes = const [],
  ValueChanged<TimeOfDay>? onChanged,
}) => DsTimePicker(
  confirmLabel: 'Готово',
  onConfirm: (_) {},
  initialTime: initial,
  minuteStep: minuteStep,
  quickTimes: quickTimes,
  onChanged: onChanged,
);

String _minutes(WidgetTester tester) {
  final wheel = tester.widget<DsTimeWheel>(
    find.byWidgetPredicate(
      (widget) => widget is DsTimeWheel && widget.label == 'Minutes',
    ),
  );
  return DsTimeWheel.format(wheel.values[wheel.index]);
}

/// Pumps [child] in a 440-wide box, the way a screen would rebuild it.
Future<void> _pump(WidgetTester tester, Widget child) =>
    pumpPickerApp(tester, child: child);

void main() {
  usePackageAssets();

  group('DatePicker', () {
    testWidgets('onChanged once per change, not for the selected day', (
      tester,
    ) async {
      final changes = <DateTime>[];
      await _pump(tester, _date(onChanged: changes.add));
      await tester.tap(dayCell(15));
      await tester.pump();
      await tester.tap(dayCell(15));
      await tester.pump();
      await tester.tap(dayCell(16));
      await tester.pump();
      expect(changes, [DateTime(2026, 10, 15), DateTime(2026, 10, 16)]);
    });

    testWidgets('inline pickers do not take focus by default', (tester) async {
      await _pump(
        tester,
        _date(initialDate: DateTime(2026, 10, 14), autofocus: false),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(focusedDay(tester), isNull);
    });

    testWidgets('new bounds and predicate apply; a disabled selection is '
        'dropped', (tester) async {
      await _pump(tester, _date(initialDate: DateTime(2026, 10, 14)));
      expect(dayWidget(tester, 14).selected, isTrue);
      await _pump(
        tester,
        _date(
          initialDate: DateTime(2026, 10, 14),
          firstDate: DateTime(2026, 10, 20),
        ),
      );
      expect(dayWidget(tester, 14).enabled, isFalse);
      expect(dayWidget(tester, 14).selected, isFalse);
      expect(buttonLabelled(tester, 'Готово').onPressed, isNull);
      await _pump(
        tester,
        _date(
          initialDate: DateTime(2026, 10, 14),
          firstDate: DateTime(2026, 10, 20),
          predicate: (day) => day.day != 22,
        ),
      );
      expect(dayWidget(tester, 22).enabled, isFalse);
    });

    testWidgets('Home / End stop at a bound in the middle of a week', (
      tester,
    ) async {
      // Wednesday 14 to Friday 16 October 2026.
      await _pump(
        tester,
        _date(
          firstDate: DateTime(2026, 10, 14),
          lastDate: DateTime(2026, 10, 16),
          initialDate: DateTime(2026, 10, 15),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(focusedDay(tester), '14');
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(focusedDay(tester), '16');
    });

    testWidgets('bounds compare days: a one-day range with times is valid', (
      tester,
    ) async {
      await _pump(
        tester,
        _date(
          firstDate: DateTime(2026, 10, 14, 18),
          lastDate: DateTime(2026, 10, 14, 9),
        ),
      );
      expect(dayWidget(tester, 14).enabled, isTrue);
      expect(dayWidget(tester, 15).enabled, isFalse);
    });

    testWidgets('a long disabled stretch does not hang the keys', (
      tester,
    ) async {
      await _pump(
        tester,
        _date(
          initialDate: DateTime(2026, 10, 14),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          predicate: (day) => day == DateTime(2026, 10, 14),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(focusedDay(tester), '14');
    });
  });

  group('DateRangePicker', () {
    bool notThe15th(DateTime day) => day != DateTime(2026, 11, 15);

    testWidgets('an end across a disabled day starts the period again', (
      tester,
    ) async {
      await _pump(tester, _range(predicate: notThe15th));
      await tester.tap(dayCell(12));
      await tester.tap(dayCell(18));
      await tester.pump();
      expect(dayWidget(tester, 18).selected, isTrue);
      expect(dayWidget(tester, 12).selected, isFalse);
      expect(buttonLabelled(tester, 'Применить').onPressed, isNull);
    });

    testWidgets('Shift + arrow across a disabled day starts again', (
      tester,
    ) async {
      await _pump(tester, _range(predicate: notThe15th));
      await tester.tap(dayCell(14));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      // 15 is skipped; 14…16 would cross it.
      expect(dayWidget(tester, 16).selected, isTrue);
      expect(dayWidget(tester, 14).selected, isFalse);
    });

    testWidgets('a new predicate drops a period that crosses a disabled day', (
      tester,
    ) async {
      final period = DateTimeRange(
        start: DateTime(2026, 11, 12),
        end: DateTime(2026, 11, 18),
      );
      await _pump(tester, _range(initialRange: period));
      expect(dayWidget(tester, 18).selected, isTrue);
      await _pump(tester, _range(initialRange: period, predicate: notThe15th));
      expect(dayWidget(tester, 12).selected, isTrue);
      expect(dayWidget(tester, 18).selected, isFalse);
    });

    testWidgets('Two Months up to December 2026: November and December, '
        'one arrow each side, Next disabled, one live region', (tester) async {
      await pumpPickerApp(
        tester,
        width: 900,
        child: SizedBox(
          width: DsSize.dateRangePickerTwoMonthsWidth,
          child: _range(
            layout: DsDateRangePickerLayout.twoMonths,
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 12, 15),
          ),
        ),
      );
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      final arrows = tester
          .widgetList<DsIconButton>(find.byType(DsIconButton))
          .toList();
      expect(arrows.map((arrow) => arrow.semanticLabel), [
        'Previous month',
        'Next month',
      ]);
      expect(arrows.last.onPressed, isNull);
      final live = tester
          .widgetList<DsMonthNavigation>(find.byType(DsMonthNavigation))
          .where((navigation) => navigation.announcement != null);
      expect(live.single.announcement, 'November 2026 – December 2026');
    });

    testWidgets('bounds in one month: no month before firstDate', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        width: 900,
        child: SizedBox(
          width: DsSize.dateRangePickerTwoMonthsWidth,
          child: _range(
            layout: DsDateRangePickerLayout.twoMonths,
            firstDate: DateTime(2026, 11, 3),
            lastDate: DateTime(2026, 11, 20),
            currentDate: DateTime(2026, 11, 10),
          ),
        ),
      );
      expect(find.text('October 2026'), findsNothing);
      expect(find.text('November 2026'), findsOneWidget);
      final arrows = tester.widgetList<DsIconButton>(
        find.byType(DsIconButton),
      );
      expect(arrows.every((arrow) => arrow.onPressed == null), isTrue);
    });
  });

  group('TimePicker', () {
    testWidgets('onChanged once per change, not for the same time', (
      tester,
    ) async {
      final changes = <TimeOfDay>[];
      await _pump(
        tester,
        _time(
          onChanged: changes.add,
          quickTimes: const [TimeOfDay(hour: 9, minute: 0)],
        ),
      );
      await tester.tap(find.text('09:00'));
      await tester.pump();
      await tester.tap(find.text('09:00'));
      await tester.pump();
      expect(changes, [const TimeOfDay(hour: 9, minute: 0)]);
    });

    testWidgets('a new minute step and initial time apply', (tester) async {
      await _pump(
        tester,
        _time(initial: const TimeOfDay(hour: 18, minute: 37)),
      );
      expect(_minutes(tester), '37');
      await _pump(
        tester,
        _time(initial: const TimeOfDay(hour: 18, minute: 37), minuteStep: 15),
      );
      expect(_minutes(tester), '30');
      await _pump(
        tester,
        _time(initial: const TimeOfDay(hour: 7, minute: 50), minuteStep: 15),
      );
      expect(_minutes(tester), '45');
    });

    test('quick times must fit the minute step', () {
      expect(
        () => _time(
          minuteStep: 15,
          quickTimes: const [TimeOfDay(hour: 9, minute: 10)],
        ),
        throwsAssertionError,
      );
    });
  });

  group('overlays', () {
    for (final width in [390.0, 1280.0]) {
      testWidgets('focus returns to the opener after Escape at $width', (
        tester,
      ) async {
        await expectFocusReturns(
          tester,
          width: width,
          (context) => DsDatePicker.show(
            context,
            confirmLabel: 'Готово',
            firstDate: pickerFirst,
            lastDate: pickerLast,
            currentDate: pickerToday,
          ),
        );
        await expectFocusReturns(
          tester,
          width: width,
          (context) => DsDateRangePicker.show(
            context,
            applyLabel: 'Применить',
            cancelLabel: 'Отмена',
            firstDate: pickerFirst,
            lastDate: pickerLast,
            currentDate: pickerToday,
          ),
        );
        await expectFocusReturns(
          tester,
          width: width,
          (context) => DsTimePicker.show(context, confirmLabel: 'Готово'),
        );
      });
    }

    testWidgets('a short landscape sheet scrolls instead of overflowing', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        width: 800,
        height: 360,
        open: (context) => DsDatePicker.show(
          context,
          title: 'Выберите дату',
          confirmLabel: 'Готово',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          currentDate: pickerToday,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<DateTime>), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the range dialog at 1280 × 600 scrolls instead of '
        'overflowing', (tester) async {
      await pumpPickerApp(
        tester,
        width: 1280,
        height: 600,
        open: (context) => DsDateRangePicker.show(
          context,
          title: 'Выберите период',
          applyLabel: 'Применить',
          cancelLabel: 'Отмена',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          currentDate: pickerToday,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DsDateRangePicker), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
