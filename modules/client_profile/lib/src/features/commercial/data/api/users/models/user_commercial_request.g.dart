// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'user_commercial_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserCommercialRequest _$UserCommercialRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['is_commercial'],
    requiredKeys: const ['is_commercial'],
    disallowNullValues: const ['is_commercial'],
  );
  return UserCommercialRequest(isCommercial: json['is_commercial'] as bool);
}

Map<String, dynamic> _$UserCommercialRequestToJson(
  UserCommercialRequest instance,
) => <String, dynamic>{'is_commercial': instance.isCommercial};
