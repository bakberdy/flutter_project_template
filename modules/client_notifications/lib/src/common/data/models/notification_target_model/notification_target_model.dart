import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_target_model.g.dart';

/// Where a notification leads, as a data source reports it.
@JsonSerializable()
class NotificationTargetModel extends NotificationTarget {
  const NotificationTargetModel({required super.type, super.value});

  factory NotificationTargetModel.fromEntity(NotificationTarget target) =>
      NotificationTargetModel(type: target.type, value: target.value);

  factory NotificationTargetModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationTargetModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationTargetModelToJson(this);
}
