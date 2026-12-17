import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/overlays/ds_menu.dart';
import 'package:design_system/src/common/overlays/ds_menu_item.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Rows per page` of `Desktop/Pagination`: the [label] (`body/medium` `On
/// Surface Variant`) and, gap 8, `.Desktop/Internal/PageSize` — a
/// `Shared/Button/Outlined` Small with the [pageSize] and a chevron that
/// opens a `Shared/Menu` Selection of the [pageSizes]. Label and button
/// are read together.
class DsPageSizeControl extends StatelessWidget {
  const DsPageSizeControl({
    required this.label,
    required this.pageSize,
    required this.pageSizes,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  final String label;
  final int pageSize;
  final List<int> pageSizes;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final color = context.dsColors.onSurfaceVariant;
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing8,
        children: [
          Flexible(
            child: Text(
              label,
              style: context.dsText.bodyMedium?.copyWith(
                color: enabled
                    ? color
                    : color.withValues(alpha: DsState.disabledContent),
              ),
            ),
          ),
          Builder(
            builder: (anchor) => DsButton(
              label: '$pageSize',
              type: DsButtonType.outlined,
              size: DsButtonSize.small,
              trailingIcon: DsIcons.expandMore,
              onPressed: enabled && pageSizes.isNotEmpty
                  ? () => DsMenu.show(
                      anchor,
                      selection: true,
                      items: [
                        for (final size in pageSizes)
                          DsMenuItem(
                            label: '$size',
                            selected: size == pageSize,
                            onSelected: () {
                              if (size != pageSize) onChanged(size);
                            },
                          ),
                      ],
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
