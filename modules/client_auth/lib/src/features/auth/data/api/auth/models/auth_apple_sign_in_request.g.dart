// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_apple_sign_in_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthAppleSignInRequest _$AuthAppleSignInRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['identity_token', 'nonce', 'device'],
    requiredKeys: const ['identity_token', 'nonce', 'device'],
    disallowNullValues: const ['identity_token', 'nonce', 'device'],
  );
  return AuthAppleSignInRequest(
    identityToken: json['identity_token'] as String,
    nonce: json['nonce'] as String,
    device: AuthDeviceInfo.fromJson(json['device'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AuthAppleSignInRequestToJson(
  AuthAppleSignInRequest instance,
) => <String, dynamic>{
  'identity_token': instance.identityToken,
  'nonce': instance.nonce,
  'device': instance.device.toJson(),
};
