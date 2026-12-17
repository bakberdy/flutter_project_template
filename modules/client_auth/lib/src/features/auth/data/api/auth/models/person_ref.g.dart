// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'person_ref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonRef _$PersonRefFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['user_id', 'display_name', 'avatar', 'is_deleted'],
    requiredKeys: const ['user_id', 'display_name', 'avatar', 'is_deleted'],
    disallowNullValues: const ['user_id', 'display_name', 'is_deleted'],
  );
  return PersonRef(
    userId: json['user_id'] as String,
    displayName: json['display_name'] as String,
    avatar: json['avatar'] == null
        ? null
        : MediaImage.fromJson(json['avatar'] as Map<String, dynamic>),
    isDeleted: json['is_deleted'] as bool,
  );
}

Map<String, dynamic> _$PersonRefToJson(PersonRef instance) => <String, dynamic>{
  'user_id': instance.userId,
  'display_name': instance.displayName,
  'avatar': instance.avatar?.toJson(),
  'is_deleted': instance.isDeleted,
};
