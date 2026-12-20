// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'consent_document_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsentDocumentModel _$ConsentDocumentModelFromJson(
  Map<String, dynamic> json,
) => ConsentDocumentModel(
  id: json['id'] as String,
  title: json['title'] as String,
  version: json['version'] as String,
  isRequired: json['is_required'] as bool,
);

Map<String, dynamic> _$ConsentDocumentModelToJson(
  ConsentDocumentModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'version': instance.version,
  'is_required': instance.isRequired,
};
