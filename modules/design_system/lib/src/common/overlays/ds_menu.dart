import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/containers/ds_divider.dart';
import 'package:design_system/src/common/lists/ds_settings_row.dart';
import 'package:design_system/src/common/overlays/ds_menu_item.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/mobile/overlays/ds_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A list of commands or of choices for a bottom sheet. It has no surface of
/// its own: [DsMenu.show] places it in a [DsBottomSheet].
///
/// Rows are `DsSettingsRow`s. Arrow keys of a hardware keyboard move between
/// rows. Destructive rows are in `Error`; no confirmation is added.
class DsMenu extends StatelessWidget {
  const DsMenu({
    required this.items,
    this.selection = false,
    this.title,
    super.key,
  }) : assert(items.length > 0, 'A menu needs items');

  final List<DsMenuItem> items;

  /// Rows are choices and the selected one is checked.
  final bool selection;

  /// Heading above the rows; null shows none.
  final String? title;

  /// Opens a menu of [items] in a bottom sheet under [title];
  /// [useRootNavigator] lifts it above a nested navigator). Choosing a row
  /// closes the menu, then runs the row's callback. Completes when the menu is
  /// closed.
  static Future<void> show(
    BuildContext anchorContext, {
    required List<DsMenuItem> items,
    String? title,
    bool selection = false,
    bool useRootNavigator = false,
  }) async {
    VoidCallback? chosen;
    List<DsMenuItem> closing(BuildContext context) => [
      for (final item in items)
        DsMenuItem(
          label: item.label,
          icon: item.icon,
          description: item.description,
          selected: item.selected,
          enabled: item.enabled,
          destructive: item.destructive,
          separated: item.separated,
          onSelected: () {
            chosen = item.onSelected;
            DsOverlayRoute.close<void>(context);
          },
        ),
    ];

    await DsBottomSheet.show<void>(
      anchorContext,
      useRootNavigator: useRootNavigator,
      builder: (context) => DsBottomSheet<void>(
        title: title,
        child: DsMenu(items: closing(context), selection: selection),
      ),
    );
    chosen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: FocusTraversalGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DsSpacing.spacing16,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: context.dsText.titleSmall?.copyWith(
                      color: context.dsColors.onSurface,
                    ),
                  ),
                ),
              ),
            for (final item in items) ...[
              if (item.separated) const DsDivider(),
              DsSettingsRow(
                title: item.label,
                description: item.description,
                leadingIcon: item.icon,
                accessory: selection
                    ? DsSettingsAccessory.check
                    : DsSettingsAccessory.none,
                selected: selection && item.selected,
                tone: item.destructive
                    ? DsActionTone.destructive
                    : DsActionTone.normal,
                enabled: item.enabled,
                onTap: item.onSelected,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
