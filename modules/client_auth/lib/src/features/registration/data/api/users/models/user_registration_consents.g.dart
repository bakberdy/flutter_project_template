// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_registration_consents.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRegistrationConsents _$UserRegistrationConsentsFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['c1_granted', 'c5_granted', 'documents'],
    requiredKeys: const ['c1_granted', 'c5_granted', 'documents'],
    disallowNullValues: const ['c1_granted', 'c5_granted', 'documents'],
  );
  return UserRegistrationConsents(
    c1Granted: UserRegistrationConsents._read_c1Granted(json['c1_granted']),
    c5Granted: json['c5_granted'] as bool,
    documents: (json['documents'] as List<dynamic>)
        .map((e) => UserDocumentVersion.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

Map<String, dynamic> _$UserRegistrationConsentsToJson(
  UserRegistrationConsents instance,
) => <String, dynamic>{
  'c1_granted': ?UserRegistrationConsents._write_c1Granted(instance.c1Granted),
  'c5_granted': instance.c5Granted,
  'documents': instance.documents.map((e) => e.toJson()).toList(),
};
