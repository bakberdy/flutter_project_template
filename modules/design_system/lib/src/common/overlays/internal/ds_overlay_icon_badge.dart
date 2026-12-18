import 'package:design_system/src/common/overlays/ds_overlay_tone.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// The 64 dp `Icon Badge` of the Alert overlays: a circle of the tone
/// colour at 12 % with the 28 dp status icon in the tone colour. Decorative:
/// the title carries the meaning.
class DsOverlayIconBadge extends StatelessWidget {
  const DsOverlayIconBadge({required this.tone, super.key});

  final DsOverlayTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final color = switch (tone) {
      DsOverlayTone.info => context.dsBrand.brand,
      DsOverlayTone.success => scheme.primary,
      DsOverlayTone.warning => scheme.tertiary,
      DsOverlayTone.error => scheme.error,
    };
    return ExcludeSemantics(
      child: Container(
        width: DsSize.overlayIconBadge,
        height: DsSize.overlayIconBadge,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: const CircleBorder(),
          color: color.withValues(alpha: DsState.badgeTint),
        ),
        child: DsIcon(
          tone.icon,
          color: color,
          size: DsSize.overlayStatusIcon,
        ),
      ),
    );
  }
}
