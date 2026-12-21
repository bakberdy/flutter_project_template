import 'package:client_auth/src/common/data/models/account_restriction_model/account_restriction_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sign_in_result_model.g.dart';

/// The answer of a sign-in: an existing account is signed in, a new identity
/// has to register first. It carries the session tokens, so it stays in the
/// data layer.
sealed class SignInResultModel extends Equatable {
  const SignInResultModel();
}

@JsonSerializable()
final class SignedInResultModel extends SignInResultModel {
  const SignedInResultModel({
    required this.userId,
    required this.tokens,
    this.consentRequired = false,
    this.restriction,
  });

  factory SignedInResultModel.fromJson(Map<String, dynamic> json) =>
      _$SignedInResultModelFromJson(json);

  final String userId;
  final SessionTokensModel tokens;

  /// A consent document has a new version the person has not accepted.
  final bool consentRequired;
  final AccountRestrictionModel? restriction;

  Map<String, dynamic> toJson() => _$SignedInResultModelToJson(this);

  @override
  List<Object?> get props => [userId, tokens, consentRequired, restriction];
}

@JsonSerializable()
final class RegistrationRequiredResultModel extends SignInResultModel {
  const RegistrationRequiredResultModel({
    required this.registrationToken,
    required this.expiresAt,
  });

  factory RegistrationRequiredResultModel.fromJson(Map<String, dynamic> json) =>
      _$RegistrationRequiredResultModelFromJson(json);

  /// Proves the verified identity when the registration is sent.
  final String registrationToken;
  final DateTime expiresAt;

  Map<String, dynamic> toJson() =>
      _$RegistrationRequiredResultModelToJson(this);

  @override
  List<Object?> get props => [registrationToken, expiresAt];
}
