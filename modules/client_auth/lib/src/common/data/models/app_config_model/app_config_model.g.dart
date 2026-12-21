// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'app_config_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfigModel _$AppConfigModelFromJson(Map<String, dynamic> json) =>
    AppConfigModel(
      versionGate: json['version_gate'] == null
          ? null
          : AppVersionGateModel.fromJson(
              json['version_gate'] as Map<String, dynamic>,
            ),
      maintenance: json['maintenance'] == null
          ? null
          : MaintenanceWindowModel.fromJson(
              json['maintenance'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$AppConfigModelToJson(AppConfigModel instance) =>
    <String, dynamic>{
      'version_gate': instance.versionGate?.toJson(),
      'maintenance': instance.maintenance?.toJson(),
    };
