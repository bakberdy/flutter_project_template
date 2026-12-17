// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'media_upload_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaUploadRequest _$MediaUploadRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['purpose', 'content_type', 'size_bytes'],
    disallowNullValues: const ['purpose', 'content_type', 'size_bytes'],
  );
  return MediaUploadRequest(
    purpose: MediaUploadRequest._read_purpose(json['purpose']),
    contentType: MediaUploadRequest._read_contentType(json['content_type']),
    sizeBytes: MediaUploadRequest._read_sizeBytes(json['size_bytes']),
    additionalProperties:
        MediaUploadRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaUploadRequest._readExtras(
            MediaUploadRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaUploadRequestToJson(
  MediaUploadRequest instance,
) => <String, dynamic>{
  'purpose': ?MediaUploadRequest._write_purpose(instance.purpose),
  'content_type': ?MediaUploadRequest._write_contentType(instance.contentType),
  'size_bytes': ?MediaUploadRequest._write_sizeBytes(instance.sizeBytes),
};
