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
    requiredKeys: const ['display_name'],
    disallowNullValues: const ['display_name'],
  );
  return UserOwnProfileResponse(
    displayName: json['display_name'] as String,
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
) => <String, dynamic>{'display_name': instance.displayName};
