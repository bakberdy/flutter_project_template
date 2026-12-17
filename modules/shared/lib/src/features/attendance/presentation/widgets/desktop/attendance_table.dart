import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/attendance/presentation/widgets/desktop/attendance_row.dart';

/// The texts of `AttendanceTable` that are not row data: the table's
/// name for screen readers, the column titles and the dash for an empty
/// value. [actionsColumn] is null for a read-only tab: the column is not
/// drawn then.
@immutable
class AttendanceTableLabels {
  const AttendanceTableLabels({
    required this.tableLabel,
    required this.personColumn,
    required this.recordColumn,
    required this.methodsColumn,
    required this.createdByColumn,
    required this.correctionsColumn,
    required this.emptyValue,
    required this.noCorrections,
    this.actionsColumn,
  });

  final String tableLabel;
  final String personColumn;
  final String recordColumn;
  final String methodsColumn;

  /// Title of the column with who created the record and, under it, when.
  final String createdByColumn;
  final String correctionsColumn;
  final String emptyValue;

  /// Shown in the corrections cell of a row that has none.
  final String noCorrections;
  final String? actionsColumn;
}

/// `Product/Desktop/Attendance/AttendanceTable`: the Attendance tab of an
/// event in the Web Admin (admin app only), a `DsTable` of
/// `AttendanceRow`s: the Organizer's automatic record first, then
/// every participant, each with the record's methods, who created it and
/// when, and the earlier corrections (BRQ-13 S7 step 1, A20, A22, R13).
///
/// The columns fit the 1440 page with the sidebar open without a sideways
/// scroll: who created the record and when share one cell. The actions
/// column, when there is one, sits right after the record so the controls
/// stay in view when a narrower table does scroll.
///
/// The Organizer's row ([AttendanceRow.lockedLabel]) is read-only, says
/// so under its status and has no control. The table is one semantics
/// container named by [AttendanceTableLabels.tableLabel]; the
/// corrections of a row are one semantics node reading each line. Loading,
/// empty and error states are
/// `DsTable`'s own.
class AttendanceTable extends StatelessWidget {
  const AttendanceTable({
    required this.rows,
    required this.labels,
    required this.empty,
    this.loading = false,
    this.error,
    this.header,
    super.key,
  });

  final List<AttendanceRow> rows;
  final AttendanceTableLabels labels;
  final DsTableMessage empty;
  final DsTableMessage? error;
  final bool loading;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final actionsColumn = labels.actionsColumn;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.tableLabel,
      child: DsTable<AttendanceRow>(
        rows: rows,
        empty: empty,
        error: error,
        loading: loading,
        header: header,
        columns: [
          DsTableColumn(
            label: labels.personColumn,
            width: 176,
            flex: 1,
            cellBuilder: (context, row) =>
                DsTableCell.user(row.personLabel, image: row.personImage),
          ),
          DsTableColumn(
            label: labels.recordColumn,
            width: 168,
            cellBuilder: (context, row) => DsTableCell.custom(
              _Record(row: row),
            ),
          ),
          if (actionsColumn != null)
            DsTableColumn(
              label: actionsColumn,
              width: 208,
              cellBuilder: (context, row) => DsTableCell.actions(row.actions),
            ),
          DsTableColumn(
            label: labels.methodsColumn,
            width: 152,
            flex: 1,
            cellBuilder: (context, row) =>
                DsTableCell.text(row.methodsLabel ?? labels.emptyValue),
          ),
          DsTableColumn(
            label: labels.createdByColumn,
            width: 192,
            flex: 1,
            cellBuilder: (context, row) => DsTableCell.text(
              row.createdByLabel ?? labels.emptyValue,
              secondary: row.createdAtLabel,
            ),
          ),
          DsTableColumn(
            label: labels.correctionsColumn,
            width: 184,
            flex: 3,
            cellBuilder: (context, row) => DsTableCell.custom(
              _Corrections(
                lines: row.corrections,
                emptyLabel: labels.noCorrections,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The record's status and, on the Organizer's automatic record, the note
/// that it is locked: visible on a read-only tab too (A22).
class _Record extends StatelessWidget {
  const _Record({required this.row});

  final AttendanceRow row;

  @override
  Widget build(BuildContext context) {
    final locked = row.lockedLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpacing.spacing4,
      children: [
        DsStatusLabel(
          label: row.recordLabel,
          tone: row.hasRecord ? DsStatusTone.success : DsStatusTone.neutral,
        ),
        if (locked != null)
          Text(
            locked,
            style: context.dsText.bodySmall?.copyWith(
              color: context.dsColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _Corrections extends StatelessWidget {
  const _Corrections({required this.lines, required this.emptyLabel});

  final List<AttendanceCorrectionLine> lines;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    if (lines.isEmpty) {
      return Text(
        emptyLabel,
        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpacing.spacing4,
      children: [
        for (final line in lines)
          Semantics(
            container: true,
            label: [
              line.actionLabel,
              line.actorLabel,
              line.timeLabel,
              ?line.reasonLabel,
              ?line.caseLabel,
            ].join(', '),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${line.actionLabel} · ${line.actorLabel} · '
                    '${line.timeLabel}',
                    style: text.bodySmall?.copyWith(color: scheme.onSurface),
                  ),
                  if (line.reasonLabel case final reason?)
                    Text(
                      reason,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (line.caseLabel case final caseLabel?)
                    Text(
                      caseLabel,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
