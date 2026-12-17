// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_settings_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettingsUpdateRequest _$UserSettingsUpdateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const ['interface_language', 'feed_mode'],
  );
  return UserSettingsUpdateRequest(
    interfaceLanguage: UserSettingsUpdateRequest._read_interfaceLanguage(
      json['interface_language'],
    ),
    feedMode: UserSettingsUpdateRequest._read_feedMode(json['feed_mode']),
    additionalProperties:
        UserSettingsUpdateRequest._extras(json, 'additional_properties') == null
        ? const {}
        : UserSettingsUpdateRequest._readExtras(
            UserSettingsUpdateRequest._extras(json, 'additional_properties'),
          ),
  );
}

Map<String, dynamic> _$UserSettingsUpdateRequestToJson(
  UserSettingsUpdateRequest instance,
) => <String, dynamic>{
  'interface_language': ?UserSettingsUpdateRequest._write_interfaceLanguage(
    instance.interfaceLanguage,
  ),
  'feed_mode': ?UserSettingsUpdateRequest._write_feedMode(instance.feedMode),
};
