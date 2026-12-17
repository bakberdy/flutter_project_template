// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_session_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSessionItem _$AuthSessionItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'session_id',
      'platform',
      'device_label',
      'app_version',
      'created_at',
      'last_active_at',
      'is_current',
    ],
    disallowNullValues: const [
      'session_id',
      'platform',
      'created_at',
      'last_active_at',
      'is_current',
    ],
  );
  return AuthSessionItem(
    sessionId: json['session_id'] as String,
    platform: AuthSessionItem._read_platform(json['platform']),
    deviceLabel: json['device_label'] as String?,
    appVersion: json['app_version'] as String?,
    createdAt: AuthSessionItem._read_createdAt(json['created_at']),
    lastActiveAt: AuthSessionItem._read_lastActiveAt(json['last_active_at']),
    isCurrent: json['is_current'] as bool,
    additionalProperties:
        AuthSessionItem._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthSessionItem._readExtras(
            AuthSessionItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthSessionItemToJson(
  AuthSessionItem instance,
) => <String, dynamic>{
  'session_id': instance.sessionId,
  'platform': ?AuthSessionItem._write_platform(instance.platform),
  'device_label': instance.deviceLabel,
  'app_version': instance.appVersion,
  'created_at': ?AuthSessionItem._write_createdAt(instance.createdAt),
  'last_active_at': ?AuthSessionItem._write_lastActiveAt(instance.lastActiveAt),
  'is_current': instance.isCurrent,
};
