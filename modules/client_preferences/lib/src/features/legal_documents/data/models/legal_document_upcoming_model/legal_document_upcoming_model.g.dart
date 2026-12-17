// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_upcoming_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentUpcomingModel _$LegalDocumentUpcomingModelFromJson(
  Map<String, dynamic> json,
) => LegalDocumentUpcomingModel(
  documentId: json['document_id'] as String,
  version: json['version'] as String,
  effectiveAt: DateTime.parse(json['effective_at'] as String),
);

Map<String, dynamic> _$LegalDocumentUpcomingModelToJson(
  LegalDocumentUpcomingModel instance,
) => <String, dynamic>{
  'document_id': instance.documentId,
  'version': instance.version,
  'effective_at': instance.effectiveAt.toIso8601String(),
};
