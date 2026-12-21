import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_session_model.g.dart';

/// One signed-in device as the data source reports it.
@JsonSerializable()
class DeviceSessionModel extends DeviceSession {
  const DeviceSessionModel({
    required super.id,
    required super.platform,
    required super.lastActiveAt,
    required super.isCurrent,
    super.deviceLabel,
    super.appVersion,
  });

  factory DeviceSessionModel.fromJson(Map<String, dynamic> json) =>
      _$DeviceSessionModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceSessionModelToJson(this);
}
