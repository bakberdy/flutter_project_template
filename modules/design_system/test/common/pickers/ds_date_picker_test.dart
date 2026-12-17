import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/pickers/internal/ds_year_grid.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'picker_harness.dart';

DsDatePicker _picker({
  ValueChanged<DateTime>? onConfirm,
  DateTime? initialDate,
  DateTime? initialDisplayDate,
  DateTime? firstDate,
  DateTime? lastDate,
  SelectableDayPredicate? predicate,
  String? title = 'Выберите дату',
  ValueChanged<DateTime>? onChanged,
  bool autofocus = true,
}) => DsDatePicker(
  title: title,
  confirmLabel: 'Готово',
  onConfirm: onConfirm ?? (_) {},
  initialDate: initialDate,
  initialDisplayDate: initialDisplayDate,
  firstDate: firstDate ?? pickerFirst,
  lastDate: lastDate ?? pickerLast,
  currentDate: pickerToday,
  selectableDayPredicate: predicate,
  onChanged: onChanged,
  autofocus: autofocus,
);

void main() {
  usePackageAssets();

  group('DsDatePicker locale', () {
    testWidgets('en: month label, Sunday first, 1 October on Thursday', (
      tester,
    ) async {
      await pumpPickerApp(tester, child: _picker());
      expect(find.text('October 2026'), findsOneWidget);
      final headers = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
      for (final header in headers) {
        expect(find.text(header), findsOneWidget);
      }
      expect(
        tester.getCenter(find.text('Sun')).dx,
        lessThan(tester.getCenter(find.text('Mon')).dx),
      );
      // Thursday column (fifth) in en.
      expect(
        tester.getCenter(dayCell(1)).dx,
        moreOrLessEquals(tester.getCenter(find.text('Thu')).dx, epsilon: 1),
      );
    });

    testWidgets('ru: «Октябрь 2026», Monday first', (tester) async {
      await pumpPickerApp(tester, locale: const Locale('ru'), child: _picker());
      expect(find.text('Октябрь 2026'), findsOneWidget);
      expect(
        tester.getCenter(find.text('Пн')).dx,
        lessThan(tester.getCenter(find.text('Вт')).dx),
      );
      expect(
        tester.getCenter(dayCell(1)).dx,
        moreOrLessEquals(tester.getCenter(find.text('Чт')).dx, epsilon: 1),
      );
    });

    testWidgets('kk: month and weekday names of the locale, Monday first', (
      tester,
    ) async {
      await pumpPickerApp(tester, locale: const Locale('kk'), child: _picker());
      String capital(String text) => text[0].toUpperCase() + text.substring(1);
      expect(
        find.text(capital(DateFormat('LLLL y', 'kk').format(pickerToday))),
        findsOneWidget,
      );
      final monday = capital(DateFormat.E('kk').format(DateTime(2026, 10, 26)));
      final tuesday = capital(
        DateFormat.E('kk').format(DateTime(2026, 10, 27)),
      );
      expect(
        tester.getCenter(find.text(monday)).dx,
        lessThan(tester.getCenter(find.text(tuesday)).dx),
      );
    });
  });

  group('DsDatePicker selection', () {
    testWidgets('a tap selects, Confirm reports it; nothing before Confirm', (
      tester,
    ) async {
      final confirmed = <DateTime>[];
      await pumpPickerApp(tester, child: _picker(onConfirm: confirmed.add));
      expect(buttonLabelled(tester, 'Готово').onPressed, isNull);
      await tester.tap(dayCell(15));
      await tester.pump();
      expect(dayWidget(tester, 15).selected, isTrue);
      expect(find.text('October 15, 2026'), findsOneWidget);
      expect(confirmed, isEmpty);
      await tester.tap(find.text('Готово'));
      expect(confirmed, [DateTime(2026, 10, 15)]);
    });

    testWidgets('initial date selected; today has its dot and its name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPickerApp(
        tester,
        child: _picker(initialDate: DateTime(2026, 10, 31)),
      );
      expect(dayWidget(tester, 31).selected, isTrue);
      expect(dayWidget(tester, 30).today, isTrue);
      expect(
        find.bySemanticsLabel('Friday, October 30, 2026, Today'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('bounds and predicate disable days; arrows stop at bounds', (
      tester,
    ) async {
      final confirmed = <DateTime>[];
      await pumpPickerApp(
        tester,
        child: _picker(
          onConfirm: confirmed.add,
          initialDate: DateTime(2026, 9, 2), // outside: ignored
          firstDate: DateTime(2026, 10, 5),
          lastDate: DateTime(2026, 10, 25),
          predicate: (day) => day.weekday != DateTime.sunday,
        ),
      );
      expect(find.text('October 2026'), findsOneWidget);
      expect(dayWidget(tester, 4).enabled, isFalse);
      expect(dayWidget(tester, 26).enabled, isFalse);
      expect(dayWidget(tester, 11).enabled, isFalse); // Sunday
      await tester.tap(dayCell(4));
      await tester.pump();
      expect(dayWidget(tester, 4).selected, isFalse);
      expect(buttonLabelled(tester, 'Готово').onPressed, isNull);
      final arrows = tester.widgetList<DsIconButton>(
        find.byType(DsIconButton),
      );
      expect(arrows.every((arrow) => arrow.onPressed == null), isTrue);
    });
  });

  group('DsDatePicker navigation', () {
    testWidgets('arrow buttons and a swipe change the month', (tester) async {
      await pumpPickerApp(tester, child: _picker());
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pump();
      expect(find.text('November 2026'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pump();
      expect(find.text('October 2026'), findsOneWidget);
      await tester.fling(dayCell(15), const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
      await tester.fling(dayCell(15), const Offset(200, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
    });

    testWidgets('the month label opens the years and a year jumps to it', (
      tester,
    ) async {
      final confirmed = <DateTime>[];
      await pumpPickerApp(
        tester,
        child: _picker(
          onConfirm: confirmed.add,
          firstDate: DateTime(2000),
          lastDate: DateTime(2030, 12, 31),
        ),
      );
      await tester.tap(find.text('October 2026'));
      await tester.pumpAndSettle();
      expect(find.text('2020'), findsOneWidget);
      expect(find.byType(DsYearGrid), findsOneWidget);
      await tester.tap(find.text('2020'));
      await tester.pumpAndSettle();
      expect(find.text('October 2020'), findsOneWidget);
      await tester.tap(dayCell(15));
      await tester.pump();
      await tester.tap(find.text('Готово'));
      expect(confirmed, [DateTime(2020, 10, 15)]);
    });

    testWidgets('a year moves the selected day; Confirm reports the new '
        'year', (tester) async {
      final confirmed = <DateTime>[];
      final changed = <DateTime>[];
      await pumpPickerApp(
        tester,
        child: _picker(
          onConfirm: confirmed.add,
          onChanged: changed.add,
          firstDate: DateTime(2000),
          lastDate: DateTime(2030, 12, 31),
        ),
      );
      await tester.tap(dayCell(9));
      await tester.pump();
      await tester.tap(find.text('October 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2020'));
      await tester.pumpAndSettle();
      expect(find.text('October 2020'), findsOneWidget);
      expect(dayWidget(tester, 9).selected, isTrue);
      expect(find.text('October 9, 2020'), findsOneWidget);
      expect(changed, [DateTime(2026, 10, 9), DateTime(2020, 10, 9)]);
      await tester.tap(find.text('Готово'));
      expect(confirmed, [DateTime(2020, 10, 9)]);
    });

    testWidgets('29 February moved to a common year becomes 28 February', (
      tester,
    ) async {
      final confirmed = <DateTime>[];
      await pumpPickerApp(
        tester,
        child: _picker(
          onConfirm: confirmed.add,
          initialDate: DateTime(2024, 2, 29),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030, 12, 31),
        ),
      );
      await tester.tap(find.text('February 2024'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2023'));
      await tester.pumpAndSettle();
      expect(find.text('February 28, 2023'), findsOneWidget);
      await tester.tap(find.text('Готово'));
      expect(confirmed, [DateTime(2023, 2, 28)]);
    });

    testWidgets('a year past a bound clamps the selected day to it', (
      tester,
    ) async {
      final confirmed = <DateTime>[];
      await pumpPickerApp(
        tester,
        child: _picker(
          onConfirm: confirmed.add,
          initialDate: DateTime(2026, 10, 20),
          firstDate: DateTime(2022, 11, 5),
          lastDate: DateTime(2030, 12, 31),
        ),
      );
      await tester.tap(find.text('October 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2022'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Готово'));
      expect(confirmed, [DateTime(2022, 11, 5)]);
    });

    testWidgets('initialDisplayDate opens its month with nothing selected', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        child: _picker(
          initialDisplayDate: DateTime(2008, 12),
          firstDate: DateTime(1900),
        ),
      );
      expect(find.text('December 2008'), findsOneWidget);
      expect(buttonLabelled(tester, 'Готово').onPressed, isNull);
    });

    testWidgets('the years scroll to far years and keep the keyboard focus '
        'in view', (tester) async {
      await pumpPickerApp(
        tester,
        child: _picker(
          initialDate: DateTime(2026, 10, 14),
          firstDate: DateTime(1900),
          lastDate: DateTime(2030, 12, 31),
        ),
      );
      await tester.tap(find.text('October 2026'));
      await tester.pumpAndSettle();
      expect(find.text('1950'), findsNothing);
      await tester.drag(find.text('2026'), const Offset(0, 4000));
      await tester.pumpAndSettle();
      expect(find.text('1900'), findsOneWidget);
      // The ring follows the keys and the grid scrolls to it.
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(find.text('1900'), findsNothing);
    });

    testWidgets('keyboard: arrows move the year, Enter opens its month', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        child: _picker(
          initialDate: DateTime(2026, 10, 14),
          firstDate: DateTime(2000),
          lastDate: DateTime(2030, 12, 31),
        ),
      );
      await tester.tap(find.text('October 2026'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      // 2026 - 1 - 3 = 2022.
      expect(find.text('October 2022'), findsOneWidget);
    });

    testWidgets('a year at the bound keeps the month inside the bounds', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        child: _picker(
          firstDate: DateTime(2026, 3, 10),
          lastDate: DateTime(2030, 12, 31),
        ),
      );
      await tester.tap(find.text('October 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2026'));
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
    });

    testWidgets('keyboard: arrows, Page Down, Home / End, Enter', (
      tester,
    ) async {
      final confirmed = <DateTime>[];
      await pumpPickerApp(
        tester,
        child: _picker(
          onConfirm: confirmed.add,
          initialDate: DateTime(2026, 10, 14),
        ),
      );
      // The grid has focus when the picker opens.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(focusedDay(tester), '15');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(focusedDay(tester), '22');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(focusedDay(tester), '14');
      // en weeks start on Sunday: 14 October is a Wednesday.
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(focusedDay(tester), '11');
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(focusedDay(tester), '17');
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      expect(find.text('November 2026'), findsOneWidget);
      expect(focusedDay(tester), '17');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(dayWidget(tester, 17).selected, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pump();
      expect(find.text('October 2026'), findsOneWidget);
      await tester.tap(find.text('Готово'));
      expect(confirmed, [DateTime(2026, 11, 17)]);
    });

    testWidgets('keyboard skips disabled days and moves months at the edge', (
      tester,
    ) async {
      await pumpPickerApp(
        tester,
        child: _picker(
          initialDate: DateTime(2026, 10, 30),
          predicate: (day) => day.day != 31,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(find.text('November 2026'), findsOneWidget);
      expect(focusedDay(tester), '1');
    });

    testWidgets('RTL mirrors the horizontal arrows', (tester) async {
      await pumpPickerApp(
        tester,
        textDirection: TextDirection.rtl,
        child: _picker(initialDate: DateTime(2026, 10, 14)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(focusedDay(tester), '15');
    });
  });

  group('DsDatePicker layout', () {
    testWidgets('Figma values: grid rows 44, confirm full width', (
      tester,
    ) async {
      await pumpPickerApp(tester, width: 392, child: _picker());
      expect(tester.getSize(dayCell(15)).height, 44);
      expect(tester.getSize(dayCell(15)).width, closeTo(360 / 7, 0.01));
      expect(
        tester.getSize(find.widgetWithText(DsButton, 'Готово')).width,
        360,
      );
    });

    for (final width in [320.0, 1440.0]) {
      testWidgets('no overflow at $width wide with text scale 2', (
        tester,
      ) async {
        await pumpPickerApp(
          tester,
          width: width,
          textScale: 2,
          child: _picker(initialDate: DateTime(2026, 10, 14)),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
