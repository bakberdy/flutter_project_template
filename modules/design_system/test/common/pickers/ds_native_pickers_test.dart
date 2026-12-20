import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/pickers/internal/ds_cupertino_picker_sheet.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'picker_harness.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    void Function(BuildContext context) open, {
    double width = 390,
  }) async {
    await pumpPickerApp(tester, width: width, open: open);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  group('Android: the Material dialogs', () {
    testWidgets('DatePicker: the date dialog, confirm returns the day', (
      tester,
    ) async {
      DateTime? result;
      await open(tester, (context) async {
        result = await DsDatePicker.show(
          context,
          confirmLabel: 'Done',
          title: 'Birthday',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          initialDate: DateTime(2026, 10, 14),
          currentDate: pickerToday,
        );
      });
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(find.byType(DsBottomSheet<DateTime>), findsNothing);
      expect(find.text('Birthday'), findsOneWidget);
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, DateTime(2026, 10, 20));
    });

    testWidgets('TimePicker: the time dialog; the minute steps down', (
      tester,
    ) async {
      TimeOfDay? result;
      await open(tester, (context) async {
        result = await DsTimePicker.show(
          context,
          confirmLabel: 'Done',
          initialTime: const TimeOfDay(hour: 9, minute: 7),
          minuteStep: 5,
        );
      });
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, const TimeOfDay(hour: 9, minute: 5));
    });

    testWidgets('DateRangePicker: the range dialog; Cancel returns null', (
      tester,
    ) async {
      var closed = false;
      DateTimeRange? result;
      await open(tester, (context) async {
        result = await DsDateRangePicker.show(
          context,
          applyLabel: 'Apply',
          cancelLabel: 'Cancel',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          currentDate: pickerToday,
        );
        closed = true;
        // The test font is wider than any real one: the headline of the
        // full-screen dialog needs more than a phone width.
      }, width: 600);
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(result, isNull);
    });

    testWidgets('designSystem keeps the design system sheet', (tester) async {
      await open(tester, (context) async {
        await DsDatePicker.show(
          context,
          confirmLabel: 'Done',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          style: DsPickerStyle.designSystem,
        );
      });
      expect(find.byType(DsBottomSheet<DateTime>), findsOneWidget);
      expect(find.byType(DatePickerDialog), findsNothing);
    });
  });

  group('iOS: the Cupertino wheels', () {
    final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);

    testWidgets('DatePicker: date wheels in a sheet; Done returns the day', (
      tester,
    ) async {
      DateTime? result;
      await open(tester, (context) async {
        result = await DsDatePicker.show(
          context,
          confirmLabel: 'Done',
          title: 'Birthday',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          initialDate: DateTime(2026, 10, 14),
        );
      });
      final wheels = tester.widget<CupertinoDatePicker>(
        find.byType(CupertinoDatePicker),
      );
      expect(wheels.mode, CupertinoDatePickerMode.date);
      expect(wheels.initialDateTime, DateTime(2026, 10, 14));
      expect(wheels.minimumDate, pickerFirst);
      expect(wheels.maximumDate, pickerLast);
      expect(find.text('Birthday'), findsOneWidget);
      expect(find.byType(DatePickerDialog), findsNothing);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, DateTime(2026, 10, 14));
      expect(find.byType(DsCupertinoPickerSheet), findsNothing);
    }, variant: iOS);

    testWidgets('DatePicker: Cancel returns null', (tester) async {
      var closed = false;
      DateTime? result = DateTime(2000);
      await open(tester, (context) async {
        result = await DsDatePicker.show(
          context,
          confirmLabel: 'Done',
          firstDate: pickerFirst,
          lastDate: pickerLast,
        );
        closed = true;
      });
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
      expect(result, isNull);
    }, variant: iOS);

    testWidgets('DatePicker: without a day the wheels start on an allowed '
        'day within the bounds', (tester) async {
      await open(tester, (context) async {
        await DsDatePicker.show(
          context,
          confirmLabel: 'Done',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          currentDate: DateTime(2028, 3),
          selectableDayPredicate: (day) => day.weekday != DateTime.friday,
        );
      });
      final wheels = tester.widget<CupertinoDatePicker>(
        find.byType(CupertinoDatePicker),
      );
      // 2028 is past the last day; 31 December 2027 is a Friday.
      expect(wheels.initialDateTime, DateTime(2027, 12, 30));
    }, variant: iOS);

    testWidgets('TimePicker: time wheels stepped by the minute step', (
      tester,
    ) async {
      TimeOfDay? result;
      await open(tester, (context) async {
        result = await DsTimePicker.show(
          context,
          confirmLabel: 'Done',
          initialTime: const TimeOfDay(hour: 18, minute: 32),
          minuteStep: 15,
        );
      });
      final wheels = tester.widget<CupertinoDatePicker>(
        find.byType(CupertinoDatePicker),
      );
      expect(wheels.mode, CupertinoDatePickerMode.time);
      expect(wheels.minuteInterval, 15);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, const TimeOfDay(hour: 18, minute: 30));
    }, variant: iOS);

    testWidgets('DateRangePicker: no native range, the design system sheet', (
      tester,
    ) async {
      await open(tester, (context) async {
        await DsDateRangePicker.show(
          context,
          applyLabel: 'Apply',
          cancelLabel: 'Cancel',
          firstDate: pickerFirst,
          lastDate: pickerLast,
        );
      });
      expect(find.byType(DsBottomSheet<DateTimeRange>), findsOneWidget);
      expect(find.byType(DateRangePickerDialog), findsNothing);
    }, variant: iOS);

    testWidgets('the sheet takes its colours from the theme', (tester) async {
      await open(tester, (context) async {
        await DsTimePicker.show(context, confirmLabel: 'Done');
      });
      final context = tester.element(find.byType(DsCupertinoPickerSheet));
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(DsCupertinoPickerSheet),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        (box.decoration as BoxDecoration).color,
        context.dsColors.surfaceContainerLow,
      );
      final done = tester.widget<Text>(find.text('Done'));
      expect(done.style?.color, context.dsColors.primary);
    }, variant: iOS);
  });
}
