import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/common/domain/entities/push_message.dart';
import 'package:json_annotation/json_annotation.dart';

part 'push_message_model.g.dart';

/// A received push as the push provider hands it over: flat text values,
/// since a push payload holds no nested object.
///
/// The keys are `notification_id`, `kind`, `target_type`, `target_value`,
/// `title` and `body`.
@JsonSerializable()
class PushMessageModel extends PushMessage {
  PushMessageModel({
    this.kindKey,
    this.targetType,
    this.targetValue,
    super.notificationId,
    super.title,
    super.body,
  }) : super(
         kind: NotificationKind.fromKey(kindKey),
         target: targetType == null || targetType.isEmpty
             ? null
             : NotificationTarget(type: targetType, value: targetValue),
       );

  factory PushMessageModel.fromJson(Map<String, dynamic> json) =>
      _$PushMessageModelFromJson(json);

  /// The code of the kind; a missing or unknown code reads as the general
  /// kind.
  @JsonKey(name: 'kind')
  final String? kindKey;

  /// The type of the target; none when it is missing or empty.
  final String? targetType;
  final String? targetValue;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  NotificationKind get kind => super.kind;

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  NotificationTarget? get target => super.target;

  Map<String, dynamic> toJson() => _$PushMessageModelToJson(this);
}
