// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'device_description_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceDescriptionModel _$DeviceDescriptionModelFromJson(
  Map<String, dynamic> json,
) => DeviceDescriptionModel(
  platform: $enumDecode(_$DevicePlatformEnumMap, json['platform']),
  label: json['label'] as String?,
);

Map<String, dynamic> _$DeviceDescriptionModelToJson(
  DeviceDescriptionModel instance,
) => <String, dynamic>{
  'platform': _$DevicePlatformEnumMap[instance.platform]!,
  'label': instance.label,
};

const _$DevicePlatformEnumMap = {
  DevicePlatform.ios: 'ios',
  DevicePlatform.android: 'android',
  DevicePlatform.other: 'other',
};
