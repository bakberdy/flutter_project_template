// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentSummaryModel _$LegalDocumentSummaryModelFromJson(
  Map<String, dynamic> json,
) => LegalDocumentSummaryModel(
  documentId: json['document_id'] as String,
  documentType: json['document_type'] as String,
  version: json['version'] as String,
  title: json['title'] as String,
  effectiveAt: DateTime.parse(json['effective_at'] as String),
  upcoming:
      _$JsonConverterFromJson<Map<String, dynamic>, LegalDocumentUpcoming>(
        json['upcoming'],
        const LegalDocumentUpcomingConverter().fromJson,
      ),
);

Map<String, dynamic> _$LegalDocumentSummaryModelToJson(
  LegalDocumentSummaryModel instance,
) => <String, dynamic>{
  'document_id': instance.documentId,
  'document_type': instance.documentType,
  'version': instance.version,
  'title': instance.title,
  'effective_at': instance.effectiveAt.toIso8601String(),
  'upcoming':
      _$JsonConverterToJson<Map<String, dynamic>, LegalDocumentUpcoming>(
        instance.upcoming,
        const LegalDocumentUpcomingConverter().toJson,
      ),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
