import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/containers/ds_divider.dart';
import 'package:design_system/src/common/lists/ds_settings_row.dart';
import 'package:design_system/src/common/overlays/ds_menu_item.dart';
import 'package:design_system/src/common/overlays/ds_popover.dart';
import 'package:design_system/src/common/overlays/ds_popover_placement.dart';
import 'package:design_system/src/common/overlays/internal/ds_menu_row.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/mobile/overlays/ds_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/Menu`.
enum DsMenuType {
  /// Commands: `Shared/ListItem` rows (48 dp), padding 8, gap 4.
  actions,

  /// One choice: like [actions], the selected row in `Primary` with a
  /// check.
  selection,

  /// The mobile list of a `Mobile/BottomSheet` slot: `Shared/ListItem/
  /// Settings` rows (56 dp, leading icon), no padding; in a selection
  /// the selected row shows the check.
  sheet,
}

/// `Shared/Menu`: a list of actions or of choices. It has no surface of
/// its own — [DsMenu.show] places it in a `Shared/Popover` from 840 dp
/// window width and in a `Mobile/BottomSheet` below it.
///
/// Actions and Selection are 256–480 wide and hug the longest row; Sheet
/// fills the width. Arrow keys move between rows. Destructive rows are in
/// `Error`; no confirmation is added.
class DsMenu extends StatelessWidget {
  const DsMenu({
    required this.items,
    this.type = DsMenuType.actions,
    this.selection = false,
    this.title,
    super.key,
  }) : assert(items.length > 0, 'A menu needs items'),
       assert(
         !selection || type == DsMenuType.sheet,
         'selection applies to the Sheet type; use DsMenuType.selection',
       );

  final List<DsMenuItem> items;
  final DsMenuType type;

  /// In the Sheet type: rows are choices and the selected one is checked
  /// (the Actions / Selection types carry this in [type]).
  final bool selection;

  /// Figma `Title`; null is `Show Title=false`.
  final String? title;

  /// Opens a menu of [items] beside the widget of [anchorContext] (window
  /// width from 840 dp: a popover with an Actions or, with [selection], a
  /// Selection menu) or in a bottom sheet (narrower: a Sheet menu under
  /// [title]; [useRootNavigator] lifts it above a nested navigator).
  /// [alignEnd] lines the popover's end edge up with the anchor's instead of
  /// centring it. Choosing a row closes the menu, then runs the row's callback.
  /// Completes when the menu is closed.
  static Future<void> show(
    BuildContext anchorContext, {
    required List<DsMenuItem> items,
    String? title,
    bool selection = false,
    DsPopoverPlacement placement = DsPopoverPlacement.bottom,
    bool alignEnd = false,
    bool useRootNavigator = false,
  }) async {
    final wide =
        MediaQuery.sizeOf(anchorContext).width >= DsSize.breakpointExpanded;
    VoidCallback? chosen;
    List<DsMenuItem> closing(BuildContext context) => [
      for (final item in items)
        DsMenuItem(
          label: item.label,
          icon: item.icon,
          selectedIcon: item.selectedIcon,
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

    if (wide) {
      await DsPopover.show<void>(
        anchorContext,
        placement: placement,
        alignEnd: alignEnd,
        showArrow: false,
        padded: false,
        builder: (context) => DsMenu(
          items: closing(context),
          title: title,
          type: selection ? DsMenuType.selection : DsMenuType.actions,
        ),
      );
    } else {
      await DsBottomSheet.show<void>(
        anchorContext,
        useRootNavigator: useRootNavigator,
        builder: (context) => DsBottomSheet<void>(
          title: title,
          child: DsMenu(
            items: closing(context),
            type: DsMenuType.sheet,
            selection: selection,
          ),
        ),
      );
    }
    chosen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final sheet = type == DsMenuType.sheet;
    final rows = <Widget>[
      if (title != null)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sheet ? DsSpacing.spacing16 : DsSpacing.spacing0,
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
        if (sheet)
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
          )
        else
          DsMenuRow(
            item: item,
            selection: type == DsMenuType.selection,
            onTap: item.onSelected,
          ),
      ],
    ];

    final list = Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: FocusTraversalGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: sheet ? DsSpacing.spacing0 : DsSpacing.spacing4,
          children: rows,
        ),
      ),
    );
    if (sheet) return list;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: DsSize.menuMinWidth,
        maxWidth: DsSize.menuMaxWidth,
      ),
      child: IntrinsicWidth(
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing8),
          child: list,
        ),
      ),
    );
  }
}
