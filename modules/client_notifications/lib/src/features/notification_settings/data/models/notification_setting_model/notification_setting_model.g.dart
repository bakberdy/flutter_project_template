// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'notification_setting_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSettingModel _$NotificationSettingModelFromJson(
  Map<String, dynamic> json,
) => NotificationSettingModel(
  kindKey: json['kind'] as String,
  enabled: json['enabled'] as bool,
  canDisable: json['can_disable'] as bool,
);

Map<String, dynamic> _$NotificationSettingModelToJson(
  NotificationSettingModel instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'can_disable': instance.canDisable,
  'kind': instance.kindKey,
};
