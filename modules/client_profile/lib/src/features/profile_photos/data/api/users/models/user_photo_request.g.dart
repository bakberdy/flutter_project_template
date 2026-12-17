// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_photo_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPhotoRequest _$UserPhotoRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['media_id'],
    disallowNullValues: const ['media_id'],
  );
  return UserPhotoRequest(
    mediaId: json['media_id'] as String,
    additionalProperties:
        UserPhotoRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : UserPhotoRequest._readExtras(
            UserPhotoRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserPhotoRequestToJson(UserPhotoRequest instance) =>
    <String, dynamic>{'media_id': instance.mediaId};
