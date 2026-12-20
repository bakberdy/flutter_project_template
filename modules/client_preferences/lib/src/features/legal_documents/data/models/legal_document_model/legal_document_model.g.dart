// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentModel _$LegalDocumentModelFromJson(Map<String, dynamic> json) =>
    LegalDocumentModel(
      code: json['code'] as String,
      version: json['version'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      body: json['body'] as String,
      effectiveAt: DateTime.parse(json['effective_at'] as String),
    );

Map<String, dynamic> _$LegalDocumentModelToJson(LegalDocumentModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'version': instance.version,
      'title': instance.title,
      'summary': instance.summary,
      'body': instance.body,
      'effective_at': instance.effectiveAt.toIso8601String(),
    };
