import 'package:material_ui/material_ui.dart';

/// One earlier correction of an Attendance Record as texts (BRQ-13 S7
/// step 1, R13): what was done, by whom, when and why. The caller writes
/// them in the interface language; nothing here is computed.
@immutable
class AttendanceCorrectionLine {
  const AttendanceCorrectionLine({
    required this.actionLabel,
    required this.actorLabel,
    required this.timeLabel,
    this.reasonLabel,
    this.caseLabel,
  });

  /// "Added" or "Removed".
  final String actionLabel;

  /// Who made the correction, with their role.
  final String actorLabel;
  final String timeLabel;

  /// The reason the moderator gave.
  final String? reasonLabel;

  /// The dispute case the correction came from, as text.
  final String? caseLabel;

  @override
  bool operator ==(Object other) =>
      other is AttendanceCorrectionLine &&
      other.actionLabel == actionLabel &&
      other.actorLabel == actorLabel &&
      other.timeLabel == timeLabel &&
      other.reasonLabel == reasonLabel &&
      other.caseLabel == caseLabel;

  @override
  int get hashCode =>
      Object.hash(actionLabel, actorLabel, timeLabel, reasonLabel, caseLabel);
}

/// One row of `AttendanceTable` (BRQ-13 S7 step 1): a person with their
/// Attendance Record and its earlier corrections, as texts. Rows are
/// compared by identity (the table keys its rows by them), so a screen
/// builds them once per loaded tab.
@immutable
class AttendanceRow {
  const AttendanceRow({
    required this.id,
    required this.personLabel,
    required this.recordLabel,
    this.hasRecord = false,
    this.personImage,
    this.methodsLabel,
    this.createdByLabel,
    this.createdAtLabel,
    this.corrections = const [],
    this.lockedLabel,
    this.actions = const [],
  });

  /// Tells the row apart for the caller (the user id).
  final String id;
  final String personLabel;
  final ImageProvider? personImage;

  /// "Recorded" or "No record".
  final String recordLabel;
  final bool hasRecord;

  /// The methods of the record ("QR code, Check-off"), or null without one.
  final String? methodsLabel;

  /// Who created the record, or null without one.
  final String? createdByLabel;
  final String? createdAtLabel;

  /// The earlier corrections, in the order the server sent them. They are
  /// read-only: there is no edit or delete control (BRQ-13 R6).
  final List<AttendanceCorrectionLine> corrections;

  /// Set on the Organizer's automatic record: it is read-only, shows this
  /// text under its status and has no control (A22).
  final String? lockedLabel;

  /// The row's own controls ("Add record", "Remove record"); none for a
  /// locked row or a read-only tab (the actions column is then not drawn).
  final List<Widget> actions;
}
