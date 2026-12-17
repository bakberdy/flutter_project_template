import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Desktop / Navigation`: `Desktop/NavigationRail` and
/// `Desktop/Pagination` of page `02 — Base · Desktop`, one use case per
/// Figma variant. Sample texts are catalogue content, not app text.
abstract final class DesktopNavigationFolder {
  static const String name = 'Navigation';

  /// Families in catalogue order.
  static const List<String> families = [
    'NavigationRail',
    'Pagination',
  ];

  /// Figma `Alignment` of `Desktop/NavigationRail`.
  static const Map<String, DsNavigationRailAlignment> railVariants = {
    'Top': DsNavigationRailAlignment.top,
    'Center': DsNavigationRailAlignment.center,
  };

  static const List<String> railLabels = ['Лента', 'Планы', 'Чаты', 'Профиль'];

  static const List<(DsIcons, DsIcons)> railIcons = [
    (DsIcons.feedOutline, DsIcons.feedFilled),
    (DsIcons.plansOutline, DsIcons.plansFilled),
    (DsIcons.chatsOutline, DsIcons.chatsFilled),
    (DsIcons.profileOutline, DsIcons.profileFilled),
  ];

  static const String railFabLabel = 'Создать встречу';

  static const String railBadgeLabel = 'Есть новое';

  /// Stage widths: Figma Table Regular and Compact, and 320.
  static const List<double> widths = [1152, 720, 320];

  static const String pageSizeLabel = 'Строк на странице:';

  static const List<int> pageSizes = [4, 10, 25, 50, 100];

  static const int pageCount = 12;

  static const int recordCount = 48;

  /// Figma `Position` × `Async` of `Desktop/Pagination` (0-based page of
  /// 12).
  static const Map<String, (int, bool)> paginationVariants = {
    'First': (0, false),
    'Middle': (5, false),
    'Last': (11, false),
    'Loading': (5, true),
  };

  static List<WidgetbookComponent> components() => [
    _navigationRail(),
    _pagination(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _navigationRail() => WidgetbookComponent(
    name: 'NavigationRail',
    useCases: [
      for (final MapEntry(key: variant, value: alignment)
          in railVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final menu = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Menu',
              initialValue: true,
            );
            final fab = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show FAB',
              initialValue: true,
            );
            final fourth = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Item 4',
              initialValue: true,
            );
            return ActionStage(
              width: width(context),
              child: SizedBox(
                height: 800,
                child: SelectionValueHost<int>(
                  initialValue: 0,
                  builder: (context, value, onChanged) => DsNavigationRail(
                    destinations: [
                      for (final (i, label)
                          in railLabels.take(fourth ? 4 : 3).indexed)
                        DsNavigationDestination(
                          label: label,
                          icon: railIcons[i].$1,
                          selectedIcon: railIcons[i].$2,
                          badge: i == 2
                              ? const DsBadge.dot(
                                  size: DsBadgeSize.small,
                                  tone: DsBadgeTone.error,
                                  semanticLabel: railBadgeLabel,
                                )
                              : null,
                        ),
                    ],
                    selectedIndex: value < (fourth ? 4 : 3) ? value : 0,
                    onSelected: onChanged,
                    alignment: alignment,
                    onMenuPressed: menu ? () {} : null,
                    fabLabel: fab ? railFabLabel : null,
                    onFabPressed: fab ? () {} : null,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static double width(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Container width',
    options: widths,
    initialOption: widths.first,
    labelBuilder: (value) => value.toStringAsFixed(0),
  );

  static WidgetbookComponent _pagination() => WidgetbookComponent(
    name: 'Pagination',
    useCases: [
      for (final MapEntry(key: variant, value: (index, loading))
          in paginationVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final enabled = ActionKnobs.enabled(context);
            return ActionStage(
              width: width(context),
              child: _PaginationDemo(
                initialIndex: index,
                loading: loading,
                enabled: enabled,
              ),
            );
          },
        ),
    ],
  );

  /// Rows per page of the use cases (Figma 4 of 48 gives 12 pages).
  static const int defaultPageSize = 4;

  /// Pages of [recordCount] records at [size] rows per page.
  static int pagesFor(int size) {
    final pages = (recordCount / size).ceil();
    return pages < 1 ? 1 : pages;
  }

  /// «1–4 из 48» for page [index] of [size] rows; an index past the end
  /// shows the last records.
  static String range(int index, int size) {
    final first = (index * size + 1).clamp(1, recordCount);
    final last = ((index + 1) * size).clamp(first, recordCount);
    return '$first–$last из $recordCount';
  }
}

/// A desktop pagination use case that owns its page and page size; a new
/// size recomputes the page count and goes back to the first page.
class _PaginationDemo extends StatefulWidget {
  const _PaginationDemo({
    required this.initialIndex,
    required this.loading,
    required this.enabled,
  });

  final int initialIndex;
  final bool loading;
  final bool enabled;

  @override
  State<_PaginationDemo> createState() => _PaginationDemoState();
}

class _PaginationDemoState extends State<_PaginationDemo> {
  late int _index = widget.initialIndex;
  int _size = DesktopNavigationFolder.defaultPageSize;

  @override
  void didUpdateWidget(_PaginationDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _index = widget.initialIndex;
      _size = DesktopNavigationFolder.defaultPageSize;
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = DesktopNavigationFolder.pagesFor(_size);
    final index = _index.clamp(0, count - 1);
    return DsDesktopPagination(
      currentIndex: index,
      pageCount: count,
      onChanged: (value) => setState(() => _index = value),
      rangeLabel: DesktopNavigationFolder.range(index, _size),
      pageSizeLabel: DesktopNavigationFolder.pageSizeLabel,
      pageSize: _size,
      pageSizes: DesktopNavigationFolder.pageSizes,
      onPageSizeChanged: (size) => setState(() {
        _size = size;
        _index = 0;
      }),
      loading: widget.loading,
      enabled: widget.enabled,
    );
  }
}
