// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_data_export_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDataExportResponse _$UserDataExportResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'export_id',
      'status',
      'requested_at',
      'due_on',
      'ready_at',
      'link_expires_at',
      'next_request_available_at',
    ],
    disallowNullValues: const [
      'export_id',
      'status',
      'requested_at',
      'due_on',
      'next_request_available_at',
    ],
  );
  return UserDataExportResponse(
    exportId: json['export_id'] as String,
    status: UserDataExportResponse._read_status(json['status']),
    requestedAt: UserDataExportResponse._read_requestedAt(json['requested_at']),
    dueOn: json['due_on'] as String,
    readyAt: UserDataExportResponse._read_readyAt(json['ready_at']),
    linkExpiresAt: UserDataExportResponse._read_linkExpiresAt(
      json['link_expires_at'],
    ),
    nextRequestAvailableAt: UserDataExportResponse._read_nextRequestAvailableAt(
      json['next_request_available_at'],
    ),
    additionalProperties:
        UserDataExportResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserDataExportResponse._readExtras(
            UserDataExportResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserDataExportResponseToJson(
  UserDataExportResponse instance,
) => <String, dynamic>{
  'export_id': instance.exportId,
  'status': ?UserDataExportResponse._write_status(instance.status),
  'requested_at': ?UserDataExportResponse._write_requestedAt(
    instance.requestedAt,
  ),
  'due_on': instance.dueOn,
  'ready_at': UserDataExportResponse._write_readyAt(instance.readyAt),
  'link_expires_at': UserDataExportResponse._write_linkExpiresAt(
    instance.linkExpiresAt,
  ),
  'next_request_available_at':
      ?UserDataExportResponse._write_nextRequestAvailableAt(
        instance.nextRequestAvailableAt,
      ),
};
