import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/lists/ds_grouped_row.dart';
import 'package:design_system/src/common/lists/internal/ds_list_group_scope.dart';
import 'package:design_system/src/common/lists/internal/ds_list_row_frame.dart';
import 'package:design_system/src/common/lists/internal/ds_settings_row_content.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ListAction`: an immediate action in a `DsListGroup`, not a
/// navigation destination, for example "Change photo" or "Sign out of all
/// devices".
///
/// The settings row with no accessory: an optional plain [icon] and the
/// [title] (up to two lines, then an ellipsis) in `Primary`, or in `Error`
/// for [DsActionTone.destructive]. The whole row calls [onPressed];
/// null is `Availability=Disabled`.
class DsListAction extends StatelessWidget implements DsGroupedRow {
  const DsListAction({
    required this.title,
    required this.onPressed,
    this.icon,
    this.tone = DsActionTone.normal,
    super.key,
  }) : assert(title != '', 'A list action needs a title');

  /// Figma `Title` of the nested row.
  final String title;

  /// Figma `Leading Icon` of the nested row.
  final DsIcons? icon;

  /// Figma `Tone`: Primary or Destructive.
  final DsActionTone tone;

  final VoidCallback? onPressed;

  /// The title wraps to at most this many lines.
  static const int titleMaxLines = 2;

  @override
  bool get hasLeading => icon != null;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final color = tone == DsActionTone.destructive
        ? scheme.error
        : scheme.primary;
    final onPressed = this.onPressed;
    return DsListRowFrame(
      shape: RoundedRectangleBorder(
        borderRadius: DsListGroupScope.radiusOf(context),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing16,
        vertical: DsSpacing.spacing8,
      ),
      minHeight: DsSize.listItem56,
      stateLayer: color,
      focusRing: scheme.primary,
      // A disabled action keeps its button semantics.
      onTap: onPressed ?? () {},
      enabled: onPressed != null,
      child: DsSettingsRowContent(
        title: title,
        titleColor: color,
        titleMaxLines: titleMaxLines,
        leadingIcon: icon,
        leadingColor: color,
      ),
    );
  }
}
