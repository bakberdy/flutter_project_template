import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:json_annotation/json_annotation.dart';

part 'data_export_model.g.dart';

/// A data export as the data source reports it.
@JsonSerializable()
class DataExportModel extends DataExport {
  const DataExportModel({
    required super.id,
    required super.status,
    required super.requestedAt,
    required super.dueOn,
    required super.nextRequestAvailableAt,
    super.readyAt,
    super.linkExpiresAt,
  });

  factory DataExportModel.fromJson(Map<String, dynamic> json) =>
      _$DataExportModelFromJson(json);

  Map<String, dynamic> toJson() => _$DataExportModelToJson(this);
}
