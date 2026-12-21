// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentSummaryModel _$LegalDocumentSummaryModelFromJson(
  Map<String, dynamic> json,
) => LegalDocumentSummaryModel(
  code: json['code'] as String,
  version: json['version'] as String,
  title: json['title'] as String,
  effectiveAt: DateTime.parse(json['effective_at'] as String),
);

Map<String, dynamic> _$LegalDocumentSummaryModelToJson(
  LegalDocumentSummaryModel instance,
) => <String, dynamic>{
  'code': instance.code,
  'version': instance.version,
  'title': instance.title,
  'effective_at': instance.effectiveAt.toIso8601String(),
};
