// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'media_alt_text_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaAltTextRequest _$MediaAltTextRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['alt_text']);
  return MediaAltTextRequest(
    altText: json['alt_text'] as String?,
    additionalProperties:
        MediaAltTextRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaAltTextRequest._readExtras(
            MediaAltTextRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaAltTextRequestToJson(
  MediaAltTextRequest instance,
) => <String, dynamic>{'alt_text': instance.altText};
