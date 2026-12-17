// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_profile_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileUpdateRequest _$UserProfileUpdateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'display_name',
      'interest_ids',
      'spoken_languages',
      'city_id',
    ],
    disallowNullValues: const [
      'display_name',
      'interest_ids',
      'spoken_languages',
      'city_id',
    ],
  );
  return UserProfileUpdateRequest(
    displayName: json['display_name'] as String?,
    interestIds: (json['interest_ids'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    spokenLanguages: (json['spoken_languages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    cityId: json['city_id'] as String?,
  );
}

Map<String, dynamic> _$UserProfileUpdateRequestToJson(
  UserProfileUpdateRequest instance,
) => <String, dynamic>{
  'display_name': ?instance.displayName,
  'interest_ids': ?instance.interestIds,
  'spoken_languages': ?instance.spokenLanguages,
  'city_id': ?instance.cityId,
};
