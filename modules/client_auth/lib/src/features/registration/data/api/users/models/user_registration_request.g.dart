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
      'date_of_birth',
      'display_name',
      'interest_ids',
      'city_id',
      'device',
    ],
    requiredKeys: const [
      'registration_token',
      'consents',
      'date_of_birth',
      'display_name',
      'interest_ids',
      'city_id',
      'device',
    ],
    disallowNullValues: const [
      'registration_token',
      'consents',
      'date_of_birth',
      'display_name',
      'interest_ids',
      'city_id',
      'device',
    ],
  );
  return UserRegistrationRequest(
    registrationToken: json['registration_token'] as String,
    consents: UserRegistrationConsents.fromJson(
      json['consents'] as Map<String, dynamic>,
    ),
    dateOfBirth: json['date_of_birth'] as String,
    displayName: json['display_name'] as String,
    interestIds: (json['interest_ids'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    cityId: json['city_id'] as String,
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
  'date_of_birth': instance.dateOfBirth,
  'display_name': instance.displayName,
  'interest_ids': instance.interestIds,
  'city_id': instance.cityId,
  'device': instance.device.toJson(),
};
