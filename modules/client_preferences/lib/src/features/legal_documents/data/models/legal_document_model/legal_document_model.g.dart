// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentModel _$LegalDocumentModelFromJson(Map<String, dynamic> json) =>
    LegalDocumentModel(
      documentId: json['document_id'] as String,
      documentType: json['document_type'] as String,
      language: json['language'] as String,
      version: json['version'] as String,
      status: json['status'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      body: json['body'] as String,
      effectiveAt: DateTime.parse(json['effective_at'] as String),
      translations: (json['translations'] as List<dynamic>)
          .map(
            (e) => const LegalDocumentTranslationConverter().fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$LegalDocumentModelToJson(LegalDocumentModel instance) =>
    <String, dynamic>{
      'document_id': instance.documentId,
      'document_type': instance.documentType,
      'language': instance.language,
      'version': instance.version,
      'status': instance.status,
      'title': instance.title,
      'summary': instance.summary,
      'body': instance.body,
      'effective_at': instance.effectiveAt.toIso8601String(),
      'translations': instance.translations
          .map(const LegalDocumentTranslationConverter().toJson)
          .toList(),
    };
