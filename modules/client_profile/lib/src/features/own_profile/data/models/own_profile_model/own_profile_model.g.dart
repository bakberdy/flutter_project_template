// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'own_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OwnProfileModel _$OwnProfileModelFromJson(Map<String, dynamic> json) =>
    OwnProfileModel(
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      phoneNumber: json['phone_number'] as String?,
      linkedProvider: $enumDecodeNullable(
        _$LinkedProviderEnumMap,
        json['linked_provider'],
      ),
    );

Map<String, dynamic> _$OwnProfileModelToJson(OwnProfileModel instance) =>
    <String, dynamic>{
      'display_name': instance.displayName,
      'avatar_url': instance.avatarUrl,
      'phone_number': instance.phoneNumber,
      'linked_provider': _$LinkedProviderEnumMap[instance.linkedProvider],
    };

const _$LinkedProviderEnumMap = {
  LinkedProvider.apple: 'apple',
  LinkedProvider.google: 'google',
};
