// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_translation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentTranslationModel _$LegalDocumentTranslationModelFromJson(
  Map<String, dynamic> json,
) => LegalDocumentTranslationModel(
  language: json['language'] as String,
  documentId: json['document_id'] as String,
);

Map<String, dynamic> _$LegalDocumentTranslationModelToJson(
  LegalDocumentTranslationModel instance,
) => <String, dynamic>{
  'language': instance.language,
  'document_id': instance.documentId,
};
