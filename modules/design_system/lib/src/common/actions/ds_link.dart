import 'package:design_system/src/common/actions/ds_link_text.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Shared/Link`: the body style of the text the
/// link sits in.
enum DsLinkSize {
  /// In `body/medium` text.
  medium,

  /// In `body/large` text.
  large,
}

/// `Shared/Link`: a text link in `Primary`, underlined while hovered or
/// pressed.
///
/// Hugs its label with 2 · 4 padding and wraps by words when the label is
/// wider than the space (Figma `Layout & Resizing`); a word longer than a
/// line breaks by characters. The touch target follows the platform minimum
/// around the link without changing its layout size. [onPressed] null is
/// `Availability=Disabled`. A link inside a paragraph is a
/// [DsLinkText].
class DsLink extends StatefulWidget {
  const DsLink({
    required this.label,
    required this.onPressed,
    this.size = DsLinkSize.medium,
    this.showExternalIcon = false,
    super.key,
  }) : assert(label != '', 'A link needs a label');

  /// Figma `Label`: names the destination, never "click here".
  final String label;
  final VoidCallback? onPressed;
  final DsLinkSize size;

  /// Figma `Show External Icon`: an `Open In New` glyph after the label.
  final bool showExternalIcon;

  @override
  State<DsLink> createState() => _DsLinkState();
}

class _DsLinkState extends State<DsLink> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final enabled = widget.onPressed != null;
    final content = enabled
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: DsState.disabledContent);
    final text = switch (widget.size) {
      DsLinkSize.medium => context.dsText.bodyMedium,
      DsLinkSize.large => context.dsText.bodyLarge,
    };

    return DsActionFrame(
      style: DsActionStyle(
        content: content,
        stateLayer: scheme.primary,
        focusRing: scheme.primary,
      ),
      shape: DsShape.shapeExtraSmall,
      enabled: enabled,
      isLink: true,
      onTap: widget.onPressed,
      statesController: _states,
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing4,
        vertical: DsSpacing.spacing2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ValueListenableBuilder(
              valueListenable: _states,
              builder: (context, states, _) => Text(
                widget.label,
                style: text?.copyWith(
                  decoration:
                      states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  color: content,
                  decorationColor: content,
                ),
              ),
            ),
          ),
          if (widget.showExternalIcon)
            const DsIcon(DsIcons.openInNew, size: DsSize.iconSmall),
        ],
      ),
    );
  }
}
