import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'token_claims_model.g.dart';

/// What the app reads from a token of the realm (a JSON Web Token, RFC 7519).
/// Only the data layer reads it, so it has no domain entity.
///
/// The signature is not checked. Read only a token that came from the token
/// endpoint itself (OpenID Connect Core, section 3.1.3.7) or from the secure
/// storage, never one that a link brought.
@JsonSerializable()
class TokenClaimsModel extends Equatable {
  const TokenClaimsModel({this.sub, this.sid, this.nonce});

  factory TokenClaimsModel.fromJson(Map<String, dynamic> json) =>
      _$TokenClaimsModelFromJson(json);

  /// The claims of [token], null when it cannot be read. The error is not
  /// passed on: it would quote the token.
  static TokenClaimsModel? tryParse(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      return TokenClaimsModel.fromJson(
        jsonDecode(payload) as Map<String, dynamic>,
      );
    } on Object {
      return null;
    }
  }

  /// The account.
  final String? sub;

  /// The session.
  final String? sid;

  /// The request the token answers.
  final String? nonce;

  Map<String, dynamic> toJson() => _$TokenClaimsModelToJson(this);

  @override
  List<Object?> get props => [sub, sid, nonce];
}
