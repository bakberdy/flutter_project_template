// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'app_version_gate_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppVersionGateModel _$AppVersionGateModelFromJson(Map<String, dynamic> json) =>
    AppVersionGateModel(
      kind: const _KindConverter().fromJson(json['kind'] as String),
      latestVersion: json['latest_version'] as String,
      storeUrl: json['store_url'] as String?,
    );

Map<String, dynamic> _$AppVersionGateModelToJson(
  AppVersionGateModel instance,
) => <String, dynamic>{
  'kind': const _KindConverter().toJson(instance.kind),
  'latest_version': instance.latestVersion,
  'store_url': instance.storeUrl,
};
