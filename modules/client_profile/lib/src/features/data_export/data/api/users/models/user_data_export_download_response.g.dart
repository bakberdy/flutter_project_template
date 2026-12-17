// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_data_export_download_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDataExportDownloadResponse _$UserDataExportDownloadResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['url', 'url_expires_at', 'size_bytes'],
    disallowNullValues: const ['url', 'url_expires_at', 'size_bytes'],
  );
  return UserDataExportDownloadResponse(
    url: json['url'] as String,
    urlExpiresAt: UserDataExportDownloadResponse._read_urlExpiresAt(
      json['url_expires_at'],
    ),
    sizeBytes: UserDataExportDownloadResponse._read_sizeBytes(
      json['size_bytes'],
    ),
    additionalProperties:
        UserDataExportDownloadResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : UserDataExportDownloadResponse._readExtras(
            UserDataExportDownloadResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$UserDataExportDownloadResponseToJson(
  UserDataExportDownloadResponse instance,
) => <String, dynamic>{
  'url': instance.url,
  'url_expires_at': ?UserDataExportDownloadResponse._write_urlExpiresAt(
    instance.urlExpiresAt,
  ),
  'size_bytes': ?UserDataExportDownloadResponse._write_sizeBytes(
    instance.sizeBytes,
  ),
};
