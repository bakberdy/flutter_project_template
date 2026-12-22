// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'account_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountModel _$AccountModelFromJson(Map<String, dynamic> json) => AccountModel(
  id: json['id'] as String,
  status: $enumDecode(_$UserStatusEnumMap, json['status']),
  isVerified: json['is_verified'] as bool,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  email: json['email'] as String? ?? '',
  displayName: json['display_name'] as String?,
);

Map<String, dynamic> _$AccountModelToJson(AccountModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'status': _$UserStatusEnumMap[instance.status]!,
      'is_verified': instance.isVerified,
      'created_at': instance.createdAt?.toIso8601String(),
      'display_name': instance.displayName,
    };

const _$UserStatusEnumMap = {
  UserStatus.active: 'active',
  UserStatus.suspended: 'suspended',
  UserStatus.banned: 'banned',
  UserStatus.deletionRequested: 'deletion_requested',
  UserStatus.deleted: 'deleted',
};
