import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/product/common/product_filters_pickers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Desktop / Filters`: `Product/Desktop/FilterPanel` and
/// `Product/Desktop/Admin/UserFilterContent` of page
/// `05 — Product · Desktop`, one use case per Figma variant. Sample texts
/// are catalogue content in the Figma copy, not app text.
abstract final class DesktopFiltersFolder {
  static const String name = 'Filters';

  /// Families in catalogue order.
  static const List<String> families = [
    'DesktopFilterPanel',
    'UserFilterContent',
  ];

  /// Desktop filter panel: Figma 520 and a narrow 400.
  static const List<double> panelWidths = [520, 400];

  /// Stage height of the panels, pickers and scanner (Figma 720 / 640).
  static const double panelHeight = 720;

  static const String filtersTitle = 'Фильтры';

  static const String filtersSubtitle = '5 групп · прокрутите список';

  static const String reset = 'Сбросить';

  /// BRQ-03 S3 step 2: the live count on Apply.
  static const String showEvents = 'Показать 12 встреч';

  static const String apply = 'Применить';

  static const String statusTitle = 'Статус участника';

  /// Figma `Status` of `Product/Desktop/FilterPanel` → option.
  static const Map<String, FilterOption> statuses = {
    // hardcoded-ui-text: allow
    'All': FilterOption(id: 'all', label: 'Все статусы'),
    // hardcoded-ui-text: allow
    'Active': FilterOption(id: 'active', label: 'Активные'),
    // hardcoded-ui-text: allow
    'Blocked': FilterOption(id: 'blocked', label: 'Заблокированные'),
  };

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static List<WidgetbookComponent> components() => [
    _desktopFilterPanel(),
    _userFilterContent(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _desktopFilterPanel() => WidgetbookComponent(
    name: 'DesktopFilterPanel',
    useCases: [
      for (final MapEntry(key: name, value: status) in statuses.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: _width(context, panelWidths),
            child: SizedBox(
              height: panelHeight,
              child: DesktopFilterPanel(
                title: filtersTitle,
                content: _StatusFilterHost(
                  key: ValueKey(name),
                  initial: status.id,
                ),
                resetLabel: reset,
                onReset: () {},
                applyLabel: apply,
                onApply: () {},
                onClose: () {},
              ),
            ),
          ),
        ),
      WidgetbookUseCase(
        name: 'Event filters',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: SizedBox(
            height: panelHeight,
            child: DesktopFilterPanel(
              title: filtersTitle,
              subtitle: filtersSubtitle,
              content: const EventFilterHost(),
              resetLabel: reset,
              onReset: () {},
              applyLabel: showEvents,
              onApply: () {},
              onClose: () {},
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _userFilterContent() => WidgetbookComponent(
    name: 'UserFilterContent',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: const _StatusFilterHost(initial: 'all'),
        ),
      ),
    ],
  );
}

/// Holds the admin status so taps change it, starting from [initial].
class _StatusFilterHost extends StatefulWidget {
  const _StatusFilterHost({required this.initial, super.key});

  final String initial;

  @override
  State<_StatusFilterHost> createState() => _StatusFilterHostState();
}

class _StatusFilterHostState extends State<_StatusFilterHost> {
  late String _status = widget.initial;

  @override
  Widget build(BuildContext context) => AdminUserFilterContent(
    statusTitle: DesktopFiltersFolder.statusTitle,
    statusOptions: DesktopFiltersFolder.statuses.values.toList(),
    selectedStatusId: _status,
    onStatusChanged: (id) => setState(() => _status = id),
  );
}
