import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/product/common/product_filters_pickers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Mobile / Filters`: `Product/Mobile/FilterPanel` of page
/// `06 — Product · Mobile`, one use case per Figma variant. Sample texts are
/// catalogue content in the Figma copy, not app text.
abstract final class MobileFiltersFolder {
  static const String name = 'Filters';

  /// Families in catalogue order.
  static const List<String> families = [
    'MobileFilterPanel',
  ];

  /// Stage height of the panels, pickers and scanner (Figma 720 / 640).
  static const double panelHeight = 720;

  static const String filtersTitle = 'Фильтры';

  static const String filtersSubtitle = '5 групп · прокрутите список';

  static const String reset = 'Сбросить';

  /// BRQ-03 S3 step 2: the live count on Apply.
  static const String showEvents = 'Показать 12 встреч';

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static List<WidgetbookComponent> components() => [
    _mobileFilterPanel(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _mobileFilterPanel() => WidgetbookComponent(
    name: 'MobileFilterPanel',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, ProductFiltersPickers.mobileWidths),
          child: SizedBox(
            height: panelHeight,
            child: MobileFilterPanel(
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
}
