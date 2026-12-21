// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'consent_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsentModel _$ConsentModelFromJson(Map<String, dynamic> json) => ConsentModel(
  code: json['code'] as String,
  version: json['version'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  granted: json['granted'] as bool,
  withdrawable: json['withdrawable'] as bool? ?? true,
  resetForNewText: json['reset_for_new_text'] as bool? ?? false,
);

Map<String, dynamic> _$ConsentModelToJson(ConsentModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'version': instance.version,
      'title': instance.title,
      'description': instance.description,
      'granted': instance.granted,
      'withdrawable': instance.withdrawable,
      'reset_for_new_text': instance.resetForNewText,
    };
