// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_public_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPublicProfileResponse _$UserPublicProfileResponseFromJson(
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
      'is_commercial',
      'stats',
    ],
    disallowNullValues: const [
      'user_id',
      'display_name',
      'interests',
      'spoken_languages',
      'city',
      'months_on_platform',
      'is_commercial',
      'stats',
    ],
  );
  return UserPublicProfileResponse(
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
    spokenLanguages: (json['spoken_languages'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    city: CatalogItem.fromJson(json['city'] as Map<String, dynamic>),
    monthsOnPlatform: UserPublicProfileResponse._read_monthsOnPlatform(
      json['months_on_platform'],
    ),
    isCommercial: json['is_commercial'] as bool,
    stats: UserProfileStats.fromJson(json['stats'] as Map<String, dynamic>),
    additionalProperties:
        UserPublicProfileResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserPublicProfileResponse._readExtras(
            UserPublicProfileResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserPublicProfileResponseToJson(
  UserPublicProfileResponse instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'display_name': instance.displayName,
  'avatar': instance.avatar?.toJson(),
  'cover': instance.cover?.toJson(),
  'interests': instance.interests.map((e) => e.toJson()).toList(),
  'spoken_languages': instance.spokenLanguages,
  'city': instance.city.toJson(),
  'months_on_platform': ?UserPublicProfileResponse._write_monthsOnPlatform(
    instance.monthsOnPlatform,
  ),
  'is_commercial': instance.isCommercial,
  'stats': instance.stats.toJson(),
};
