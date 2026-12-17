// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_own_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserOwnProfileResponse _$UserOwnProfileResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'user_id',
      'display_name',
      'avatar',
      'cover',
      'interests',
      'spoken_languages',
      'city',
      'months_on_platform',
      'commercial',
      'gender',
      'stats',
      'reliability',
    ],
    disallowNullValues: const [
      'user_id',
      'display_name',
      'interests',
      'spoken_languages',
      'city',
      'months_on_platform',
      'commercial',
      'stats',
      'reliability',
    ],
  );
  return UserOwnProfileResponse(
    userId: json['user_id'] as String,
    displayName: json['display_name'] as String,
    avatar: json['avatar'] == null
        ? null
        : MediaImage.fromJson(json['avatar'] as Map<String, dynamic>),
    cover: json['cover'] == null
        ? null
        : MediaImage.fromJson(json['cover'] as Map<String, dynamic>),
    interests: (json['interests'] as List<dynamic>)
        .map((e) => CatalogItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    spokenLanguages: UserOwnProfileResponse._read_spokenLanguages(
      json['spoken_languages'],
    ),
    city: CatalogItem.fromJson(json['city'] as Map<String, dynamic>),
    monthsOnPlatform: UserOwnProfileResponse._read_monthsOnPlatform(
      json['months_on_platform'],
    ),
    commercial: UserCommercialState.fromJson(
      json['commercial'] as Map<String, dynamic>,
    ),
    gender: UserOwnProfileResponse._read_gender(json['gender']),
    stats: UserProfileStats.fromJson(json['stats'] as Map<String, dynamic>),
    reliability: UserReliability.fromJson(
      json['reliability'] as Map<String, dynamic>,
    ),
    additionalProperties:
        UserOwnProfileResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserOwnProfileResponse._readExtras(
            UserOwnProfileResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserOwnProfileResponseToJson(
  UserOwnProfileResponse instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'display_name': instance.displayName,
  'avatar': instance.avatar?.toJson(),
  'cover': instance.cover?.toJson(),
  'interests': instance.interests.map((e) => e.toJson()).toList(),
  'spoken_languages': ?UserOwnProfileResponse._write_spokenLanguages(
    instance.spokenLanguages,
  ),
  'city': instance.city.toJson(),
  'months_on_platform': ?UserOwnProfileResponse._write_monthsOnPlatform(
    instance.monthsOnPlatform,
  ),
  'commercial': instance.commercial.toJson(),
  'gender': UserOwnProfileResponse._write_gender(instance.gender),
  'stats': instance.stats.toJson(),
  'reliability': instance.reliability.toJson(),
};
