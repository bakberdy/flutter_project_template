import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Desktop / Data`: `Desktop/Table`, `Desktop/TableHeader`,
/// `Desktop/FilterRow` and `Desktop/TableRowMenu` of page `02 — Base ·
/// Desktop`, one use case per Figma variant, each in a
/// stage with a container-width knob (the Figma Regular 1152 and Compact
/// 720 frames and the narrowest phone). Sample texts are catalogue content,
/// not app text.
abstract final class DesktopDataFolder {
  static const String name = 'Data';

  static const List<String> families = [
    'Table',
    'TableHeader',
    'FilterRow',
    'TableRowMenu',
  ];

  /// Stage widths: Figma Table Regular and Compact, and 320.
  static const List<double> widths = [1152, 720, 320];

  static const String title = 'Участники';

  static const String description = 'Просмотр и управление записями';

  static const String addLabel = 'Добавить';

  static const String exportLabel = 'Экспорт';

  static const String resetLabel = 'Сбросить фильтры';

  static const String filtersLabel = 'Фильтры';

  static const String searchLabel = 'Поиск';

  static const String searchField = 'Имя или e-mail';

  static const String periodLabel = 'Период';

  static const String applyLabel = 'Применить';

  static const String cancelLabel = 'Отмена';

  static const String allValue = 'Все';

  static const String languageLabel = 'Язык';

  static const List<String> languages = ['Все', 'RU', 'KK'];

  static const String toggleLabel = 'Только новые';

  static const String openLabel = 'Открыть';

  static const String participantColumn = 'Участник';

  static const String statusColumn = 'Статус';

  static const String dateColumn = 'Дата';

  static const String cityColumn = 'Город';

  static const String actionsColumn = 'Действия';

  static const String moreLabel = 'Ещё действия';

  static const String activeStatus = 'Активен';

  static const String blockLabel = 'Заблокировать';

  static const String deleteLabel = 'Удалить';

  static const String emptyTitle = 'Пока нет участников';

  static const String emptyDescription =
      'Добавьте первого участника с помощью кнопки выше.';

  static const String errorTitle = 'Не удалось загрузить таблицу';

  static const String errorDescription =
      'Проверьте соединение и попробуйте ещё раз.';

  static const String retryLabel = 'Повторить';

  static const int pageCount = 12;

  static const int recordCount = 48;

  /// Figma `Content` × `Selection` of `Desktop/Table`: (loading, error,
  /// empty, preselected).
  static const Map<String, (bool, bool, bool, bool)> tableVariants = {
    'Data': (false, false, false, false),
    'Selected': (false, false, false, true),
    'Loading': (true, false, false, false),
    'Empty': (false, false, true, false),
    'Error': (false, true, false, false),
  };

  static const List<String> headerVariants = ['Regular', 'Compact'];

  /// Whether the row has a search.
  static const Map<String, bool> filterRowVariants = {
    'Filters': false,
    'With search': true,
  };

  /// Whether an action of the row is running.
  static const Map<String, bool> rowMenuVariants = {
    'Default': false,
    'Loading': true,
  };

  static const List<String> _names = [
    'Айдана Н.',
    'Ерлан К.',
    'Мария С.',
    'Тимур А.',
  ];

  static const List<String> _cities = ['Алматы', 'Астана', 'Шымкент'];

  /// The sample rows of the table use cases.
  static final List<DesktopSampleRow> rows = [
    for (var i = 0; i < 4; i++)
      DesktopSampleRow(
        id: 'user_00${i + 1}',
        name: _names[i],
        city: _cities[i % _cities.length],
        date: '${30 - i}.10.2026',
      ),
  ];

