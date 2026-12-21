// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'legal_document_text_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalDocumentTextModel _$LegalDocumentTextModelFromJson(
  Map<String, dynamic> json,
) => LegalDocumentTextModel(
  title: json['title'] as String,
  summary: json['summary'] as String,
  body: json['body'] as String,
);

Map<String, dynamic> _$LegalDocumentTextModelToJson(
  LegalDocumentTextModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'summary': instance.summary,
  'body': instance.body,
};
