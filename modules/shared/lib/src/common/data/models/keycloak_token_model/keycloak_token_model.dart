import 'package:json_annotation/json_annotation.dart';

part 'keycloak_token_model.g.dart';

/// The answer of a token endpoint (RFC 6749, section 5.1). Only the data
/// layer reads it, so it has no domain entity.
@JsonSerializable()
class KeycloakTokenModel {
  const KeycloakTokenModel({required this.accessToken, this.refreshToken});

  factory KeycloakTokenModel.fromJson(Map<String, dynamic> json) =>
      _$KeycloakTokenModelFromJson(json);

  final String accessToken;

  /// The server may keep the old refresh token and send none.
  final String? refreshToken;

  Map<String, dynamic> toJson() => _$KeycloakTokenModelToJson(this);
}