  static List<WidgetbookComponent> components() => [
    _table(),
    _tableHeader(),
    _filterRow(),
    _tableRowMenu(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static double width(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Container width',
    options: widths,
    initialOption: widths.first,
    labelBuilder: (value) => value.toStringAsFixed(0),
  );

  static WidgetbookComponent _table() => WidgetbookComponent(
    name: 'Table',
    useCases: [
      for (final MapEntry(key: variant, value: (loading, error, empty, some))
          in tableVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: width(context),
            child: _TableDemo(
              loading: loading,
              error: error,
              empty: empty,
              preselected: some,
              showHeader: context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Show Header',
                initialValue: true,
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _tableHeader() => WidgetbookComponent(
    name: 'TableHeader',
    useCases: [
      for (final variant in headerVariants)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: variant == 'Regular' ? widths.first : widths[1],
            child: const _SampleHeader(),
          ),
        ),
    ],
  );

  static WidgetbookComponent _filterRow() => WidgetbookComponent(
    name: 'FilterRow',
    useCases: [
      for (final MapEntry(key: variant, value: search)
          in filterRowVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: width(context),
            child: DsFilterRow(
              search: search
                  ? const DsSearchBar(placeholder: searchField)
                  : null,
              filters: const [
                _SamplePeriod(),
                _SampleSelect(label: statusColumn),
                _SampleSelect(label: cityColumn),
                _SampleLanguage(),
              ],
              toggles: [
                DsCheckbox(
                  label: toggleLabel,
                  selection: DsCheckboxSelection.unchecked,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _tableRowMenu() => WidgetbookComponent(
    name: 'TableRowMenu',
    useCases: [
      for (final MapEntry(key: variant, value: loading)
          in rowMenuVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: widths.last,
            child: DsTableRowMenu(
              semanticLabel: moreLabel,
              loading: loading,
              items: sampleActions(),
            ),
          ),
        ),
    ],
  );

  static List<DsMenuItem> sampleActions() => [
    DsMenuItem(label: openLabel, onSelected: () {}),
    DsMenuItem(label: blockLabel, onSelected: () {}),
    DsMenuItem(
      label: deleteLabel,
      destructive: true,
      separated: true,
      onSelected: () {},
    ),
  ];

  /// Rows per page of the use cases (Figma 4 of 48 gives 12 pages).
  static const int defaultPageSize = 4;

  /// «1–4 из 48» for page [index] of [size] rows; an index past the end
  /// shows the last records.
  static String range(int index, int size) {
    final first = (index * size + 1).clamp(1, recordCount);
    final last = ((index + 1) * size).clamp(first, recordCount);
    return '$first–$last из $recordCount';
  }

  /// The bulk-bar label «Выбрано: 2».
  static String selectedLabel(int count) => '$selectedPrefix$count';

  static const String selectedPrefix = 'Выбрано: ';
}

/// One sample row of the table use cases.
@immutable
class DesktopSampleRow {
  const DesktopSampleRow({
    required this.id,
    required this.name,
    required this.city,
    required this.date,
  });

  final String id;
  final String name;
  final String city;
  final String date;
}

/// The Figma table header: title, count, description, Add, search, the
/// date range and the filters button.
class _SampleHeader extends StatelessWidget {
  const _SampleHeader();

  @override
  Widget build(BuildContext context) => DsTableHeader(
    title: DesktopDataFolder.title,
    description: DesktopDataFolder.description,
    recordCount: DesktopDataFolder.recordCount,
    actions: [
      DsButton(
        label: DesktopDataFolder.exportLabel,
        type: DsButtonType.outlined,
        onPressed: () {},
      ),
      DsButton(
        label: DesktopDataFolder.addLabel,
        leadingIcon: DsIcons.add,
        onPressed: () {},
      ),
    ],
    searchLabel: DesktopDataFolder.searchLabel,
    search: const DsSearchBar(placeholder: DesktopDataFolder.searchField),
    filters: const [_SamplePeriod()],
    filtersAction: DsButton(
      label: DesktopDataFolder.filtersLabel,
      type: DsButtonType.outlined,
      leadingIcon: DsIcons.filter,
      onPressed: () {},
    ),
  );
}

/// A period filter of the sample rows.
class _SamplePeriod extends StatelessWidget {
  const _SamplePeriod();

  @override
  Widget build(BuildContext context) => DsDateRangeField(
    label: DesktopDataFolder.periodLabel,
    applyLabel: DesktopDataFolder.applyLabel,
    cancelLabel: DesktopDataFolder.cancelLabel,
    firstDate: DateTime(2026),
    lastDate: DateTime(2026, 12, 31),
    value: DateTimeRange(
      start: DateTime(2026, 11, 14),
      end: DateTime(2026, 12, 11),
    ),
    onChanged: (_) {},
  );
}

/// A select filter with nothing chosen.
class _SampleSelect extends StatelessWidget {
  const _SampleSelect({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DsSelectField<int>(
    label: label,
    value: 0,
    options: const [
      DsSelectOption(value: 0, label: DesktopDataFolder.allValue),
      DsSelectOption(value: 1, label: DesktopDataFolder.activeStatus),
    ],
    onChanged: (_) {},
  );
}

/// A segmented filter under the label of the row.
class _SampleLanguage extends StatelessWidget {
  const _SampleLanguage();

  @override
  Widget build(BuildContext context) => DsFilterField(
    label: DesktopDataFolder.languageLabel,
    child: DsSegmentedControl(
      semanticLabel: DesktopDataFolder.languageLabel,
      segments: [
        for (final language in DesktopDataFolder.languages)
          DsSegment(label: language),
      ],
      selectedIndex: 0,
      onChanged: (_) {},
    ),
  );
}

/// A table use case that owns its selection, sort order and page.
class _TableDemo extends StatefulWidget {
  const _TableDemo({
    required this.loading,
    required this.error,
    required this.empty,
    required this.preselected,
    required this.showHeader,
  });

  final bool loading;
  final bool error;
  final bool empty;
  final bool preselected;
  final bool showHeader;

  @override
  State<_TableDemo> createState() => _TableDemoState();
}

class _TableDemoState extends State<_TableDemo> {
  late Set<DesktopSampleRow> _selected = _initialSelection();
  bool _ascending = true;
  int _page = 0;

  Set<DesktopSampleRow> _initialSelection() =>
      widget.preselected ? {DesktopDataFolder.rows.first} : {};

  @override
  void didUpdateWidget(_TableDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preselected != widget.preselected) {
      _selected = _initialSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.empty
        ? const <DesktopSampleRow>[]
        : (DesktopDataFolder.rows.toList()..sort(
            (a, b) => _ascending
                ? a.name.compareTo(b.name)
                : b.name.compareTo(a.name),
          ));
    return DsTable<DesktopSampleRow>(
      header: widget.showHeader ? const _SampleHeader() : null,
      rows: rows,
      loading: widget.loading,
      empty: const DsTableMessage(
        title: DesktopDataFolder.emptyTitle,
        description: DesktopDataFolder.emptyDescription,
      ),
      error: widget.error
          ? DsTableMessage(
              title: DesktopDataFolder.errorTitle,
              description: DesktopDataFolder.errorDescription,
              actionLabel: DesktopDataFolder.retryLabel,
              onAction: () {},
            )
          : null,
      selected: _selected,
      onSelectionChanged: (value) => setState(() => _selected = value),
      bulkLabel: DesktopDataFolder.selectedLabel(_selected.length),
      bulkActions: [
        DsButton(
          label: DesktopDataFolder.blockLabel,
          type: DsButtonType.outlined,
          size: DsButtonSize.small,
          expand: false,
          onPressed: () {},
        ),
        DsButton(
          label: DesktopDataFolder.deleteLabel,
          type: DsButtonType.outlined,
          size: DsButtonSize.small,
          tone: DsActionTone.destructive,
          leadingIcon: DsIcons.trash,
          expand: false,
          onPressed: () {},
        ),
      ],
      onRowTap: (_) {},
      sortColumnIndex: 0,
      sortAscending: _ascending,
      columns: [
        DsTableColumn(
          label: DesktopDataFolder.participantColumn,
          width: 320,
          onSort: () => setState(() => _ascending = !_ascending),
          cellBuilder: (context, row) =>
              DsTableCell.user(row.name, secondary: row.id),
        ),
        DsTableColumn(
          label: DesktopDataFolder.statusColumn,
          width: 160,
          cellBuilder: (context, row) => const DsTableCell.status(
            DsStatusLabel(
              label: DesktopDataFolder.activeStatus,
              tone: DsStatusTone.success,
            ),
          ),
        ),
        DsTableColumn(
          label: DesktopDataFolder.dateColumn,
          cellBuilder: (context, row) => DsTableCell.date(row.date),
        ),
        DsTableColumn(
          label: DesktopDataFolder.cityColumn,
          width: 256,
          flex: 1,
          cellBuilder: (context, row) => DsTableCell.text(row.city),
        ),
        DsTableColumn(
          label: DesktopDataFolder.actionsColumn,
          width: 128,
          cellBuilder: (context, row) => DsTableCell.actions([
            DsTableRowMenu(
              semanticLabel: DesktopDataFolder.moreLabel,
              items: DesktopDataFolder.sampleActions(),
            ),
          ]),
        ),
      ],
      pagination: DsDesktopPagination(
        currentIndex: _page,
        pageCount: DesktopDataFolder.pageCount,
        onChanged: (value) => setState(() => _page = value),
        rangeLabel: DesktopDataFolder.range(
          _page,
          DesktopDataFolder.defaultPageSize,
        ),
        loading: widget.loading,
      ),
    );
  }
}
