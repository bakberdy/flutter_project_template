// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'keycloak_token_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KeycloakTokenModel _$KeycloakTokenModelFromJson(Map<String, dynamic> json) =>
    KeycloakTokenModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
    );

Map<String, dynamic> _$KeycloakTokenModelToJson(KeycloakTokenModel instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
    };
