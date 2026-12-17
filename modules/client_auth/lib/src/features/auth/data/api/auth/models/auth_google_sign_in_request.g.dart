// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_google_sign_in_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthGoogleSignInRequest _$AuthGoogleSignInRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['id_token', 'device'],
    requiredKeys: const ['id_token', 'device'],
    disallowNullValues: const ['id_token', 'device'],
  );
  return AuthGoogleSignInRequest(
    idToken: json['id_token'] as String,
    device: AuthDeviceInfo.fromJson(json['device'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AuthGoogleSignInRequestToJson(
  AuthGoogleSignInRequest instance,
) => <String, dynamic>{
  'id_token': instance.idToken,
  'device': instance.device.toJson(),
};
