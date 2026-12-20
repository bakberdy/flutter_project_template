import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// How a download ended: the export to show and, when it failed, why.
class DataExportDownload extends Equatable {
  const DataExportDownload({required this.export, this.failure});

  /// The export to show: the one downloaded, or the one read again after
  /// its link expired or it was not ready yet.
  final DataExport? export;

  /// The failure to tell once; null when the file opened.
  final Failure? failure;

  @override
  List<Object?> get props => [export, failure];
}
