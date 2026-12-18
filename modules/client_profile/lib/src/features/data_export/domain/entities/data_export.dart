import 'package:equatable/equatable.dart';

/// Where a data export is: preparing, ready for 7 days, expired.
enum DataExportStatus { preparing, ready, expired }

/// The user's personal data export (`UserDataExportResponse`).
class DataExport extends Equatable {
  const DataExport({
    required this.id,
    required this.status,
    required this.requestedAt,
    required this.dueOn,
    required this.nextRequestAvailableAt,
    this.readyAt,
    this.linkExpiresAt,
  });

  final String id;
  final DataExportStatus status;
  final DateTime requestedAt;

  /// The latest date the file is ready (requested + 15 working days).
  final DateTime dueOn;

  /// A new request is possible from this moment.
  final DateTime nextRequestAvailableAt;
  final DateTime? readyAt;

  /// The in-app link works until then (ready + 7 days).
  final DateTime? linkExpiresAt;

  /// A new copy can be requested: the last one expired and its cooldown passed.
  bool canRequestAgain(DateTime now) =>
      status == DataExportStatus.expired &&
      !now.isBefore(nextRequestAvailableAt);

  @override
  List<Object?> get props => [
    id,
    status,
    requestedAt,
    dueOn,
    nextRequestAvailableAt,
    readyAt,
    linkExpiresAt,
  ];
}
