import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_styles.dart';
import 'package:design_system/src/common/actions/internal/ds_loading_content.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/IconButton`: an icon-only action with a 24 glyph, fixed
/// 48 × 48 by default; [size] small makes the visual box 40 × 40 (padding
/// 8) while the touch target stays 48 × 48.
///
/// [semanticLabel] is the accessible name and must not be empty. The
/// `Outlined` type draws the `Outline` stroke of `Shared/Button/Outlined`.
class DsIconButton extends StatelessWidget {
  const DsIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.type = DsButtonType.primary,
    this.tone = DsActionTone.normal,
    this.size = DsButtonSize.medium,
    this.loading = false,
    this.focusNode,
    super.key,
  }) : assert(semanticLabel != '', 'An icon button needs an accessible name');

  /// Figma `Icon`.
  final DsIcons icon;

  /// Localized accessible name, announced instead of the glyph.
  final String semanticLabel;

  final VoidCallback? onPressed;
  final DsButtonType type;
  final DsActionTone tone;

  /// Visual size: small 40, medium 48 (the default), large 64; the glyph
  /// stays 24.
  final DsButtonSize size;

  /// Figma `Loading`.
  final bool loading;

  /// Lets the owner move focus back to the button (for example after the
  /// menu it opened closes).
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final style = DsActionStyles.of(
      context.dsColors,
      type: type,
      tone: tone,
      enabled: enabled,
    );
    final glyph = DsIcon(icon);

    // Fixed to [size] even where the parent forces a larger size.
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: DsActionFrame(
        style: style,
        shape: DsShape.shapeFull,
        enabled: enabled,
        busy: loading,
        onTap: onPressed,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        minSize: Size.square(size.minHeight),
        padding: EdgeInsets.all(size.verticalPadding),
        child: SizedBox.square(
          dimension: DsSize.icon,
          child: loading
              ? DsLoadingContent(color: style.content, child: glyph)
              : glyph,
        ),
      ),
    );
  }
}
