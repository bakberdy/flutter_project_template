import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'password_page_answer_model.g.dart';

/// How the page that changes the password ended (`kc_action_status`).
enum PasswordPageOutcome {
  /// The change was made.
  success,

  /// The person pressed Cancel: nothing changed.
  cancelled,

  /// The provider did not show the page, or did not say how it ended.
  error,
}

/// The answer of the page that changes the password. Whatever its [outcome],
/// it brings a code: the person signed in on the way to the page. It stays in
/// the data layer.
@JsonSerializable()
class PasswordPageAnswerModel extends Equatable {
  const PasswordPageAnswerModel({
    required this.outcome,
    required this.code,
    required this.codeVerifier,
    required this.nonce,
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
  });

  factory PasswordPageAnswerModel.fromJson(Map<String, dynamic> json) =>
      _$PasswordPageAnswerModelFromJson(json);

  final PasswordPageOutcome outcome;

  /// The authorization code, good for one exchange.
  final String code;

  /// The secret of the request that proves the code is exchanged by the app
  /// that asked for it (PKCE).
  final String codeVerifier;

  /// The value the ID token has to repeat.
  final String nonce;

  /// The addresses the page was opened with; the code is exchanged there.
  final String authorizationEndpoint;
  final String tokenEndpoint;

  Map<String, dynamic> toJson() => _$PasswordPageAnswerModelToJson(this);

  @override
  List<Object?> get props => [
    outcome,
    code,
    codeVerifier,
    nonce,
    authorizationEndpoint,
    tokenEndpoint,
  ];
}
