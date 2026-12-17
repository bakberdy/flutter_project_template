// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'media_image.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaImage _$MediaImageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['media_id', 'url', 'alt_text', 'width', 'height'],
    disallowNullValues: const ['media_id', 'url', 'width', 'height'],
  );
  return MediaImage(
    mediaId: json['media_id'] as String,
    url: json['url'] as String,
    altText: json['alt_text'] as String?,
    width: MediaImage._read_width(json['width']),
    height: MediaImage._read_height(json['height']),
    additionalProperties:
        MediaImage._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaImage._readExtras(
            MediaImage._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaImageToJson(MediaImage instance) =>
    <String, dynamic>{
      'media_id': instance.mediaId,
      'url': instance.url,
      'alt_text': instance.altText,
      'width': ?MediaImage._write_width(instance.width),
      'height': ?MediaImage._write_height(instance.height),
    };
