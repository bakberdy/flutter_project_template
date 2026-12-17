// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_account_restriction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthAccountRestriction _$AuthAccountRestrictionFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'status',
      'blocked_until',
      'status_reason',
      'appeal_case_id',
    ],
    requiredKeys: const [
      'status',
      'blocked_until',
      'status_reason',
      'appeal_case_id',
    ],
    disallowNullValues: const ['status', 'status_reason'],
  );
  return AuthAccountRestriction(
    status: AuthAccountRestriction._read_status(json['status']),
    blockedUntil: AuthAccountRestriction._read_blockedUntil(
      json['blocked_until'],
    ),
    statusReason: json['status_reason'] as String,
    appealCaseId: json['appeal_case_id'] as String?,
  );
}

Map<String, dynamic> _$AuthAccountRestrictionToJson(
  AuthAccountRestriction instance,
) => <String, dynamic>{
  'status': ?AuthAccountRestriction._write_status(instance.status),
  'blocked_until': AuthAccountRestriction._write_blockedUntil(
    instance.blockedUntil,
  ),
  'status_reason': instance.statusReason,
  'appeal_case_id': instance.appealCaseId,
};
