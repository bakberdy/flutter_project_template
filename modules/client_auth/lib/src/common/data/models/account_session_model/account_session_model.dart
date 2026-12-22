import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'account_session_model.g.dart';

/// The token pair of a session, and whose it is. It stays in the data layer.
@JsonSerializable()
class AccountSessionModel extends SessionTokensModel {
  const AccountSessionModel({
    required super.accessToken,
    required super.refreshToken,
    required this.userId,
    this.sessionId,
  });

  factory AccountSessionModel.fromJson(Map<String, dynamic> json) =>
      _$AccountSessionModelFromJson(json);

  /// The account that signed in (`sub`).
  final String userId;

  /// The session at the provider (`sid`), when it names one.
  final String? sessionId;

  @override
  Map<String, dynamic> toJson() => _$AccountSessionModelToJson(this);

  @override
  List<Object?> get props => [...super.props, userId, sessionId];
}
