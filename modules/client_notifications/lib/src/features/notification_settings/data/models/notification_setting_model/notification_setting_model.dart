import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_setting_model.g.dart';

/// The switch of one kind of notification as a data source reports it.
@JsonSerializable()
class NotificationSettingModel extends NotificationSetting {
  NotificationSettingModel({
    required this.kindKey,
    required super.enabled,
    required super.canDisable,
  }) : super(kind: NotificationKind.fromKey(kindKey));

  factory NotificationSettingModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingModelFromJson(json);

  /// The code of the kind, for example `security`.
  @JsonKey(name: 'kind')
  final String kindKey;

  /// Read from [kindKey]: a code this app does not know reads as the general
  /// kind, and [isKnownKind] is false.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  NotificationKind get kind => super.kind;

  /// The kind is one this app knows.
  @JsonKey(includeFromJson: false, includeToJson: false)
  bool get isKnownKind => NotificationKind.tryFromKey(kindKey) != null;

  Map<String, dynamic> toJson() => _$NotificationSettingModelToJson(this);
}
