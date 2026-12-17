import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';

DataExport exportOf(
  DataExportStatus status, {
  DateTime? requestedAt,
  DateTime? nextRequestAvailableAt,
}) {
  final requested = requestedAt ?? DateTime.utc(2026, 11, 29, 10);
  return DataExport(
    id: 'e-1',
    status: status,
    requestedAt: requested,
    dueOn: DateTime.utc(2026, 12, 21),
    nextRequestAvailableAt:
        nextRequestAvailableAt ?? requested.add(const Duration(hours: 24)),
    readyAt: status == DataExportStatus.preparing
        ? null
        : requested.add(const Duration(hours: 5)),
    linkExpiresAt: status == DataExportStatus.ready
        ? requested.add(const Duration(days: 7, hours: 5))
        : null,
  );
}
