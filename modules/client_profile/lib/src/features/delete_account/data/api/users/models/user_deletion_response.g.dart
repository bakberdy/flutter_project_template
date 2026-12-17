// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_deletion_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDeletionResponse _$UserDeletionResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['status', 'requested_at', 'deletion_due_on'],
    disallowNullValues: const ['status', 'requested_at', 'deletion_due_on'],
  );
  return UserDeletionResponse(
    status: UserDeletionResponse._read_status(json['status']),
    requestedAt: UserDeletionResponse._read_requestedAt(json['requested_at']),
    deletionDueOn: json['deletion_due_on'] as String,
    additionalProperties:
        UserDeletionResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserDeletionResponse._readExtras(
            UserDeletionResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserDeletionResponseToJson(
  UserDeletionResponse instance,
) => <String, dynamic>{
  'status': ?UserDeletionResponse._write_status(instance.status),
  'requested_at': ?UserDeletionResponse._write_requestedAt(
    instance.requestedAt,
  ),
  'deletion_due_on': instance.deletionDueOn,
};
