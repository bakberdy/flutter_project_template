// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'media_object_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaObjectResponse _$MediaObjectResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'media_id',
      'purpose',
      'status',
      'rejection_reason',
      'visibility',
      'image',
      'created_at',
    ],
    disallowNullValues: const [
      'media_id',
      'purpose',
      'status',
      'visibility',
      'created_at',
    ],
  );
  return MediaObjectResponse(
    mediaId: json['media_id'] as String,
    purpose: MediaObjectResponse._read_purpose(json['purpose']),
    status: MediaObjectResponse._read_status(json['status']),
    rejectionReason: MediaObjectResponse._read_rejectionReason(
      json['rejection_reason'],
    ),
    visibility: MediaObjectResponse._read_visibility(json['visibility']),
    image: json['image'] == null
        ? null
        : MediaImage.fromJson(json['image'] as Map<String, dynamic>),
    createdAt: MediaObjectResponse._read_createdAt(json['created_at']),
    additionalProperties:
        MediaObjectResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaObjectResponse._readExtras(
            MediaObjectResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaObjectResponseToJson(
  MediaObjectResponse instance,
) => <String, dynamic>{
  'media_id': instance.mediaId,
  'purpose': ?MediaObjectResponse._write_purpose(instance.purpose),
  'status': ?MediaObjectResponse._write_status(instance.status),
  'rejection_reason': MediaObjectResponse._write_rejectionReason(
    instance.rejectionReason,
  ),
  'visibility': ?MediaObjectResponse._write_visibility(instance.visibility),
  'image': instance.image?.toJson(),
  'created_at': ?MediaObjectResponse._write_createdAt(instance.createdAt),
};
