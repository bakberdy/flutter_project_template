// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'app_config_version_gate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfigVersionGate _$AppConfigVersionGateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'latest_version',
      'minimum_version',
      'update',
      'store_url',
    ],
    disallowNullValues: const ['latest_version', 'minimum_version', 'update'],
  );
  return AppConfigVersionGate(
    latestVersion: json['latest_version'] as String,
    minimumVersion: json['minimum_version'] as String,
    update: json['update'] as String,
    storeUrl: json['store_url'] as String?,
    additionalProperties:
        AppConfigVersionGate._extras(json, 'additionalProperties') == null
        ? const {}
        : AppConfigVersionGate._readExtras(
            AppConfigVersionGate._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AppConfigVersionGateToJson(
  AppConfigVersionGate instance,
) => <String, dynamic>{
  'latest_version': instance.latestVersion,
  'minimum_version': instance.minimumVersion,
  'update': instance.update,
  'store_url': instance.storeUrl,
};
