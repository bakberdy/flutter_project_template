import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/data/models/notification_target_model/notification_target_model.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_model.g.dart';

/// One notification as a data source reports it, with its texts already in
/// the language that was asked for. The kind travels as its code; a code
/// this app does not know reads as the general kind.
@JsonSerializable(converters: [_KindConverter(), _TargetConverter()])
class NotificationModel extends AppNotification {
  const NotificationModel({
    required super.id,
    required super.kind,
    required super.title,
    required super.message,
    required super.createdAt,
    super.isRead = false,
    super.target,
  });

  factory NotificationModel.fromEntity(AppNotification notification) =>
      NotificationModel(
        id: notification.id,
        kind: notification.kind,
        title: notification.title,
        message: notification.message,
        createdAt: notification.createdAt,
        isRead: notification.isRead,
        target: notification.target,
      );

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);
}

class _KindConverter implements JsonConverter<NotificationKind, String> {
  const _KindConverter();

  @override
  NotificationKind fromJson(String json) => NotificationKind.fromKey(json);

  @override
  String toJson(NotificationKind object) => object.key;
}

class _TargetConverter
    implements JsonConverter<NotificationTarget, Map<String, dynamic>> {
  const _TargetConverter();

  @override
  NotificationTarget fromJson(Map<String, dynamic> json) =>
      NotificationTargetModel.fromJson(json);

  @override
  Map<String, dynamic> toJson(NotificationTarget object) =>
      NotificationTargetModel.fromEntity(object).toJson();
}
