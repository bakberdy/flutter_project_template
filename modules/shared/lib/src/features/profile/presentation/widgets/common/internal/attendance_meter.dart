import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';

/// `.Product/Shared/Internal/AttendanceMeter`: ten segments 8 high with
/// gap 4, Corner/Full; the first [value] are `Brand`, the rest `Outline
/// Variant`. Stretches to the width it is given. Screen readers hear
/// «N из 10» (the total is the segment count).
///
/// [value] is the number of filled segments, clamped to 0–10. Callers map
/// a rate to segments with `round(rate / 10)` (decision R1 of story 14).
class AttendanceMeter extends StatelessWidget {
  const AttendanceMeter({required this.value, super.key});

  final int value;

  @override
  Widget build(BuildContext context) {
    const segments = DsSize.attendanceMeterSegments;
    final filled = value.clamp(0, segments);
    final on = context.dsBrand.brand;
    final off = context.dsColors.outlineVariant;
    return Semantics(
      label: context.l10n.attendanceMeterValue(filled, segments),
      excludeSemantics: true,
      child: Row(
        spacing: DsSpacing.spacing4,
        children: [
          for (var i = 0; i < segments; i++)
            Expanded(
              child: SizedBox(
                height: DsSize.attendanceMeterHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i < filled ? on : off,
                    borderRadius: DsShape.radiusFull,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
