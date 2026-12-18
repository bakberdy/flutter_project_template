import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Switch` `Track` and `Thumb`: 52 × 32, Corner/Full, stroke 2.
/// Off: `Surface Container Highest` with an `Outline` stroke and a 16
/// `Outline` thumb at the start. On: `Primary` with a 24 `On Primary`
/// thumb 4 from the end. The thumb moves instantly under reduced motion.
///
/// While the thumb is dragged, [dragOffset] (toward the end side, negative
/// toward the start) moves it along its travel without animation.
class DsSwitchTrack extends StatelessWidget {
  const DsSwitchTrack({
    required this.selected,
    this.dragOffset = 0,
    super.key,
  });

  final bool selected;
  final double dragOffset;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final dragging = dragOffset != 0;
    final duration = dragging || MediaQuery.disableAnimationsOf(context)
        ? DsMotion.durationReduced
        : DsMotion.durationShort;
    final thumb = selected ? DsSize.switchThumbOn : DsSize.switchThumbOff;
    // The Off thumb is centred in a track-high square at the start; the On
    // thumb keeps the same inset from the end.
    final inset = (DsSize.switchTrackHeight - thumb) / 2;
    const travel = DsSize.switchTrackWidth - DsSize.switchTrackHeight;
    // The thumb stays on the track: Off only moves forward, On only back.
    final shift = selected
        ? dragOffset.clamp(-travel, 0.0)
        : dragOffset.clamp(0.0, travel);

    return SizedBox(
      width: DsSize.switchTrackWidth,
      height: DsSize.switchTrackHeight,
      child: Stack(
        children: [
          // The stroke is drawn inside the track; the thumb is placed from
          // the track edges, as in Figma, not from inside the stroke.
          Positioned.fill(
            child: AnimatedContainer(
              duration: duration,
              curve: DsMotion.easingStandard,
              decoration: ShapeDecoration(
                color: selected
                    ? scheme.primary
                    : scheme.surfaceContainerHighest,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected ? scheme.primary : scheme.outline,
                    width: DsSize.strokeEmphasized,
                  ),
                ),
              ),
            ),
          ),
          AnimatedPositionedDirectional(
            duration: duration,
            curve: DsMotion.easingStandard,
            start:
                (selected ? DsSize.switchTrackWidth - inset - thumb : inset) +
                shift,
            top: inset,
            width: thumb,
            height: thumb,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const CircleBorder(),
                color: selected ? scheme.onPrimary : scheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
