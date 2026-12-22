// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'keycloak_server_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KeycloakServerModel _$KeycloakServerModelFromJson(Map<String, dynamic> json) =>
    KeycloakServerModel(
      issuer: json['issuer'] as String,
      authorizationEndpoint: json['authorization_endpoint'] as String,
      tokenEndpoint: json['token_endpoint'] as String,
      userinfoEndpoint: json['userinfo_endpoint'] as String,
      endSessionEndpoint: json['end_session_endpoint'] as String,
    );

Map<String, dynamic> _$KeycloakServerModelToJson(
  KeycloakServerModel instance,
) => <String, dynamic>{
  'issuer': instance.issuer,
  'authorization_endpoint': instance.authorizationEndpoint,
  'token_endpoint': instance.tokenEndpoint,
  'userinfo_endpoint': instance.userinfoEndpoint,
  'end_session_endpoint': instance.endSessionEndpoint,
};
