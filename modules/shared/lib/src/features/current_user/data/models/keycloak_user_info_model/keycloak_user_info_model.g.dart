// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'keycloak_user_info_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KeycloakUserInfoModel _$KeycloakUserInfoModelFromJson(
  Map<String, dynamic> json,
) => KeycloakUserInfoModel(
  id: json['sub'] as String,
  email: json['email'] as String? ?? '',
  displayName: json['name'] as String?,
  isVerified: json['phone_number_verified'] as bool? ?? false,
  createdAt: KeycloakUserInfoModel._fromMillis(json['created_at'] as num?),
);

Map<String, dynamic> _$KeycloakUserInfoModelToJson(
  KeycloakUserInfoModel instance,
) => <String, dynamic>{
  'email': instance.email,
  'sub': instance.id,
  'name': instance.displayName,
  'phone_number_verified': instance.isVerified,
  'created_at': KeycloakUserInfoModel._toMillis(instance.createdAt),
};
