// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_acknowledgment_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAcknowledgmentState _$UserAcknowledgmentStateFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['is_current', 'required_documents'],
    disallowNullValues: const ['is_current', 'required_documents'],
  );
  return UserAcknowledgmentState(
    isCurrent: json['is_current'] as bool,
    requiredDocuments: (json['required_documents'] as List<dynamic>)
        .map((e) => UserDocumentVersion.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        UserAcknowledgmentState._extras(json, 'additionalProperties') == null
        ? const {}
        : UserAcknowledgmentState._readExtras(
            UserAcknowledgmentState._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserAcknowledgmentStateToJson(
  UserAcknowledgmentState instance,
) => <String, dynamic>{
  'is_current': instance.isCurrent,
  'required_documents': instance.requiredDocuments
      .map((e) => e.toJson())
      .toList(),
};
