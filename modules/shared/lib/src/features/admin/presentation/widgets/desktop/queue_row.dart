import 'package:flutter/foundation.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/deadline_badge.dart';

/// One deadline of a queue row as texts (the caller writes them from the
/// server's timestamps; nothing here is computed), for `DeadlineBadge`.
@immutable
class QueueDeadline {
  const QueueDeadline({
    required this.relativeLabel,
    required this.absoluteLabel,
    this.tone = DeadlineTone.normal,
    this.markerLabel,
  });

  final String relativeLabel;
  final String absoluteLabel;
  final DeadlineTone tone;
  final String? markerLabel;

  @override
  bool operator ==(Object other) =>
      other is QueueDeadline &&
      other.relativeLabel == relativeLabel &&
      other.absoluteLabel == absoluteLabel &&
      other.tone == tone &&
      other.markerLabel == markerLabel;

  @override
  int get hashCode =>
      Object.hash(relativeLabel, absoluteLabel, tone, markerLabel);
}

/// One row of `QueueTable` (BRQ-13 S1 step 1): the texts of a queue
/// item in the interface language. Rows are compared by identity (the table
/// keys its rows by them), so a screen builds them once per loaded page.
@immutable
class QueueRow {
  const QueueRow({
    required this.id,
    required this.itemKindLabel,
    required this.caseNumberLabel,
    required this.caseKindLabel,
    required this.targetTypeLabel,
    required this.title,
    required this.severityLabel,
    required this.statusLabel,
    required this.assigneeLabel,
    required this.legalDeadline,
    this.categoryLabel,
    this.reportsLabel,
    this.targetDeadline,
    this.isOverdue = false,
    this.severitySemanticLabel,
  });

  /// Tells the row apart for the caller (the case or the case group id).
  final String id;

  /// "Case", "Case group" or "Invitation file".
  final String itemKindLabel;

  /// The case number, or the caller's dash for a group or a file.
  final String caseNumberLabel;
  final String caseKindLabel;
  final String targetTypeLabel;
  final String title;
  final String? categoryLabel;
  final String severityLabel;

  /// What a screen reader says instead of [severityLabel] (`S1` is read
  /// as a level); null reads [severityLabel].
  final String? severitySemanticLabel;
  final String statusLabel;

  /// "4 reports": the member cases of a group or a file; null for one case.
  final String? reportsLabel;
  final String assigneeLabel;

  /// The statutory deadline (`legal_due_at`).
  final QueueDeadline legalDeadline;

  /// The target / triage deadline; null shows a dash.
  final QueueDeadline? targetDeadline;

  /// The server's `is_overdue`: the row is marked in red.
  final bool isOverdue;
}
