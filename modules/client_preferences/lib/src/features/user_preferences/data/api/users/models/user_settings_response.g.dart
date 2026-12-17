// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_settings_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettingsResponse _$UserSettingsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'interface_language',
      'effective_language',
      'feed_mode',
    ],
    disallowNullValues: const [
      'interface_language',
      'effective_language',
      'feed_mode',
    ],
  );
  return UserSettingsResponse(
    interfaceLanguage: UserSettingsResponse._read_interfaceLanguage(
      json['interface_language'],
    ),
    effectiveLanguage: UserSettingsResponse._read_effectiveLanguage(
      json['effective_language'],
    ),
    feedMode: UserSettingsResponse._read_feedMode(json['feed_mode']),
    additionalProperties:
        UserSettingsResponse._extras(json, 'additional_properties') == null
        ? const {}
        : UserSettingsResponse._readExtras(
            UserSettingsResponse._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserSettingsResponseToJson(
  UserSettingsResponse instance,
) => <String, dynamic>{
  'interface_language': ?UserSettingsResponse._write_interfaceLanguage(
    instance.interfaceLanguage,
  ),
  'effective_language': ?UserSettingsResponse._write_effectiveLanguage(
    instance.effectiveLanguage,
  ),
  'feed_mode': ?UserSettingsResponse._write_feedMode(instance.feedMode),
};
