import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// The interaction layers shared by `Shared/ListItem`,
/// `Shared/ListItem/Settings` and `Shared/ListAction`.
///
/// With [onTap] the whole row is one target: `State Layer` in
/// [stateLayer] at the hover / pressed / focus opacities, a 2 dp `Primary`
/// focus ring inside the [shape], a button in semantics with [selected],
/// [inMutuallyExclusiveGroup] and [toggled]. [busy] ignores taps and
/// announces "Loading". Without [onTap] the row is static: one semantics
/// node with the texts of [child] (and "Loading" while [busy]), no states.
/// Disabled ([enabled] false) draws [child] at the disabled opacity and
/// ignores input.
class DsListRowFrame extends StatelessWidget {
  const DsListRowFrame({
    required this.shape,
    required this.padding,
    required this.minHeight,
    required this.stateLayer,
    required this.focusRing,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.busy = false,
    this.selected,
    this.inMutuallyExclusiveGroup = false,
    this.toggled,
    super.key,
  });

  final OutlinedBorder shape;
  final EdgeInsets padding;
  final double minHeight;
  final Color stateLayer;
  final Color focusRing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool busy;
  final bool? selected;
  final bool inMutuallyExclusiveGroup;
  final bool? toggled;

  /// The auto-layout row: leading, copy and trailing parts.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = enabled
        ? child
        : Opacity(opacity: DsState.disabledContent, child: child);

    final onTap = this.onTap;
    if (onTap == null) {
      return Semantics(
        container: true,
        enabled: enabled ? null : false,
        selected: selected,
        inMutuallyExclusiveGroup: inMutuallyExclusiveGroup,
        toggled: toggled,
        value: busy
            ? Localizations.of<DesignSystemLocalizations>(
                context,
                DesignSystemLocalizations,
              )?.actionLoading
            : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(padding: padding, child: content),
        ),
      );
    }

    return DsActionFrame(
      style: DsActionStyle(
        content: stateLayer,
        stateLayer: stateLayer,
        focusRing: focusRing,
      ),
      shape: shape,
      enabled: enabled,
      busy: busy,
      onTap: onTap,
      selected: selected,
      inMutuallyExclusiveGroup: inMutuallyExclusiveGroup,
      toggled: toggled,
      minSize: Size(0, minHeight),
      padding: padding,
      // Rows are at least 48 high already.
      touchTarget: Size.zero,
      child: content,
    );
  }
}
