import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// How far a deadline has run (BRQ-13 A2, NFR-11). The server decides it:
/// `is_overdue` and `deadline_alerted_at` (the 80 % marker).
enum DeadlineTone {
  /// Inside the time, no marker.
  normal,

  /// 80 % of the time is used (`deadline_alerted_at` is set).
  alerted,

  /// The deadline has passed (`is_overdue`).
  overdue,
}

/// `Product/Desktop/Moderation/DeadlineBadge`: one deadline of a queue item
/// (the legal or the target / triage deadline) for the Web Admin (admin app
/// only): the [relativeLabel] ("in 3 days", "2 days overdue") over the
/// [absoluteLabel] (the local date and time), both in the interface
/// language and both written by the caller from the server's timestamp, so
/// the component computes no deadline.
///
/// An overdue or alerted deadline adds a line with a warning icon and the
/// caller's `markerLabel` ("Overdue", "80 % of the time used"), and the
/// relative text turns red when overdue: colour is never the only cue (A2,
/// NFR-06). The times stay on the same lines in every tone, so deadlines in
/// a column or a row line up. The whole badge is one semantics node that
/// reads the deadline's name, the marker, and both times.
class DeadlineBadge extends StatelessWidget {
  const DeadlineBadge({
    required this.deadlineLabel,
    required this.relativeLabel,
    required this.absoluteLabel,
    this.tone = DeadlineTone.normal,
    this.markerLabel,
    super.key,
  }) : assert(deadlineLabel != '', 'The badge needs the name of its deadline'),
       assert(
         relativeLabel != '' && absoluteLabel != '',
         'The badge needs both time texts',
       ),
       assert(
         (tone == DeadlineTone.normal) == (markerLabel == null),
         'A marked deadline needs its marker text, and a normal one has none',
       );

  /// The name of the deadline for screen readers ("Legal deadline").
  final String deadlineLabel;

  /// Time to or since the deadline ("in 3 days").
  final String relativeLabel;

  /// The deadline as a local date and time.
  final String absoluteLabel;

  final DeadlineTone tone;

  /// The text of the marker; null exactly when [tone] is normal.
  final String? markerLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final emphasized = context.dsTextEmphasized;
    final markerLabel = this.markerLabel;
    final overdue = tone == DeadlineTone.overdue;
    final spoken = [
      deadlineLabel,
      ?markerLabel,
      relativeLabel,
      absoluteLabel,
    ].join(', ');
    return Semantics(
      container: true,
      label: spoken,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DsSpacing.spacing2,
          children: [
            Text(
              relativeLabel,
              style:
                  (markerLabel == null
                          ? text.bodyMedium
                          : emphasized.bodyMedium)
                      ?.copyWith(
                        color: overdue ? scheme.error : scheme.onSurface,
                      ),
            ),
            Text(
              absoluteLabel,
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (markerLabel != null)
              _Marker(label: markerLabel, overdue: overdue),
          ],
        ),
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.label, required this.overdue});

  final String label;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final color = overdue ? scheme.error : scheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing4,
      children: [
        DsIcon(
          DsIcons.warning,
          size: DsSize.iconSmall,
          color: color,
        ),
        Flexible(
          child: Text(
            label,
            style: context.dsTextEmphasized.labelSmall.copyWith(
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
