// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_consent_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserConsentState _$UserConsentStateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'granted',
      'reset_due_to_text_change',
      'documents',
      'changed_at',
      'method',
    ],
    disallowNullValues: const [
      'granted',
      'reset_due_to_text_change',
      'documents',
    ],
  );
  return UserConsentState(
    granted: json['granted'] as bool,
    resetDueToTextChange: json['reset_due_to_text_change'] as bool,
    documents: (json['documents'] as List<dynamic>)
        .map((e) => UserDocumentVersion.fromJson(e as Map<String, dynamic>))
        .toList(),
    changedAt: UserConsentState._read_changedAt(json['changed_at']),
    method: UserConsentState._read_method(json['method']),
    additionalProperties:
        UserConsentState._extras(json, 'additional_properties') == null
        ? const {}
        : UserConsentState._readExtras(
            UserConsentState._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserConsentStateToJson(UserConsentState instance) =>
    <String, dynamic>{
      'granted': instance.granted,
      'reset_due_to_text_change': instance.resetDueToTextChange,
      'documents': instance.documents.map((e) => e.toJson()).toList(),
      'changed_at': UserConsentState._write_changedAt(instance.changedAt),
      'method': UserConsentState._write_method(instance.method),
    };
