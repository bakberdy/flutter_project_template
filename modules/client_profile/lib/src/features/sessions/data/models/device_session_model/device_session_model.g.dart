// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'device_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceSessionModel _$DeviceSessionModelFromJson(Map<String, dynamic> json) =>
    DeviceSessionModel(
      id: json['id'] as String,
      platform: $enumDecode(_$DevicePlatformEnumMap, json['platform']),
      lastActiveAt: DateTime.parse(json['last_active_at'] as String),
      isCurrent: json['is_current'] as bool,
      deviceLabel: json['device_label'] as String?,
      appVersion: json['app_version'] as String?,
    );

Map<String, dynamic> _$DeviceSessionModelToJson(DeviceSessionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'platform': _$DevicePlatformEnumMap[instance.platform]!,
      'device_label': instance.deviceLabel,
      'app_version': instance.appVersion,
      'last_active_at': instance.lastActiveAt.toIso8601String(),
      'is_current': instance.isCurrent,
    };

const _$DevicePlatformEnumMap = {
  DevicePlatform.ios: 'ios',
  DevicePlatform.android: 'android',
  DevicePlatform.other: 'other',
};
