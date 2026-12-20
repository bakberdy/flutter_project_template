import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_digit_mask_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../pickers/picker_harness.dart';
import 'support/selection_harness.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('ru'),
}) => pumpPickerApp(
  tester,
  width: 390,
  locale: locale,
  textScale: 1,
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

String _text(WidgetTester tester, [int index = 0]) => tester
    .widget<EditableText>(find.byType(EditableText).at(index))
    .controller
    .text;

void main() {
  group('DsDigitMaskFormatter', () {
    const mask = DsDigitMaskFormatter(DsDigitMaskFormatter.dayMonth);
    String type(String before, String after) => mask
        .formatEditUpdate(
          TextEditingValue(text: before),
          TextEditingValue(text: after),
        )
        .text;

    test('writes the separator after the second digit', () {
      expect(type('', '1'), '1');
      expect(type('1', '14'), '14.');
      expect(type('14.', '14.1'), '14.1');
      expect(type('14.1', '14.12'), '14.12');
    });

    test('keeps two pairs and digits only', () {
      expect(type('14.12', '14.123'), '14.12');
      expect(type('', 'ab'), '');
      expect(type('', '1412'), '14.12');
    });

    test('Backspace over the separator removes the digit before it', () {
      expect(type('14.', '14'), '1');
      expect(type('14.1', '14.'), '14');
    });

    TextEditingValue edit(
      String pattern,
      (String, int, int) before,
      (String, int) after,
    ) => DsDigitMaskFormatter(pattern).formatEditUpdate(
      TextEditingValue(
        text: before.$1,
        selection: TextSelection(
          baseOffset: before.$2,
          extentOffset: before.$3,
        ),
      ),
      TextEditingValue(
        text: after.$1,
        selection: TextSelection.collapsed(offset: after.$2),
      ),
    );

    test('a full date, and a pasted one without its zeros', () {
      const date = DsDigitMaskFormatter.date;
      expect(edit(date, ('', 0, 0), ('07112026', 8)).text, '07.11.2026');
      expect(edit(date, ('', 0, 0), ('7.1.2026', 8)).text, '07.01.2026');
    });

    test('a separator after one digit completes the pair with a zero', () {
      final value = edit(DsDigitMaskFormatter.time, ('9', 1, 1), ('9:', 2));
      expect(value.text, '09:');
      expect(value.selection.extentOffset, 3);
    });

    test('a period: the mask writes the dash; Backspace passes it', () {
      const range = DsDigitMaskFormatter.dateRange;
      expect(
        edit(range, ('12.11.202', 9, 9), ('12.11.2026', 10)).text,
        '12.11.2026 – ',
      );
      expect(
        edit(range, ('12.11.2026 – ', 13, 13), ('12.11.2026 –', 12)).text,
        '12.11.202',
      );
    });

    test('a digit typed inside a complete text replaces the next one', () {
      final value = edit(
        DsDigitMaskFormatter.date,
        ('07.11.2026', 0, 0),
        ('107.11.2026', 1),
      );
      expect(value.text, '17.11.2026');
      expect(value.selection.extentOffset, 1);
    });

    test('typing over a selected text starts anew', () {
      final value = edit(
        DsDigitMaskFormatter.time,
        ('10:00', 0, 5),
        (
          '1',
          1,
        ),
      );
      expect(value.text, '1');
      expect(value.selection.extentOffset, 1);
    });

    test('Delete before a separator removes the digit after it', () {
      final value = edit(
        DsDigitMaskFormatter.time,
        ('12:34', 2, 2),
        (
          '1234',
          2,
        ),
      );
      expect(value.text, '12:4');
      expect(value.selection.extentOffset, 2);
    });
  });

  group('DateField', () {
    Widget date(
      List<DateTime?> changes, {
      DateTime? value,
      SelectableDayPredicate? predicate,
      VoidCallback? onCompleted,
      FocusNode? focusNode,
    }) => SelectionHost<DateTime?>(
      initial: value,
      changes: changes,
      builder: (value, onChanged) => DsDateField(
        label: 'Date',
        value: value,
        onChanged: onChanged,
        onCompleted: onCompleted,
        focusNode: focusNode,
        firstDate: pickerFirst,
        lastDate: pickerLast,
        currentDate: pickerToday,
        selectableDayPredicate: predicate,
        confirmLabel: 'Done',
        pickerStyle: DsPickerStyle.designSystem,
      ),
    );

    for (final (locale, placeholder) in const [
      (Locale('ru'), 'ДД.ММ.ГГГГ'),
      (Locale('kk'), 'КК.АА.ЖЖЖЖ'),
      (Locale('en'), 'DD.MM.YYYY'),
    ]) {
      testWidgets('one format in every locale ($locale)', (tester) async {
        await _pump(tester, date([]), locale: locale);
        expect(find.text(placeholder), findsOneWidget);
        await _pump(
          tester,
          KeyedSubtree(
            key: UniqueKey(),
            child: date([], value: DateTime(2026, 11, 7)),
          ),
          locale: locale,
        );
        expect(_text(tester), '07.11.2026');
      });
    }

    testWidgets('a complete date is reported at once and completes', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      var completed = 0;
      await _pump(tester, date(changes, onCompleted: () => completed++));
      await tester.enterText(find.byType(EditableText), '0711');
      await tester.pump();
      expect(_text(tester), '07.11.');
      expect(changes, isEmpty);
      await tester.enterText(find.byType(EditableText), '07.11.2026');
      await tester.pump();
      expect(changes, [DateTime(2026, 11, 7)]);
      expect(completed, 1);
    });

    testWidgets('31.02 and a day out of range: the error, the text stays, '
        'the value is null', (tester) async {
      final changes = <DateTime?>[];
      await _pump(tester, date(changes, value: DateTime(2026, 11, 7)));
      await tester.enterText(find.byType(EditableText), '31.02.2026');
      await tester.pump();
      expect(find.text('Введите дату в формате 31.12.2027'), findsOneWidget);
      expect(_text(tester), '31.02.2026');
      expect(changes, [null]);
      await tester.enterText(find.byType(EditableText), '01.01.2030');
      await tester.pump();
      expect(
        find.text('Выберите дату с 01.01.2026 по 31.12.2027'),
        findsOneWidget,
      );
      expect(changes, [null]);
    });

    testWidgets('an unfinished date is null at once, an error on blur', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      await _pump(tester, date(changes, value: DateTime(2026, 11, 7)));
      await tester.enterText(find.byType(EditableText), '07.1');
      await tester.pump();
      expect(changes, [null]);
      expect(find.textContaining('Введите дату'), findsNothing);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(find.textContaining('Введите дату'), findsOneWidget);
      expect(_text(tester), '07.1');
      expect(changes, [null]);
    });

    testWidgets('an emptied field reports null', (tester) async {
      final changes = <DateTime?>[];
      await _pump(tester, date(changes, value: DateTime(2026, 11, 7)));
      await tester.enterText(find.byType(EditableText), '');
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(changes, [null]);
      expect(_text(tester), '');
    });

    testWidgets('emptied, but the owner keeps the value: shown again', (
      tester,
    ) async {
      await _pump(
        tester,
        DsDateField(
          label: 'Date',
          value: DateTime(2026, 11, 7),
          onChanged: (_) {},
          firstDate: pickerFirst,
          lastDate: pickerLast,
          confirmLabel: 'Done',
          pickerStyle: DsPickerStyle.designSystem,
        ),
      );
      await tester.enterText(find.byType(EditableText), '');
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.pump();
      expect(_text(tester), '07.11.2026');
    });

    testWidgets('a day rejected by the predicate is "not available"', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      await _pump(
        tester,
        date(changes, predicate: (day) => day.weekday < DateTime.saturday),
      );
      await tester.enterText(find.byType(EditableText), '07.11.2026');
      await tester.pump();
      expect(find.text('Этот день недоступен'), findsOneWidget);
      expect(changes, isEmpty);
    });

    for (final width in [390.0]) {
      testWidgets('the icon opens the picker at $width; a day replaces the '
          'text', (tester) async {
        final changes = <DateTime?>[];
        await pumpPickerApp(
          tester,
          width: width,
          child: date(changes, value: DateTime(2026, 11, 7, 15, 30)),
        );
        await tester.tap(find.byType(DsIconButton));
        await tester.pumpAndSettle();
        // The same day again is no change.
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(changes, isEmpty);
        await tester.tap(find.byType(DsIconButton));
        await tester.pumpAndSettle();
        await tester.tap(dayCell(20));
        await tester.pump();
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(changes, [DateTime(2026, 11, 20)]);
        expect(_text(tester), '20.11.2026');
      });
    }
  });

  group('DateField picker years', () {
    Widget field(List<DateTime?> changes, {DateTime? displayDate}) =>
        SelectionHost<DateTime?>(
          initial: null,
          changes: changes,
          builder: (value, onChanged) => DsDateField(
            label: 'Date',
            value: value,
            onChanged: onChanged,
            firstDate: DateTime(2000),
            lastDate: DateTime(2030, 12, 31),
            currentDate: pickerToday,
            pickerInitialDisplayDate: displayDate,
            confirmLabel: 'Done',
            pickerStyle: DsPickerStyle.designSystem,
          ),
        );

    testWidgets('a day, then a year: Done saves the day in that year', (
      tester,
    ) async {
      final changes = <DateTime?>[];
      await _pump(tester, field(changes));
      await tester.tap(find.byType(DsIconButton));
      await tester.pumpAndSettle();
      await tester.tap(dayCell(9));
      await tester.pump();
      await tester.tap(find.text('Октябрь 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2020'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(changes, [DateTime(2020, 10, 9)]);
      expect(_text(tester), '09.10.2020');
    });

    testWidgets('an empty field opens the picker on its display month', (
      tester,
    ) async {
      await _pump(tester, field([], displayDate: DateTime(2008, 12)));
      await tester.tap(find.byType(DsIconButton));
      await tester.pumpAndSettle();
      expect(find.text('Декабрь 2008'), findsOneWidget);
    });
  });

  group('DateRangeField', () {
    Widget range(
      List<DateTimeRange?> changes, {
      DateTimeRange? value,
      SelectableDayPredicate? predicate,
    }) => SelectionHost<DateTimeRange?>(
      initial: value,
      changes: changes,
      builder: (value, onChanged) => DsDateRangeField(
        label: 'Period',
        value: value,
        onChanged: onChanged,
        firstDate: pickerFirst,
        lastDate: pickerLast,
        currentDate: pickerToday,
        selectableDayPredicate: predicate,
        applyLabel: 'Apply',
        cancelLabel: 'Cancel',
        pickerStyle: DsPickerStyle.designSystem,
      ),
    );

    testWidgets('a typed period is reported at once', (tester) async {
      final changes = <DateTimeRange?>[];
      await _pump(tester, range(changes));
      expect(find.text('ДД.ММ.ГГГГ – ДД.ММ.ГГГГ'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '2812202603012027');
      await tester.pump();
      expect(_text(tester), '28.12.2026 – 03.01.2027');
      expect(changes, [
        DateTimeRange(start: DateTime(2026, 12, 28), end: DateTime(2027, 1, 3)),
      ]);
    });

    testWidgets('wrong order, an unavailable day, one date only', (
      tester,
    ) async {
      final changes = <DateTimeRange?>[];
      await _pump(
        tester,
        range(changes, predicate: (day) => day.weekday < DateTime.saturday),
      );
      final input = find.byType(EditableText);
      await tester.enterText(input, '18.11.2026 – 12.11.2026');
      await tester.pump();
      expect(find.text('Конец периода раньше начала'), findsOneWidget);
      await tester.enterText(input, '06.11.2026 – 09.11.2026');
      await tester.pump();
      expect(find.text('Этот день недоступен'), findsOneWidget);
      await tester.enterText(input, '12.11.2026');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.textContaining('Введите период в формате'), findsOneWidget);
      expect(changes, isEmpty);
    });

    testWidgets('the calendar icon applies a new period', (tester) async {
      final changes = <DateTimeRange?>[];
      await _pump(
        tester,
        range(
          changes,
          value: DateTimeRange(
            start: DateTime(2026, 11, 12),
            end: DateTime(2026, 11, 18),
          ),
        ),
      );
      expect(_text(tester), '12.11.2026 – 18.11.2026');
      await tester.tap(find.byType(DsIconButton));
      await tester.pumpAndSettle();
      expect(find.byType(DsDateRangePicker), findsOneWidget);
      await tester.tap(dayCell(2));
      await tester.pump();
      await tester.tap(dayCell(5));
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(changes, [
        DateTimeRange(start: DateTime(2026, 11, 2), end: DateTime(2026, 11, 5)),
      ]);
    });
  });

  group('DateField without a year', () {
    Widget date({
      required List<DsDayMonth?> typed,
      List<DateTime?>? picked,
      DateTime? value,
      VoidCallback? onCompleted,
      String? helperText,
    }) => DsDateField(
      label: 'Дата',
      value: value,
      withYear: false,
      onDayMonthChanged: typed.add,
      onChanged: picked?.add,
      onCompleted: onCompleted,
      firstDate: pickerFirst,
      lastDate: pickerLast,
      currentDate: pickerToday,
      confirmLabel: 'Выбрать дату',
      helperText: helperText,
      pickerStyle: DsPickerStyle.designSystem,
    );

    testWidgets('numeric keyboard, the calendar icon at the end', (
      tester,
    ) async {
      await _pump(tester, date(typed: []));
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(input.keyboardType, TextInputType.number);
      expect(find.bySemanticsLabel('Открыть календарь'), findsOneWidget);
      expect(find.text('ДД.ММ'), findsOneWidget);
    });

    testWidgets('a complete text is reported at once and completes', (
      tester,
    ) async {
      final typed = <DsDayMonth?>[];
      var completed = 0;
      await _pump(
        tester,
        date(typed: typed, onCompleted: () => completed++),
      );
      await tester.enterText(find.byType(EditableText), '14');
      await tester.pump();
      expect(_text(tester), '14.');
      expect(typed, isEmpty);
      await tester.enterText(find.byType(EditableText), '14.12');
      await tester.pump();
      expect(typed, [(day: 14, month: 12)]);
      expect(completed, 1);
    });

    testWidgets('shows the day and month of the value, without a year', (
      tester,
    ) async {
      await _pump(
        tester,
        date(
          typed: [],
          value: DateTime(2026, 12, 14),
          helperText: 'Суббота, 14 декабря 2026',
        ),
      );
      expect(_text(tester), '14.12');
      expect(find.text('Суббота, 14 декабря 2026'), findsOneWidget);
    });

    testWidgets('a day that does not exist shows the format error', (
      tester,
    ) async {
      final typed = <DsDayMonth?>[];
      var completed = 0;
      await _pump(
        tester,
        date(typed: typed, onCompleted: () => completed++),
      );
      await tester.enterText(find.byType(EditableText), '31.02');
      await tester.pump();
      expect(typed, isEmpty);
      expect(completed, 0);
      expect(find.text('Введите дату в формате 31.12'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '29.02');
      await tester.pump();
      expect(typed, [(day: 29, month: 2)]);
    });

    testWidgets('the icon opens the picker; its day is a full date', (
      tester,
    ) async {
      final typed = <DsDayMonth?>[];
      final picked = <DateTime?>[];
      await _pump(
        tester,
        date(typed: typed, picked: picked, value: DateTime(2026, 11, 7)),
      );
      await tester.tap(find.bySemanticsLabel('Открыть календарь'));
      await tester.pumpAndSettle();
      expect(find.byType(DsDatePicker), findsOneWidget);
      await tester.tap(dayCell(20));
      await tester.pump();
      await tester.tap(find.text('Выбрать дату'));
      await tester.pumpAndSettle();
      expect(picked, [DateTime(2026, 11, 20)]);
      expect(typed, isEmpty);
      expect(_text(tester), '20.11');
    });
  });

  group('TimeField', () {
    Widget time({
      required List<TimeOfDay?> changes,
      TimeOfDay? value,
      VoidCallback? onCompleted,
      String? errorText,
    }) => DsTimeField(
      label: 'Время',
      value: value,
      onChanged: changes.add,
      onCompleted: onCompleted,
      confirmLabel: 'Готово',
      errorText: errorText,
      pickerStyle: DsPickerStyle.designSystem,
    );

    testWidgets('the mask writes the colon; a complete time completes', (
      tester,
    ) async {
      final changes = <TimeOfDay?>[];
      var completed = 0;
      await _pump(
        tester,
        time(changes: changes, onCompleted: () => completed++),
      );
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(input.keyboardType, TextInputType.number);
      await tester.enterText(find.byType(EditableText), '10');
      await tester.pump();
      expect(_text(tester), '10:');
      await tester.enterText(find.byType(EditableText), '10:00');
      await tester.pump();
      expect(changes, [const TimeOfDay(hour: 10, minute: 0)]);
      expect(completed, 1);
    });

    testWidgets('"25:00" errors and does not complete', (tester) async {
      final changes = <TimeOfDay?>[];
      var completed = 0;
      await _pump(
        tester,
        time(changes: changes, onCompleted: () => completed++),
      );
      await tester.enterText(find.byType(EditableText), '25:00');
      await tester.pump();
      expect(changes, isEmpty);
      expect(completed, 0);
      expect(find.text('Введите время в формате 18:30'), findsOneWidget);
    });

    testWidgets('the clock icon opens the time picker', (tester) async {
      final changes = <TimeOfDay?>[];
      await _pump(
        tester,
        time(changes: changes, value: const TimeOfDay(hour: 8, minute: 0)),
      );
      expect(_text(tester), '08:00');
      await tester.tap(find.bySemanticsLabel('Выбрать время'));
      await tester.pumpAndSettle();
      expect(find.byType(DsTimePicker), findsOneWidget);
    });

    testWidgets('the text is selected on focus, so typing replaces it', (
      tester,
    ) async {
      final changes = <TimeOfDay?>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        DsTimeField(
          label: 'Время',
          value: const TimeOfDay(hour: 12, minute: 0),
          focusNode: focus,
          onChanged: changes.add,
          confirmLabel: 'Готово',
          pickerStyle: DsPickerStyle.designSystem,
        ),
      );
      focus.requestFocus();
      await tester.pump();
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(
        input.controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
    });

    testWidgets('typed minutes off the minute step are rejected', (
      tester,
    ) async {
      final changes = <TimeOfDay?>[];
      await _pump(
        tester,
        DsTimeField(
          label: 'Время',
          onChanged: changes.add,
          confirmLabel: 'Готово',
          minuteStep: 5,
          pickerStyle: DsPickerStyle.designSystem,
        ),
      );
      await tester.enterText(find.byType(EditableText), '08:07');
      await tester.pump();
      expect(find.text('Выберите минуты с шагом 5'), findsOneWidget);
      expect(changes, isEmpty);
      await tester.enterText(find.byType(EditableText), '08:10');
      await tester.pump();
      expect(changes, [const TimeOfDay(hour: 8, minute: 10)]);
    });

    testWidgets('the caller error shows under the field', (tester) async {
      await _pump(
        tester,
        time(
          changes: [],
          value: const TimeOfDay(hour: 8, minute: 0),
          errorText: 'Это время уже прошло',
        ),
      );
      expect(find.text('Это время уже прошло'), findsOneWidget);
    });
  });
}
