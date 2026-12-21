// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'deletion_requested_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeletionRequestedModel _$DeletionRequestedModelFromJson(
  Map<String, dynamic> json,
) => DeletionRequestedModel(dueOn: DateTime.parse(json['due_on'] as String));

Map<String, dynamic> _$DeletionRequestedModelToJson(
  DeletionRequestedModel instance,
) => <String, dynamic>{'due_on': instance.dueOn.toIso8601String()};
