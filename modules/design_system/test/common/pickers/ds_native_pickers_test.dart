import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/pickers/internal/ds_cupertino_picker_sheet.dart';
import 'package:design_system/src/common/pickers/internal/native/messages.g.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'picker_harness.dart';

/// Answers the picker channels like the operating system and records the
/// request. Without it the channels are unanswered, as on a platform without
/// the plugin.
class _SystemPickers {
  _SystemPickers(WidgetTester tester) {
    _answer(tester, 'pickDate', (arguments) {
      first = arguments[1] as NativeDay?;
      initial = arguments[3] as NativeDay?;
      return NativeDay(year: 2026, month: 10, day: 20);
    });
    _answer(tester, 'pickTime', (arguments) {
      time = arguments[1] as NativeTime?;
      minuteInterval = arguments[2] as int?;
      return NativeTime(hour: 9, minute: 47);
    });
  }

  NativePickerStyle? style;
  NativeDay? first;
  NativeDay? initial;
  NativeTime? time;
  int? minuteInterval;

  void _answer(
    WidgetTester tester,
    String method,
    Object? Function(List<Object?> arguments) reply,
  ) {
    final channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.design_system.NativePickersHostApi.$method',
      NativePickersHostApi.pigeonChannelCodec,
    );
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockDecodedMessageHandler<Object?>(channel, (message) async {
        final arguments = message as List<Object?>? ?? const [];
        style = arguments[0] as NativePickerStyle?;
        return <Object?>[reply(arguments)];
      });
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<Object?>(channel, null),
    );
  }
}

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

  group('Android: the design system pickers', () {
    testWidgets('DatePicker: the design system sheet, no system picker', (
      tester,
    ) async {
      DateTime? result;
      await pumpPickerApp(
        tester,
        open: (context) async {
          result = await DsDatePicker.show(
            context,
            confirmLabel: 'Done',
            title: 'Birthday',
            firstDate: pickerFirst,
            lastDate: pickerLast,
            initialDate: DateTime(2026, 10, 14),
            currentDate: pickerToday,
          );
        },
      );
      final host = _SystemPickers(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<DateTime>), findsOneWidget);
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(host.style, isNull);
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, DateTime(2026, 10, 20));
    });

    testWidgets('TimePicker: the design system sheet, no system picker', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        open: (context) => DsTimePicker.show(
          context,
          confirmLabel: 'Done',
          initialTime: const TimeOfDay(hour: 9, minute: 5),
          minuteStep: 5,
        ),
      );
      final host = _SystemPickers(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DsBottomSheet<TimeOfDay>), findsOneWidget);
      expect(find.byType(TimePickerDialog), findsNothing);
      expect(host.style, isNull);
    });

    testWidgets('DateRangePicker: the design system sheet', (tester) async {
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

  group('iOS: the system pickers', () {
    final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);

    testWidgets(
      'DatePicker: the operating system draws it, no Flutter dialog',
      (
        tester,
      ) async {
        DateTime? result;
        await pumpPickerApp(
          tester,
          open: (context) async {
            result = await DsDatePicker.show(
              context,
              confirmLabel: 'Done',
              title: 'Birthday',
              firstDate: pickerFirst,
              lastDate: pickerLast,
              initialDate: DateTime(2026, 10, 14),
            );
          },
        );
        final host = _SystemPickers(tester);
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.byType(DatePickerDialog), findsNothing);
        expect(find.byType(DsBottomSheet<DateTime>), findsNothing);
        expect(result, DateTime(2026, 10, 20));
        expect(host.style?.confirmLabel, 'Done');
        expect(host.style?.title, 'Birthday');
        expect(host.first?.year, 2026);
        expect(host.initial?.day, 14);
      },
      variant: iOS,
    );

    testWidgets('TimePicker: snaps the system answer to the minute step', (
      tester,
    ) async {
      TimeOfDay? result;
      await pumpPickerApp(
        tester,
        open: (context) async {
          result = await DsTimePicker.show(
            context,
            confirmLabel: 'Done',
            minuteStep: 5,
            initialTime: const TimeOfDay(hour: 8, minute: 30),
          );
        },
      );
      final host = _SystemPickers(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsNothing);
      expect(result, const TimeOfDay(hour: 9, minute: 45));
      expect(host.minuteInterval, 5);
    }, variant: iOS);

    testWidgets('a day predicate keeps the Flutter wheels', (tester) async {
      await pumpPickerApp(
        tester,
        open: (context) => DsDatePicker.show(
          context,
          confirmLabel: 'Done',
          firstDate: pickerFirst,
          lastDate: pickerLast,
          initialDate: DateTime(2026, 10, 14),
          selectableDayPredicate: (day) => day.weekday != DateTime.sunday,
        ),
      );
      final host = _SystemPickers(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DsCupertinoPickerSheet), findsOneWidget);
      expect(host.style, isNull);
    }, variant: iOS);
  });
}
