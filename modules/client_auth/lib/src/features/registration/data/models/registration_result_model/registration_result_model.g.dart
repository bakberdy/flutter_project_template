// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'registration_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegistrationResultModel _$RegistrationResultModelFromJson(
  Map<String, dynamic> json,
) => RegistrationResultModel(
  userId: json['user_id'] as String,
  tokens: SessionTokensModel.fromJson(json['tokens'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RegistrationResultModelToJson(
  RegistrationResultModel instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'tokens': instance.tokens.toJson(),
};
