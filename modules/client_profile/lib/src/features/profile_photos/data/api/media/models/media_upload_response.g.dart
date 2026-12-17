// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'media_upload_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaUploadResponse _$MediaUploadResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'media_id',
      'upload_url',
      'upload_method',
      'upload_headers',
      'upload_expires_at',
    ],
    disallowNullValues: const [
      'media_id',
      'upload_url',
      'upload_method',
      'upload_headers',
      'upload_expires_at',
    ],
  );
  return MediaUploadResponse(
    mediaId: json['media_id'] as String,
    uploadUrl: json['upload_url'] as String,
    uploadMethod: MediaUploadResponse._read_uploadMethod(json['upload_method']),
    uploadHeaders: Map<String, String>.from(json['upload_headers'] as Map),
    uploadExpiresAt: MediaUploadResponse._read_uploadExpiresAt(
      json['upload_expires_at'],
    ),
    additionalProperties:
        MediaUploadResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaUploadResponse._readExtras(
            MediaUploadResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaUploadResponseToJson(
  MediaUploadResponse instance,
) => <String, dynamic>{
  'media_id': instance.mediaId,
  'upload_url': instance.uploadUrl,
  'upload_method': ?MediaUploadResponse._write_uploadMethod(
    instance.uploadMethod,
  ),
  'upload_headers': instance.uploadHeaders,
  'upload_expires_at': ?MediaUploadResponse._write_uploadExpiresAt(
    instance.uploadExpiresAt,
  ),
};
