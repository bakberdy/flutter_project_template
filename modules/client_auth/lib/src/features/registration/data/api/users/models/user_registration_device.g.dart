// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_registration_device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRegistrationDevice _$UserRegistrationDeviceFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['platform', 'device_label'],
    requiredKeys: const ['platform', 'device_label'],
    disallowNullValues: const ['platform'],
  );
  return UserRegistrationDevice(
    platform: UserRegistrationDevice._read_platform(json['platform']),
    deviceLabel: json['device_label'] as String?,
  );
}

Map<String, dynamic> _$UserRegistrationDeviceToJson(
  UserRegistrationDevice instance,
) => <String, dynamic>{
  'platform': ?UserRegistrationDevice._write_platform(instance.platform),
  'device_label': instance.deviceLabel,
};
