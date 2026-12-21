// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'data_export_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataExportModel _$DataExportModelFromJson(Map<String, dynamic> json) =>
    DataExportModel(
      id: json['id'] as String,
      status: $enumDecode(_$DataExportStatusEnumMap, json['status']),
      requestedAt: DateTime.parse(json['requested_at'] as String),
      dueOn: DateTime.parse(json['due_on'] as String),
      nextRequestAvailableAt: DateTime.parse(
        json['next_request_available_at'] as String,
      ),
      readyAt: json['ready_at'] == null
          ? null
          : DateTime.parse(json['ready_at'] as String),
      linkExpiresAt: json['link_expires_at'] == null
          ? null
          : DateTime.parse(json['link_expires_at'] as String),
    );

Map<String, dynamic> _$DataExportModelToJson(DataExportModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$DataExportStatusEnumMap[instance.status]!,
      'requested_at': instance.requestedAt.toIso8601String(),
      'due_on': instance.dueOn.toIso8601String(),
      'next_request_available_at': instance.nextRequestAvailableAt
          .toIso8601String(),
      'ready_at': instance.readyAt?.toIso8601String(),
      'link_expires_at': instance.linkExpiresAt?.toIso8601String(),
    };

const _$DataExportStatusEnumMap = {
  DataExportStatus.preparing: 'preparing',
  DataExportStatus.ready: 'ready',
  DataExportStatus.expired: 'expired',
};
