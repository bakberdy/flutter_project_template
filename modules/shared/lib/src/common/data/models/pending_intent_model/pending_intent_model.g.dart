// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'pending_intent_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingIntentModel _$PendingIntentModelFromJson(Map<String, dynamic> json) =>
    PendingIntentModel(
      kind: json['kind'] as String,
      savedAt: DateTime.parse(json['saved_at'] as String),
      tab: $enumDecodeNullable(_$ClientMainTabEnumMap, json['tab']),
      type: json['type'] as String?,
      argument: json['argument'] as String?,
    );

Map<String, dynamic> _$PendingIntentModelToJson(PendingIntentModel instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'saved_at': instance.savedAt.toIso8601String(),
      'tab': _$ClientMainTabEnumMap[instance.tab],
      'type': instance.type,
      'argument': instance.argument,
    };

const _$ClientMainTabEnumMap = {
  ClientMainTab.home: 'home',
  ClientMainTab.notifications: 'notifications',
  ClientMainTab.profile: 'profile',
};
