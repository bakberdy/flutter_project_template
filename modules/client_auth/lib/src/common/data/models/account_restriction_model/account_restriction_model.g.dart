// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'account_restriction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountRestrictionModel _$AccountRestrictionModelFromJson(
  Map<String, dynamic> json,
) => AccountRestrictionModel(
  status: const _RestrictionStatusConverter().fromJson(
    json['status'] as String,
  ),
  reason: json['reason'] as String?,
  blockedUntil: json['blocked_until'] == null
      ? null
      : DateTime.parse(json['blocked_until'] as String),
);

Map<String, dynamic> _$AccountRestrictionModelToJson(
  AccountRestrictionModel instance,
) => <String, dynamic>{
  'status': const _RestrictionStatusConverter().toJson(instance.status),
  'reason': instance.reason,
  'blocked_until': instance.blockedUntil?.toIso8601String(),
};
