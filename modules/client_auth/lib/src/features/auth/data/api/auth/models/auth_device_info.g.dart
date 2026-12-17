// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_device_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthDeviceInfo _$AuthDeviceInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['platform', 'device_label'],
    requiredKeys: const ['platform', 'device_label'],
    disallowNullValues: const ['platform'],
  );
  return AuthDeviceInfo(
    platform: AuthDeviceInfo._read_platform(json['platform']),
    deviceLabel: json['device_label'] as String?,
  );
}

Map<String, dynamic> _$AuthDeviceInfoToJson(AuthDeviceInfo instance) =>
    <String, dynamic>{
      'platform': ?AuthDeviceInfo._write_platform(instance.platform),
      'device_label': instance.deviceLabel,
    };
