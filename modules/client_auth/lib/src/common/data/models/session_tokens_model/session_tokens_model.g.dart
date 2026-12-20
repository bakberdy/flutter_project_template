// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'session_tokens_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionTokensModel _$SessionTokensModelFromJson(Map<String, dynamic> json) =>
    SessionTokensModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
    );

Map<String, dynamic> _$SessionTokensModelToJson(SessionTokensModel instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
    };
