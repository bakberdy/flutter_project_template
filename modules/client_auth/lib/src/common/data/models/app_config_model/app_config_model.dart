import 'package:client_auth/src/common/data/models/app_version_gate_model/app_version_gate_model.dart';
import 'package:client_auth/src/common/data/models/maintenance_window_model/maintenance_window_model.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_config_model.g.dart';

/// What the server says about the app: the version gate and the planned
/// maintenance.
@JsonSerializable()
class AppConfigModel extends Equatable {
  const AppConfigModel({this.versionGate, this.maintenance});

  factory AppConfigModel.fromJson(Map<String, dynamic> json) =>
      _$AppConfigModelFromJson(json);

  /// Null when the server has no opinion about the version.
  final AppVersionGateModel? versionGate;

  /// Null when no maintenance is planned.
  final MaintenanceWindowModel? maintenance;

  Map<String, dynamic> toJson() => _$AppConfigModelToJson(this);

  @override
  List<Object?> get props => [versionGate, maintenance];
}
