import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/deadline_badge.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/queue_row.dart';

/// One row of `CaseListTable` (BRQ-13 S1 step 3, A3): the texts of a
/// case in the interface language. Rows are compared by identity (the table
/// keys its rows by them), so a screen builds them once per loaded page.
@immutable
class CaseListRow {
  const CaseListRow({
    required this.id,
    required this.caseNumberLabel,
    required this.caseKindLabel,
    required this.statusLabel,
    required this.targetLabel,
    required this.reporterLabel,
    required this.deadline,
    this.severityLabel,
    this.receivedLabel,
    this.reporterImage,
    this.severitySemanticLabel,
  });

  /// Tells the row apart for the caller (the case id).
  final String id;
  final String caseNumberLabel;
  final String caseKindLabel;
  final String statusLabel;

  /// Null when the table has no severity column.
  final String? severityLabel;

  /// When the case was received; shown only with
  /// [CaseListTableLabels.receivedColumn].
  final String? receivedLabel;

  /// What a screen reader says instead of [severityLabel] (`S1` is read
  /// as a level); null reads [severityLabel].
  final String? severitySemanticLabel;

  /// The target title and its type.
  final String targetLabel;

  /// The reporter's display name, or the caller's dash.
  final String reporterLabel;
  final ImageProvider? reporterImage;

  /// The case's own deadline as texts (the caller writes them from the
  /// server's `due_at`).
  final QueueDeadline deadline;
}

/// The texts of `CaseListTable` that are not row data.
@immutable
class CaseListTableLabels {
  const CaseListTableLabels({
    required this.tableLabel,
    required this.caseColumn,
    required this.reporterColumn,
    required this.statusColumn,
    required this.deadlineColumn,
    this.targetColumn,
    this.severityColumn,
    this.receivedColumn,
  });

  final String tableLabel;
  final String caseColumn;
  final String reporterColumn;
  final String statusColumn;
  final String deadlineColumn;

  /// Null hides the target (a list whose cases name none).
  final String? targetColumn;

  /// Null hides the severity (a list whose cases carry none).
  final String? severityColumn;

  /// The column of the date each case was received; null hides it.
  final String? receivedColumn;
}

/// `Product/Desktop/Moderation/CaseListTable`: cases as a table of the Web
/// Admin (admin app only): the member cases of a case group, each with its
/// reporter, case number and own deadline (BRQ-13 A3), and the prior cases of
/// the reporter or the target's owner (S1 step 3). A `DsTable` of
/// `CaseListRow`s in the server's order; a row opens its case with
/// [onRowTap] and is reachable by keyboard. The case number carries the case
/// kind under it and the deadline follows, so both are in view at every width.
///
/// The table is one semantics container named by
/// [CaseListTableLabels.tableLabel]. Loading, empty and error states
/// and the pagination are `DsTable`'s own.
class CaseListTable extends StatelessWidget {
  const CaseListTable({
    required this.rows,
    required this.labels,
    required this.empty,
    this.onRowTap,
    this.loading = false,
    this.error,
    this.header,
    this.pagination,
    super.key,
  });

  final List<CaseListRow> rows;
  final CaseListTableLabels labels;
  final DsTableMessage empty;
  final DsTableMessage? error;
  final ValueChanged<CaseListRow>? onRowTap;
  final bool loading;
  final Widget? header;
  final Widget? pagination;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: labels.tableLabel,
    child: DsTable<CaseListRow>(
      rows: rows,
      empty: empty,
      error: error,
      loading: loading,
      header: header,
      pagination: pagination,
      onRowTap: onRowTap,
      columns: [
        DsTableColumn(
          label: labels.caseColumn,
          width: 160,
          cellBuilder: (context, row) => DsTableCell.text(
            row.caseNumberLabel,
            secondary: row.caseKindLabel,
            emphasized: true,
          ),
        ),
        DsTableColumn(
          label: labels.deadlineColumn,
          width: 168,
          cellBuilder: (context, row) => DsTableCell.custom(
            DeadlineBadge(
              deadlineLabel: labels.deadlineColumn,
              relativeLabel: row.deadline.relativeLabel,
              absoluteLabel: row.deadline.absoluteLabel,
              tone: row.deadline.tone,
              markerLabel: row.deadline.markerLabel,
            ),
          ),
        ),
        if (labels.receivedColumn case final received?)
          DsTableColumn(
            label: received,
            width: 176,
            cellBuilder: (context, row) =>
                DsTableCell.text(row.receivedLabel ?? ''),
          ),
        DsTableColumn(
          label: labels.reporterColumn,
          width: 184,
          flex: 1,
          cellBuilder: (context, row) =>
              DsTableCell.user(row.reporterLabel, image: row.reporterImage),
        ),
        if (labels.targetColumn case final target?)
          DsTableColumn(
            label: target,
            width: 200,
            flex: 2,
            cellBuilder: (context, row) => DsTableCell.text(row.targetLabel),
          ),
        if (labels.severityColumn case final severity?)
          DsTableColumn(
            label: severity,
            width: 120,
            cellBuilder: (context, row) => DsTableCell.text(
              row.severityLabel ?? '',
              semanticLabel: row.severitySemanticLabel,
            ),
          ),
        DsTableColumn(
          label: labels.statusColumn,
          width: 144,
          cellBuilder: (context, row) =>
              DsTableCell.status(DsStatusLabel(label: row.statusLabel)),
        ),
      ],
    ),
  );
}
