import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/inputs/input_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The selection fields of `Base / Common / Inputs` (story 7): SelectField,
/// Combobox and MultiSelect, one use case per Figma `Input Mode` ×
/// `Value` (Empty / Filled; `Default` looks like Filled), and the masked
/// DateField, DateRangeField and TimeField, one per `Value`. Availability,
/// validation, required and helper are knobs; every use case holds its
/// value, so the overlays can be tried.
abstract final class SelectionFieldUseCases {
  static const List<String> families = [
    'SelectField',
    'Combobox',
    'MultiSelect',
    'DateField',
    'DateRangeField',
    'TimeField',
  ];

  /// Use-case names: Figma `Input Mode` and whether a value is set.
  static const Map<String, (DsFieldInputMode, bool)> variants = {
    'Picker Empty': (DsFieldInputMode.picker, false),
    'Picker Filled': (DsFieldInputMode.picker, true),
    'Editable Empty': (DsFieldInputMode.editable, false),
    'Editable Filled': (DsFieldInputMode.editable, true),
  };

  /// Use-case names of the date and time fields: whether a value is set.
  static const Map<String, bool> maskedVariants = {
    'Empty': false,
    'Filled': true,
  };

  // Catalogue sample texts (Figma samples), not app text.
  static const String categoryLabel = 'Категория';
  static const String interestsLabel = 'Интересы';
  static const String dateLabel = 'Дата';
  static const String periodLabel = 'Период';
  static const String timeLabel = 'Время начала';
  static const String notSelected = 'Не выбрано';
  static const String findCategory = 'Найти категорию';
  static const String search = 'Поиск';
  static const String loading = 'Ищем категории…';
  static const String empty = 'Ничего не найдено';
  static const String failure = 'Не удалось загрузить. Попробуйте ещё раз.';
  static const String add = 'Добавить';
  static const String done = 'Готово';
  static const String apply = 'Применить';
  static const String cancel = 'Отмена';
  static const String timezone = 'Алматы (UTC+5)';

  static const String hiking = 'Походы';
  static const String boardGames = 'Настольные игры';
  static const String running = 'Бег';
  static const String cinema = 'Кино';
  static const String languageExchange = 'Языковой обмен';
  static const String photoWalks = 'Фотопрогулки';

  static const List<DsSelectOption<String>> options = [
    DsSelectOption(value: 'hike', label: hiking),
    DsSelectOption(value: 'board', label: boardGames),
    DsSelectOption(value: 'run', label: running),
    DsSelectOption(value: 'cinema', label: cinema),
    DsSelectOption(value: 'lang', label: languageExchange),
    DsSelectOption(value: 'photo', label: photoWalks),
  ];

  static final DateTime first = DateTime(2026);
  static final DateTime last = DateTime(2027, 12, 31);
  static final DateTime day = DateTime(2026, 11, 7);
  static final DateTimeRange period = DateTimeRange(
    start: DateTime(2026, 11, 12),
    end: DateTime(2026, 11, 18),
  );

  static List<WidgetbookComponent> components() => [
    _component('SelectField', _SelectUseCase.new),
    _component('Combobox', _ComboboxUseCase.new),
    _component('MultiSelect', _MultiSelectUseCase.new),
    _masked('DateField', _DateUseCase.new),
    _masked('DateRangeField', _RangeUseCase.new),
    _masked('TimeField', _TimeUseCase.new),
  ];

  static WidgetbookComponent _masked(
    String name,
    Widget Function(bool filled) builder,
  ) => WidgetbookComponent(
    name: name,
    useCases: [
      for (final MapEntry(key: variant, value: filled)
          in maskedVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: builder(filled),
          ),
        ),
    ],
  );

  static WidgetbookComponent _component(
    String name,
    SelectionFieldUseCaseBuilder builder,
  ) => WidgetbookComponent(
    name: name,
    useCases: [
      for (final MapEntry(key: variant, value: (mode, filled))
          in variants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: builder(mode, filled),
          ),
        ),
    ],
  );

  static String? helper(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      InputKnobs.flag(context, 'Show helper') ? InputKnobs.helper : null;
}

