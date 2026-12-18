import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Navigation`: the pagination and the ⊕ create
/// destination of the bottom navigation, one use case per variant.
abstract final class MobileNavigationFolder {
  static const String name = 'Navigation';

  /// Families in catalogue order.
  static const List<String> families = [
    'Pagination',
  ];

  /// The pagination position × async state (0-based page of 12).
  static const Map<String, (int, bool)> paginationVariants = {
    'First': (0, false),
    'Middle': (5, false),
    'Last': (11, false),
    'Loading': (5, true),
  };

  static const int pageCount = 12;

  static List<WidgetbookComponent> components() => [
    _pagination(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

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
              width: ActionKnobs.width(context),
              child: SelectionValueHost<int>(
                initialValue: index,
                builder: (context, value, onChanged) => DsPagination(
                  currentIndex: value,
                  pageCount: pageCount,
                  onChanged: onChanged,
                  loading: loading,
                  enabled: enabled,
                ),
              ),
            );
          },
        ),
    ],
  );
}
