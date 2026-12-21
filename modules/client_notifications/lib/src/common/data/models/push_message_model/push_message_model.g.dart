// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'push_message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PushMessageModel _$PushMessageModelFromJson(Map<String, dynamic> json) =>
    PushMessageModel(
      kindKey: json['kind'] as String?,
      targetType: json['target_type'] as String?,
      targetValue: json['target_value'] as String?,
      notificationId: json['notification_id'] as String?,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );

Map<String, dynamic> _$PushMessageModelToJson(PushMessageModel instance) =>
    <String, dynamic>{
      'notification_id': instance.notificationId,
      'title': instance.title,
      'body': instance.body,
      'kind': instance.kindKey,
      'target_type': instance.targetType,
      'target_value': instance.targetValue,
    };