/// Builds the use case of a selection field for its Figma variant.
typedef SelectionFieldUseCaseBuilder = Widget Function(
  DsFieldInputMode mode,
  bool filled,
);

class _SelectUseCase extends StatelessWidget {
  const _SelectUseCase(this.mode, this.filled);

  final DsFieldInputMode mode;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final validation = InputKnobs.validation(context);
    return SelectionValueHost<String?>(
      initialValue: filled ? 'hike' : null,
      builder: (context, value, onChanged) => DsSelectField<String>(
        label: InputKnobs.label(context, SelectionFieldUseCases.categoryLabel),
        options: SelectionFieldUseCases.options,
        value: value,
        onChanged: onChanged,
        inputMode: mode,
        placeholder: SelectionFieldUseCases.notSelected,
        emptyText: SelectionFieldUseCases.empty,
        helperText: SelectionFieldUseCases.helper(context),
        errorText: InputKnobs.errorOf(validation),
        successText: InputKnobs.successOf(validation),
        required: InputKnobs.required(context),
        availability: InputKnobs.availability(context),
      ),
    );
  }
}

class _ComboboxUseCase extends StatelessWidget {
  const _ComboboxUseCase(this.mode, this.filled);

  final DsFieldInputMode mode;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final validation = InputKnobs.validation(context);
    final status = context.knobs.object.segmented(
      // Widgetbook knob name. hardcoded-ui-text: allow
      label: 'Results',
      options: DsComboboxStatus.values,
      labelBuilder: (value) => value.name,
    );
    // The catalogue plays the caller: it holds the query and filters.
    return SelectionValueHost<String>(
      initialValue: '',
      builder: (context, query, onQuery) => SelectionValueHost<String?>(
        initialValue: filled ? 'hike' : null,
        builder: (context, value, onChanged) => DsCombobox<String>(
          label: InputKnobs.label(
            context,
            SelectionFieldUseCases.categoryLabel,
          ),
          options: [
            for (final option in SelectionFieldUseCases.options)
              if (option.label.toLowerCase().contains(
                query.trim().toLowerCase(),
              ))
                option,
          ],
          valueLabel: [
            for (final option in SelectionFieldUseCases.options)
              if (option.value == value) option.label,
          ].firstOrNull,
          value: value,
          onChanged: onChanged,
          onQueryChanged: onQuery,
          inputMode: mode,
          status: status,
          placeholder: mode == DsFieldInputMode.editable
              ? SelectionFieldUseCases.findCategory
              : SelectionFieldUseCases.notSelected,
          searchPlaceholder: SelectionFieldUseCases.search,
          loadingText: SelectionFieldUseCases.loading,
          emptyText: SelectionFieldUseCases.empty,
          failureText: SelectionFieldUseCases.failure,
          helperText: SelectionFieldUseCases.helper(context),
          errorText: InputKnobs.errorOf(validation),
          required: InputKnobs.required(context),
          availability: InputKnobs.availability(context),
        ),
      ),
    );
  }
}

class _MultiSelectUseCase extends StatelessWidget {
  const _MultiSelectUseCase(this.mode, this.filled);

  final DsFieldInputMode mode;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final validation = InputKnobs.validation(context);
    return SelectionValueHost<List<String>>(
      initialValue: filled ? const ['hike', 'board'] : const [],
      builder: (context, value, onChanged) => DsMultiSelect<String>(
        label: InputKnobs.label(context, SelectionFieldUseCases.interestsLabel),
        options: SelectionFieldUseCases.options,
        values: value,
        onChanged: onChanged,
        inputMode: mode,
        addLabel: SelectionFieldUseCases.add,
        doneLabel: SelectionFieldUseCases.done,
        placeholder: SelectionFieldUseCases.notSelected,
        searchPlaceholder: SelectionFieldUseCases.search,
        emptyText: SelectionFieldUseCases.empty,
        helperText: SelectionFieldUseCases.helper(context),
        errorText: InputKnobs.errorOf(validation),
        required: InputKnobs.required(context),
        availability: InputKnobs.availability(context),
      ),
    );
  }
}

