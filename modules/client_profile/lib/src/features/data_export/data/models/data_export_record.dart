import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:equatable/equatable.dart';

/// A data export as the data source reports it.
class DataExportRecord extends Equatable {
  const DataExportRecord({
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

  /// The latest moment the file is ready.
  final DateTime dueOn;

  /// A new request is accepted from this moment.
  final DateTime nextRequestAvailableAt;

  /// When the file became ready; null while it is preparing.
  final DateTime? readyAt;

  /// Until when the file can be downloaded; null while it is preparing.
  final DateTime? linkExpiresAt;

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
