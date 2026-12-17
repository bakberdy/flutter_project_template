import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/SectionHeader`: the heading of a section of a screen, with an
/// optional description and an optional text action.
///
/// A row: [title] (`title/large`, `On Surface`) over [description]
/// (`body/small`, `On Surface Variant`) filling the row, then the action, a
/// small text button (at least 48 high) that hugs its label. Not a
/// replacement for an app bar or the title of a page. The title is announced
/// as a heading. [actionLabel] null is `Show Action=false`; an action whose
/// callback is null is drawn disabled.
class DsSectionHeader extends StatelessWidget {
  const DsSectionHeader({
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : assert(title != '', 'A section header needs a title');

  /// Figma `Title`.
  final String title;

  /// Figma `Description`.
  final String? description;

  /// Figma `Action` label, for example "All".
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final description = this.description;
    final actionLabel = this.actionLabel;
    return Row(
      spacing: DsSpacing.spacing8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpacing.spacing4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge?.copyWith(color: scheme.onSurface),
                ),
              ),
              if (description != null)
                Text(
                  description,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (actionLabel != null)
          DsButton(
            label: actionLabel,
            type: DsButtonType.text,
            size: DsButtonSize.small,
            expand: false,
            onPressed: onAction,
          ),
      ],
    );
  }
}