class _DateUseCase extends StatelessWidget {
  const _DateUseCase(this.filled);

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final validation = InputKnobs.validation(context);
    // Widgetbook knob name. hardcoded-ui-text: allow
    final withYear = !InputKnobs.flag(context, 'Without year');
    // Widgetbook knob name. hardcoded-ui-text: allow
    final opensLater = InputKnobs.flag(context, 'Empty opens on March 2027');
    return SelectionValueHost<DateTime?>(
      initialValue: filled ? SelectionFieldUseCases.day : null,
      builder: (context, value, onChanged) => DsDateField(
        label: InputKnobs.label(context, SelectionFieldUseCases.dateLabel),
        value: value,
        onChanged: onChanged,
        withYear: withYear,
        // Typed as ДД.ММ the field has no year of its own: the sample keeps
        // the year of the value it shows.
        onDayMonthChanged: withYear
            ? null
            : (typed) => onChanged(
                typed == null
                    ? null
                    : DateTime(
                        (value ?? SelectionFieldUseCases.day).year,
                        typed.month,
                        typed.day,
                      ),
              ),
        firstDate: SelectionFieldUseCases.first,
        lastDate: SelectionFieldUseCases.last,
        pickerInitialDisplayDate: opensLater ? DateTime(2027, 3) : null,
        confirmLabel: SelectionFieldUseCases.done,
        helperText: SelectionFieldUseCases.helper(context),
        errorText: InputKnobs.errorOf(validation),
        successText: InputKnobs.successOf(validation),
        required: InputKnobs.required(context),
        availability: InputKnobs.availability(context),
      ),
    );
  }
}

class _RangeUseCase extends StatelessWidget {
  const _RangeUseCase(this.filled);

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final validation = InputKnobs.validation(context);
    return SelectionValueHost<DateTimeRange?>(
      initialValue: filled ? SelectionFieldUseCases.period : null,
      builder: (context, value, onChanged) => DsDateRangeField(
        label: InputKnobs.label(context, SelectionFieldUseCases.periodLabel),
        value: value,
        onChanged: onChanged,
        firstDate: SelectionFieldUseCases.first,
        lastDate: SelectionFieldUseCases.last,
        applyLabel: SelectionFieldUseCases.apply,
        cancelLabel: SelectionFieldUseCases.cancel,
        helperText: SelectionFieldUseCases.helper(context),
        errorText: InputKnobs.errorOf(validation),
        successText: InputKnobs.successOf(validation),
        required: InputKnobs.required(context),
        availability: InputKnobs.availability(context),
      ),
    );
  }
}

class _TimeUseCase extends StatelessWidget {
  const _TimeUseCase(this.filled);

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final validation = InputKnobs.validation(context);
    return SelectionValueHost<TimeOfDay?>(
      initialValue: filled ? const TimeOfDay(hour: 8, minute: 0) : null,
      builder: (context, value, onChanged) => DsTimeField(
        label: InputKnobs.label(context, SelectionFieldUseCases.timeLabel),
        value: value,
        onChanged: onChanged,
        confirmLabel: SelectionFieldUseCases.done,
        minuteStep: 5,
        quickTimes: const [
          TimeOfDay(hour: 10, minute: 0),
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 19, minute: 30),
        ],
        timezoneLabel: SelectionFieldUseCases.timezone,
        helperText: SelectionFieldUseCases.helper(context),
        errorText: InputKnobs.errorOf(validation),
        successText: InputKnobs.successOf(validation),
        required: InputKnobs.required(context),
        availability: InputKnobs.availability(context),
      ),
    );
  }
}
