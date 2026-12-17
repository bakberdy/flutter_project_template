// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_commercial_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserCommercialState _$UserCommercialStateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['is_commercial', 'set_by'],
    disallowNullValues: const ['is_commercial'],
  );
  return UserCommercialState(
    isCommercial: json['is_commercial'] as bool,
    setBy: UserCommercialState._read_setBy(json['set_by']),
    additionalProperties:
        UserCommercialState._extras(json, 'additionalProperties') == null
        ? const {}
        : UserCommercialState._readExtras(
            UserCommercialState._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserCommercialStateToJson(
  UserCommercialState instance,
) => <String, dynamic>{
  'is_commercial': instance.isCommercial,
  'set_by': UserCommercialState._write_setBy(instance.setBy),
};
