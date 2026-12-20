// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'notification_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPageModel _$NotificationPageModelFromJson(
  Map<String, dynamic> json,
) => NotificationPageModel(
  items: (json['items'] as List<dynamic>)
      .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$NotificationPageModelToJson(
  NotificationPageModel instance,
) => <String, dynamic>{
  'next_cursor': instance.nextCursor,
  'items': instance.items.map((e) => e.toJson()).toList(),
};
