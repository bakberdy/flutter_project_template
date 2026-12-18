import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:equatable/equatable.dart';

class RegistrationResultModel extends Equatable {
  const RegistrationResultModel({required this.userId, required this.tokens});

  final String userId;
  final SessionTokens tokens;

  @override
  List<Object?> get props => [userId, tokens];
}
