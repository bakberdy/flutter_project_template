import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Pickers`: the date, date range and time pickers, each
/// panel inline and in a bottom sheet. Sample texts are catalogue content,
/// not app text.
abstract final class PickersFolder {
  static const String name = 'Pickers';

  static const List<String> families = [
    'DatePicker',
    'DateRangePicker',
    'TimePicker',
  ];

  static const String open = 'Open';

  static const String dateTitle = 'Choose a date';

  static const String rangeTitle = 'Choose a period';

  static const String timeTitle = 'Choose a time';

  static const String done = 'Done';

  static const String apply = 'Apply';

  static const String cancel = 'Cancel';

  static const String timezone = 'Local time';

  /// The sample month: today is 30 October 2026.
  static final DateTime today = DateTime(2026, 10, 30);

  static final DateTime firstDate = DateTime(2026);

  static final DateTime lastDate = DateTime(2027, 12, 31);

  static const List<TimeOfDay> quickTimes = [
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 18, minute: 30),
    TimeOfDay(hour: 20, minute: 0),
  ];

  /// The `Style` knob of the sheet use cases: the design system picker the
  /// catalogue shows first, or the platform one (the default of the API).
  static DsPickerStyle pickerStyle(BuildContext context) =>
      context.knobs.object.dropdown<DsPickerStyle>(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Style',
        options: DsPickerStyle.values,
        initialOption: DsPickerStyle.designSystem,
        labelBuilder: (style) => style.name,
      );

  /// Weekends are disabled in the `Disabled Days` date picker.
  static bool weekday(DateTime day) =>
      day.weekday != DateTime.saturday && day.weekday != DateTime.sunday;

  static List<WidgetbookComponent> components() => [
    _datePicker(),
    _dateRangePicker(),
    _timePicker(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _datePicker() => WidgetbookComponent(
    name: 'DatePicker',
    useCases: [
      WidgetbookUseCase(
        name: 'DatePicker',
        builder: (context) => ActionStage(
          width: DsSize.datePickerWidth,
          child: DsDatePicker(
            title: dateTitle,
            confirmLabel: done,
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: today,
            initialDate: DateTime(2026, 10, 31),
            onConfirm: (_) {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Disabled Days',
        builder: (context) => ActionStage(
          width: DsSize.datePickerWidth,
          child: DsDatePicker(
            title: dateTitle,
            confirmLabel: done,
            firstDate: DateTime(2026, 10, 5),
            lastDate: DateTime(2026, 10, 28),
            currentDate: today,
            selectableDayPredicate: weekday,
            onConfirm: (_) {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'In a sheet',
        builder: (context) {
          final style = pickerStyle(context);
          return OverlayLauncher(
            label: open,
            onOpen: (anchor) => DsDatePicker.show(
              anchor,
              title: dateTitle,
              confirmLabel: done,
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: today,
              style: style,
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _dateRangePicker() => WidgetbookComponent(
    name: 'DateRangePicker',
    useCases: [
      WidgetbookUseCase(
        name: 'DateRangePicker',
        builder: (context) => ActionStage(
          width: DsSize.datePickerWidth,
          child: DsDateRangePicker(
            title: rangeTitle,
            applyLabel: apply,
            cancelLabel: cancel,
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: today,
            initialRange: DateTimeRange(
              start: DateTime(2026, 11, 12),
              end: DateTime(2026, 11, 18),
            ),
            onApply: (_) {},
            onCancel: () {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'In a sheet',
        builder: (context) {
          final style = pickerStyle(context);
          return OverlayLauncher(
            label: open,
            onOpen: (anchor) => DsDateRangePicker.show(
              anchor,
              title: rangeTitle,
              applyLabel: apply,
              cancelLabel: cancel,
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: today,
              style: style,
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _timePicker() => WidgetbookComponent(
    name: 'TimePicker',
    useCases: [
      WidgetbookUseCase(
        name: 'TimePicker',
        builder: (context) => ActionStage(
          width: DsSize.timePickerWidth,
          child: DsTimePicker(
            title: timeTitle,
            confirmLabel: done,
            initialTime: const TimeOfDay(hour: 18, minute: 30),
            quickTimes: quickTimes,
            timezoneLabel: timezone,
            onConfirm: (_) {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'No Quick Times',
        builder: (context) => ActionStage(
          width: DsSize.timePickerWidth,
          child: DsTimePicker(
            title: timeTitle,
            confirmLabel: done,
            initialTime: const TimeOfDay(hour: 18, minute: 30),
            onConfirm: (_) {},
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'In a sheet',
        builder: (context) {
          final style = pickerStyle(context);
          return OverlayLauncher(
            label: open,
            onOpen: (anchor) => DsTimePicker.show(
              anchor,
              title: timeTitle,
              confirmLabel: done,
              minuteStep: 5,
              quickTimes: quickTimes,
              timezoneLabel: timezone,
              style: style,
            ),
          );
        },
      ),
    ],
  );
}
