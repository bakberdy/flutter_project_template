import 'package:client_auth/src/common/domain/entities/maintenance_window.dart';
import 'package:json_annotation/json_annotation.dart';

part 'maintenance_window_model.g.dart';

/// A planned maintenance as the server reports it.
@JsonSerializable()
class MaintenanceWindowModel extends MaintenanceWindow {
  const MaintenanceWindowModel({
    required super.startsAt,
    required super.endsAt,
  });

  factory MaintenanceWindowModel.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceWindowModelFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceWindowModelToJson(this);
}
