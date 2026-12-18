import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Navigation`: the pagination and the ⊕ create
/// destination of the bottom navigation, one use case per variant.
abstract final class MobileNavigationFolder {
  static const String name = 'Navigation';

  /// Families in catalogue order.
  static const List<String> families = [
    'Pagination',
    'CreateDestination',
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
    _createDestination(),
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

  static const String createLabel = 'Create an item';

  static WidgetbookComponent _createDestination() => WidgetbookComponent(
    name: 'CreateDestination',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final label = context.knobs.string(
            // Widgetbook knob name. hardcoded-ui-text: allow
            label: 'Label',
            initialValue: createLabel,
          );
          return ActionStage(
            width: ActionKnobs.width(context),
            child: SizedBox(
              width: DsSize.bottomNavigationCreateSlot,
              child: DsCreateDestination(
                // The component asserts a non-empty label.
                label: label.trim().isEmpty ? createLabel : label,
                onPressed: () {},
              ),
            ),
          );
        },
      ),
    ],
  );
}
