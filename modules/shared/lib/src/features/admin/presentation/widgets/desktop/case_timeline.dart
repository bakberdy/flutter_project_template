import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// One step of `CaseTimeline`: a status the case entered.
@immutable
class CaseTimelineEntry {
  const CaseTimelineEntry({
    required this.statusLabel,
    required this.timeLabel,
    this.actorLabel,
    this.detailLabel,
    this.detailLabels = const [],
    this.trailing,
  });

  /// "Received", "Triaged"; written by the caller.
  final String statusLabel;

  /// The local date and time of the step.
  final String timeLabel;

  /// Who moved the case ("Moderator"), or null for the system.
  final String? actorLabel;

  /// A line under the step (the rule and reason of an action), or null.
  final String? detailLabel;

  /// More lines under [detailLabel]: the dates, the evidence reference and
  /// the like of an action.
  final List<String> detailLabels;

  /// A control at the end of the step (a "Restore" button). It keeps its
  /// own semantics and is not part of the entry's equality. There is no
  /// edit or delete control (R6).
  final Widget? trailing;

  @override
  bool operator ==(Object other) =>
      other is CaseTimelineEntry &&
      other.statusLabel == statusLabel &&
      other.timeLabel == timeLabel &&
      other.actorLabel == actorLabel &&
      other.detailLabel == detailLabel &&
      listEquals(other.detailLabels, detailLabels);

  @override
  int get hashCode => Object.hash(
    statusLabel,
    timeLabel,
    actorLabel,
    detailLabel,
    Object.hashAll(detailLabels),
  );
}

/// `Product/Desktop/Moderation/CaseTimeline`: the steps of a case in the
/// order the server sent them (BRQ-13 S1 step 3, R6). A list of entries with
/// the status, the time and who made the step, the times one under the
/// other after the widest status; there is no action to edit or
/// delete an entry (R6). The list is one semantics container named by
/// [label]; each entry reads "status, time, actor".
class CaseTimeline extends StatelessWidget {
  const CaseTimeline({
    required this.entries,
    required this.label,
    this.emptyLabel,
    super.key,
  }) : assert(label != '', 'The timeline needs its name');

  final List<CaseTimelineEntry> entries;

  /// The name of the list for screen readers.
  final String label;

  /// Shown when [entries] is empty.
  final String? emptyLabel;

  /// Width of the widest status label, so every time starts at the same x.
  double _statusWidth(BuildContext context) {
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(context.dsText.labelLarge);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    var width = 0.0;
    for (final entry in entries) {
      painter
        ..text = TextSpan(text: entry.statusLabel, style: style)
        ..layout();
      width = math.max(width, painter.width);
    }
    painter.dispose();
    return math.min(
      width.ceilToDouble() + 2 * DsSpacing.spacing8,
      _statusMaxWidth,
    );
  }

  /// A longer status ellipsizes instead of pushing the times away.
  static const double _statusMaxWidth = 280;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    if (entries.isEmpty) {
      return Text(
        emptyLabel ?? '',
        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    final statusWidth = _statusWidth(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing8,
        children: [
          for (final entry in entries)
            _Entry(entry: entry, statusWidth: statusWidth),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.entry, required this.statusWidth});

  final CaseTimelineEntry entry;
  final double statusWidth;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final actor = entry.actorLabel;
    final detail = entry.detailLabel;
    final lines = [?detail, ...entry.detailLabels];
    final trailing = entry.trailing;
    return Semantics(
      container: true,
      explicitChildNodes: trailing != null,
      label: [entry.statusLabel, entry.timeLabel, ?actor, ...lines].join(', '),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: DsSpacing.spacing12,
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DsSpacing.spacing12,
                children: [
                  SizedBox(
                    width: statusWidth,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      heightFactor: 1,
                      child: DsStatusLabel(label: entry.statusLabel),
                    ),
                  ),
                  Expanded(
                    // The first line sits on the line of the status text.
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: DsSpacing.spacing8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: DsSpacing.spacing2,
                        children: [
                          Text(
                            [entry.timeLabel, ?actor].join(' · '),
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          for (final line in lines)
                            Text(
                              line,
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
