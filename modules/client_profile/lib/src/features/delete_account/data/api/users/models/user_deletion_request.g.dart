// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_deletion_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDeletionRequest _$UserDeletionRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['confirmed', 'reason'],
    requiredKeys: const ['confirmed', 'reason'],
    disallowNullValues: const ['confirmed', 'reason'],
  );
  return UserDeletionRequest(
    confirmed: UserDeletionRequest._read_confirmed(json['confirmed']),
    reason: UserDeletionRequest._read_reason(json['reason']),
  );
}

Map<String, dynamic> _$UserDeletionRequestToJson(
  UserDeletionRequest instance,
) => <String, dynamic>{
  'confirmed': ?UserDeletionRequest._write_confirmed(instance.confirmed),
  'reason': ?UserDeletionRequest._write_reason(instance.reason),
};
