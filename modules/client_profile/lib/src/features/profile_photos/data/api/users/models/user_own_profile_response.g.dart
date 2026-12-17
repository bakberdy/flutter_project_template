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
    requiredKeys: const ['user_id', 'display_name', 'avatar'],
    disallowNullValues: const ['user_id', 'display_name'],
  );
  return UserOwnProfileResponse(
    userId: json['user_id'] as String,
    displayName: json['display_name'] as String,
    avatar: json['avatar'] == null
        ? null
        : MediaImage.fromJson(json['avatar'] as Map<String, dynamic>),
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
};
