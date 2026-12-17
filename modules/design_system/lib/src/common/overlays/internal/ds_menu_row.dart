import 'package:design_system/src/common/lists/ds_list_item.dart';
import 'package:design_system/src/common/lists/internal/ds_list_row_frame.dart';
import 'package:design_system/src/common/overlays/ds_menu_item.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A row of the Actions and Selection menus: `Shared/ListItem`, with the
/// `Check` on the selected row of a Selection menu. A destructive row
/// draws its icon and label in `Error` on the same 48 dp frame.
class DsMenuRow extends StatelessWidget {
  const DsMenuRow({
    required this.item,
    required this.selection,
    required this.onTap,
    super.key,
  });

  final DsMenuItem item;
  final bool selection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onTap = item.enabled ? this.onTap : null;
    if (!item.destructive) {
      return DsListItem(
        label: item.label,
        icon: item.icon,
        selectedIcon: item.selectedIcon,
        description: item.description,
        selected: selection && item.selected,
        trailingIcon: selection && item.selected ? DsIcons.check : null,
        enabled: item.enabled,
        onTap: onTap,
      );
    }

    final scheme = context.dsColors;
    final description = item.description;
    final icon = item.icon;
    return DsListRowFrame(
      shape: DsShape.shapeMedium,
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing12,
        vertical: DsSpacing.spacing8,
      ),
      minHeight: DsSize.listItemCompact,
      stateLayer: scheme.error,
      focusRing: scheme.primary,
      onTap: onTap,
      enabled: item.enabled,
      child: Row(
        spacing: DsSpacing.spacing12,
        children: [
          if (icon != null) DsIcon(icon, color: scheme.error),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing4,
              children: [
                Text(
                  item.label,
                  style: context.dsText.labelLarge?.copyWith(
                    color: scheme.error,
                  ),
                ),
                if (description != null)
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.dsText.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
