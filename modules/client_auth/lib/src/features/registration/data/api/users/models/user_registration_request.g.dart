// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_registration_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRegistrationRequest _$UserRegistrationRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'registration_token',
      'consents',
      'display_name',
      'device',
    ],
    requiredKeys: const [
      'registration_token',
      'consents',
      'display_name',
      'device',
    ],
    disallowNullValues: const [
      'registration_token',
      'consents',
      'display_name',
      'device',
    ],
  );
  return UserRegistrationRequest(
    registrationToken: json['registration_token'] as String,
    consents: UserRegistrationConsents.fromJson(
      json['consents'] as Map<String, dynamic>,
    ),
    displayName: json['display_name'] as String,
    device: UserRegistrationDevice.fromJson(
      json['device'] as Map<String, dynamic>,
    ),
  );
}

Map<String, dynamic> _$UserRegistrationRequestToJson(
  UserRegistrationRequest instance,
) => <String, dynamic>{
  'registration_token': instance.registrationToken,
  'consents': instance.consents.toJson(),
  'display_name': instance.displayName,
  'device': instance.device.toJson(),
};
