// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'app_config_maintenance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfigMaintenance _$AppConfigMaintenanceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['starts_at', 'ends_at'],
    disallowNullValues: const ['starts_at', 'ends_at'],
  );
  return AppConfigMaintenance(
    startsAt: AppConfigMaintenance._read_startsAt(json['starts_at']),
    endsAt: AppConfigMaintenance._read_endsAt(json['ends_at']),
    additionalProperties:
        AppConfigMaintenance._extras(json, 'additionalProperties') == null
        ? const {}
        : AppConfigMaintenance._readExtras(
            AppConfigMaintenance._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AppConfigMaintenanceToJson(
  AppConfigMaintenance instance,
) => <String, dynamic>{
  'starts_at': ?AppConfigMaintenance._write_startsAt(instance.startsAt),
  'ends_at': ?AppConfigMaintenance._write_endsAt(instance.endsAt),
};
