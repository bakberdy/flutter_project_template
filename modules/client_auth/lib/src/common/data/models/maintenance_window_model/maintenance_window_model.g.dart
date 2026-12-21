// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'maintenance_window_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaintenanceWindowModel _$MaintenanceWindowModelFromJson(
  Map<String, dynamic> json,
) => MaintenanceWindowModel(
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
);

Map<String, dynamic> _$MaintenanceWindowModelToJson(
  MaintenanceWindowModel instance,
) => <String, dynamic>{
  'starts_at': instance.startsAt.toIso8601String(),
  'ends_at': instance.endsAt.toIso8601String(),
};
