// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'app_config_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfigResponse _$AppConfigResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['version_gate']);
  return AppConfigResponse(
    versionGate: json['version_gate'] == null
        ? null
        : AppConfigVersionGate.fromJson(
            json['version_gate'] as Map<String, dynamic>,
          ),
    maintenance: json['maintenance'] == null
        ? null
        : AppConfigMaintenance.fromJson(
            json['maintenance'] as Map<String, dynamic>,
          ),
    additionalProperties:
        AppConfigResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AppConfigResponse._readExtras(
            AppConfigResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AppConfigResponseToJson(AppConfigResponse instance) =>
    <String, dynamic>{
      'version_gate': instance.versionGate?.toJson(),
      'maintenance': ?instance.maintenance?.toJson(),
    };
