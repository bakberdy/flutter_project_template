// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'auth_sign_out_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSignOutRequest _$AuthSignOutRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['scope'],
    requiredKeys: const ['scope'],
    disallowNullValues: const ['scope'],
  );
  return AuthSignOutRequest(
    scope: AuthSignOutRequest._read_scope(json['scope']),
  );
}

Map<String, dynamic> _$AuthSignOutRequestToJson(AuthSignOutRequest instance) =>
    <String, dynamic>{
      'scope': ?AuthSignOutRequest._write_scope(instance.scope),
    };
