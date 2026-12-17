// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_deletion_preview_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDeletionPreviewResponse _$UserDeletionPreviewResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['erasure_working_days'],
    disallowNullValues: const ['erasure_working_days'],
  );
  return UserDeletionPreviewResponse(
    erasureWorkingDays: UserDeletionPreviewResponse._read_erasureWorkingDays(
      json['erasure_working_days'],
    ),
    additionalProperties:
        UserDeletionPreviewResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : UserDeletionPreviewResponse._readExtras(
            UserDeletionPreviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserDeletionPreviewResponseToJson(
  UserDeletionPreviewResponse instance,
) => <String, dynamic>{
  'erasure_working_days':
      ?UserDeletionPreviewResponse._write_erasureWorkingDays(
        instance.erasureWorkingDays,
      ),
};
