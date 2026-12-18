import 'package:design_system/src/common/containers/internal/ds_finite_width.dart';
import 'package:design_system/src/common/navigation/ds_step.dart';
import 'package:design_system/src/common/navigation/internal/ds_step_marker.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Orientation` of `Shared/Stepper`.
enum DsStepperOrientation { horizontal, vertical }

/// `Shared/Stepper`: progress through 2 to 5 named steps of one flow. Not
/// interactive.
///
/// Steps before [currentIndex] are done (check marker, "Completed"), the
/// current step has a `Primary` ring (or an `Error` ring and status when
/// [hasError], Figma `Validation=Error`), later steps are upcoming: the
/// step right after the current one reads "Next step", the ones after it
/// "Upcoming". Each step shows its title in `label/large` `On Surface` and
/// a status line in `body/small` `On Surface Variant` (fixed design-system
/// texts). Horizontal: steps share the width with a 16 gap, and each step
/// but the last carries the connector from 8 after its marker to 8 before
/// the next marker (into the gap). Vertical: steps stacked with a 24 gap and
/// connectors under the markers, 4 from each marker. Connectors after done
/// steps are `Primary`, others `Outline Variant`. Screen readers read each
/// step as its title, "Step k of n" and the status.
class DsStepper extends StatelessWidget {
  const DsStepper({
    required this.steps,
    required this.currentIndex,
    this.orientation = DsStepperOrientation.horizontal,
    this.hasError = false,
    this.errorText,
    super.key,
  }) : assert(
         steps.length >= 2 && steps.length <= 5,
         'A stepper has 2 to 5 steps',
       ),
       assert(
         currentIndex >= 0 && currentIndex < steps.length,
         'currentIndex must point to a step',
       );

  /// Figma `Step 1` … `Step 5` (`Show Step 4/5` = a fourth / fifth step).
  final List<DsStep> steps;

  /// Figma `Current`, 0-based.
  final int currentIndex;

  final DsStepperOrientation orientation;

  /// Figma `Validation=Error` on the current step.
  final bool hasError;

  /// Status line of the current step while [hasError]; null or empty uses
  /// the design-system "needs fixing" text. Ignored while [hasError] is
  /// false, so a caller can keep it set between validations.
  final String? errorText;

  DsStepStatus _statusOf(int index) {
    if (index < currentIndex) return DsStepStatus.done;
    if (index > currentIndex) return DsStepStatus.upcoming;
    return hasError ? DsStepStatus.error : DsStepStatus.current;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final count = steps.length;
    final horizontal = orientation == DsStepperOrientation.horizontal;
    Color connector(int after) =>
        after < currentIndex ? scheme.primary : scheme.outlineVariant;
    final error = errorText;
    final items = [
      for (var i = 0; i < count; i++)
        _StepContent(
          index: i,
          count: count,
          title: steps[i].title,
          status: _statusOf(i),
          immediateNext: i == currentIndex + 1,
          errorText: error == null || error.isEmpty ? null : error,
          horizontal: horizontal,
          connector: horizontal && i < count - 1 ? connector(i) : null,
        ),
    ];
    final Widget body;
    if (horizontal) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: DsSpacing.spacing16),
            Expanded(child: items[i]),
          ],
        ],
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) _VerticalGap(color: connector(i - 1)),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: DsSize.stepMarker,
                    child: Column(
                      children: [
                        DsStepMarker(number: i + 1, status: _statusOf(i)),
                        if (i < count - 1)
                          Expanded(
                            child: _VerticalLine(
                              color: connector(i),
                              padding: const EdgeInsets.only(
                                top: DsSpacing.spacing4,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: DsSpacing.spacing8),
                  Expanded(child: items[i]),
                ],
              ),
            ),
          ],
        ],
      );
    }
    return DsFiniteWidth(
      fallback: DsSize.stepperDefaultWidth,
      child: ColoredBox(color: scheme.surface, child: body),
    );
  }
}

/// One step: in the horizontal layout the marker (with the connector to
/// the next step when [connector] is set) above the texts; in the vertical
/// layout only the texts (the marker column is drawn beside it).
class _StepContent extends StatelessWidget {
  const _StepContent({
    required this.index,
    required this.count,
    required this.title,
    required this.status,
    required this.immediateNext,
    required this.errorText,
    required this.horizontal,
    required this.connector,
  });

  final int index;
  final int count;
  final String title;
  final DsStepStatus status;
  final bool immediateNext;
  final String? errorText;
  final bool horizontal;

  /// Horizontal layout: color of the connector after this step, or null
  /// for the last step. Null for every vertical step too.
  final Color? connector;

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    final statusText = switch (status) {
      DsStepStatus.done => l10n.stepCompleted,
      DsStepStatus.current => l10n.stepCurrent,
      DsStepStatus.error => errorText ?? l10n.stepError,
      DsStepStatus.upcoming =>
        immediateNext ? l10n.stepUpcoming : l10n.stepLater,
    };
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: text.labelLarge?.copyWith(color: scheme.onSurface)),
        const SizedBox(height: DsSpacing.spacing4),
        Text(
          statusText,
          style: text.bodySmall?.copyWith(
            color: status == DsStepStatus.error
                ? scheme.error
                : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final connector = this.connector;
    return Semantics(
      container: true,
      // Title, position, status: the order of the frozen spec.
      label: [
        title,
        l10n.stepPosition(index + 1, count),
        statusText,
      ].join('\n'),
      excludeSemantics: true,
      child: !horizontal
          ? texts
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: DsSize.stepMarker,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PositionedDirectional(
                        start: 0,
                        top: 0,
                        child: DsStepMarker(
                          number: index + 1,
                          status: status,
                        ),
                      ),
                      if (connector != null)
                        // From 8 after the marker to 8 before the next
                        // marker, which sits 16 (the gap) after this step.
                        PositionedDirectional(
                          start: DsSize.stepMarker + DsSpacing.spacing8,
                          end: DsSpacing.spacing8 - DsSpacing.spacing16,
                          top: (DsSize.stepMarker - DsSize.stepConnector) / 2,
                          height: DsSize.stepConnector,
                          child: ColoredBox(color: connector),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: DsSpacing.spacing8),
                texts,
              ],
            ),
    );
  }
}

/// The 24 gap between vertical steps with the connector running through
/// it, stopping 4 before the next marker.
class _VerticalGap extends StatelessWidget {
  const _VerticalGap({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: DsSpacing.spacing24,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: DsSize.stepMarker,
        child: _VerticalLine(
          color: color,
          padding: const EdgeInsets.only(bottom: DsSpacing.spacing4),
        ),
      ),
    ),
  );
}

/// A 2 wide connector centred under the marker.
class _VerticalLine extends StatelessWidget {
  const _VerticalLine({required this.color, required this.padding});

  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Center(
      child: SizedBox(
        width: DsSize.stepConnector,
        height: double.infinity,
        child: ColoredBox(color: color),
      ),
    ),
  );
}
