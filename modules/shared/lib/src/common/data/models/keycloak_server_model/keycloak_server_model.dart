import 'package:json_annotation/json_annotation.dart';

part 'keycloak_server_model.g.dart';

/// The addresses of a realm, from its discovery document (OpenID Connect
/// Discovery 1.0). Only the data layer reads it, so it has no domain entity.
@JsonSerializable()
class KeycloakServerModel {
  const KeycloakServerModel({
    required this.issuer,
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
    required this.userinfoEndpoint,
    required this.endSessionEndpoint,
  });

  factory KeycloakServerModel.fromJson(Map<String, dynamic> json) =>
      _$KeycloakServerModelFromJson(json);

  final String issuer;
  final String authorizationEndpoint;
  final String tokenEndpoint;
  final String userinfoEndpoint;
  final String endSessionEndpoint;

  Map<String, dynamic> toJson() => _$KeycloakServerModelToJson(this);
}
