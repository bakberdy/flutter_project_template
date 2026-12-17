// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_confirm_link_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthConfirmLinkRequest _$AuthConfirmLinkRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['link_token', 'device'],
    requiredKeys: const ['link_token', 'device'],
    disallowNullValues: const ['link_token', 'device'],
  );
  return AuthConfirmLinkRequest(
    linkToken: json['link_token'] as String,
    device: AuthDeviceInfo.fromJson(json['device'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$AuthConfirmLinkRequestToJson(
  AuthConfirmLinkRequest instance,
) => <String, dynamic>{
  'link_token': instance.linkToken,
  'device': instance.device.toJson(),
};
