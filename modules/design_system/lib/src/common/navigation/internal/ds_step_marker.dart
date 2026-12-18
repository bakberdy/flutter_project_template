import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// Where one step of a `Shared/Stepper` stands.
enum DsStepStatus { done, current, error, upcoming }

/// Figma `Step marker`: a 32 circle. Done: `Primary` with an `On Primary`
/// check; current: `Surface` with a 2 dp `Primary` stroke and the number in
/// `Primary`; error: the same in `Error`; upcoming: `Surface Container
/// High` with the number in `On Surface Variant`. Hidden from semantics:
/// the step announces its status in words.
class DsStepMarker extends StatelessWidget {
  const DsStepMarker({
    required this.number,
    required this.status,
    super.key,
  });

  /// 1-based position of the step.
  final int number;
  final DsStepStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final (fill, stroke, content) = switch (status) {
      DsStepStatus.done => (scheme.primary, null, scheme.onPrimary),
      DsStepStatus.current => (
        scheme.surface,
        scheme.primary,
        scheme.primary,
      ),
      DsStepStatus.error => (scheme.surface, scheme.error, scheme.error),
      DsStepStatus.upcoming => (
        scheme.surfaceContainerHigh,
        null,
        scheme.onSurfaceVariant,
      ),
    };
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: DsSize.stepMarker,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: fill,
            shape: CircleBorder(
              side: stroke == null
                  ? BorderSide.none
                  : BorderSide(
                      color: stroke,
                      width: DsSize.strokeEmphasized,
                    ),
            ),
          ),
          child: Center(
            child: status == DsStepStatus.done
                ? DsIcon(
                    DsIcons.check,
                    size: DsSize.stepMarkerIcon,
                    color: content,
                  )
                : Text(
                    '$number',
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: context.dsText.labelLarge?.copyWith(
                      color: content,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
